"""Rolling statistics aggregator: consumes parsed amaru events, maintains dashboard state."""
import time
from collections import deque

from core import log_parser


class NodeStats:
    def __init__(self):
        self.reset()

    def reset(self):
        # chain health
        self.epoch = None
        self.slot_in_epoch = None
        self.density = None
        self.kes_remaining = None
        self.kes_period = None
        self.tip_tx_count = None
        # adopt rate tracking: (timestamp,) of recent adopt events
        self.adopt_times = deque(maxlen=600)
        self.height_points = deque(maxlen=600)  # (ts, height) for blocks/s sparkline
        # rollbacks / forks
        self.fork_switches = 0
        self.rollbacks = 0
        self.rollback_depth_total = 0
        # peers: addr -> stats dict
        self.peers = {}
        self.peer_events_seen = 0
        # blockperf latency (ms) of recently adopted live blocks
        self.latencies = deque(maxlen=300)
        self.announce_rank1 = {}  # peer -> count of rank-1 announcements
        # mempool
        self.mempool_txs = 0
        self.mempool_bytes = 0
        self.mempool_accepted = 0
        self.mempool_rejected = 0
        self.mempool_evicted = 0
        self.mempool_reject_reasons = {}
        self.recent_txs = deque(maxlen=8)
        self.mempool_series = deque(maxlen=300)  # (ts, tx_count)
        self.started_at = time.time()

    # ------------------------------------------------------------------ update
    def update(self, event):
        kind = event.get("kind")
        f = event.get("fields", {})
        schema = (event.get("schema") or "").lower()
        now = time.time()

        if kind == log_parser.TIP_ADOPT:
            self.adopt_times.append(now)
            height = f.get("block_height")
            if height:
                self.height_points.append((now, height))
            if f.get("adopt_kind") == "fork_switch":
                self.fork_switches += 1

        elif kind == log_parser.LEDGER_TIP:
            self.epoch = f.get("epoch", self.epoch)
            self.slot_in_epoch = f.get("slot_in_epoch", self.slot_in_epoch)
            try:
                self.density = float(f.get("density", self.density or 0))
            except (TypeError, ValueError):
                pass
            self.kes_remaining = f.get("remaining_kes_periods", self.kes_remaining)
            self.kes_period = f.get("current_kes_period", self.kes_period)
            self.tip_tx_count = f.get("tx_count", self.tip_tx_count)

        elif kind == log_parser.ROLLBACK_EVENT:
            self.rollbacks += 1
            for key in ("rollback_length", "length", "depth", "fork_length"):
                if key in f:
                    try:
                        self.rollback_depth_total += int(f[key])
                    except (TypeError, ValueError):
                        pass
                    break

        elif kind == log_parser.MEMPOOL_STATE:
            self.mempool_txs = f.get("tx_count", self.mempool_txs)
            self.mempool_bytes = f.get("size_bytes", self.mempool_bytes)
            self.mempool_series.append((now, self.mempool_txs))

        elif kind == log_parser.MEMPOOL_TX:
            txid = str(f.get("id", ""))[:16]
            if "accepted" in schema:
                self.mempool_accepted += 1
                if txid:
                    self.recent_txs.appendleft((txid, "accepted"))
            elif "rejected" in schema:
                self.mempool_rejected += 1
                reason = str(f.get("reason", "?"))
                self.mempool_reject_reasons[reason] = self.mempool_reject_reasons.get(reason, 0) + 1
                if txid:
                    self.recent_txs.appendleft((txid, f"rejected:{reason}"))
            elif "evicted" in schema:
                self.mempool_evicted += 1

        elif kind == log_parser.BLOCKPERF:
            lat = f.get("slot_latency_ms")
            if lat is not None:
                try:
                    lat = float(lat)
                except (TypeError, ValueError):
                    lat = None
            peer = str(f.get("peer", "") or "")
            if "announced" in schema:
                if lat is not None:
                    self.latencies.append(lat)
                if peer:
                    p = self.peers.setdefault(peer, {"announces": 0, "rank1": 0, "lat_sum": 0.0, "lat_n": 0})
                    p["announces"] += 1
                    if f.get("rank") == 1:
                        p["rank1"] += 1
                        self.announce_rank1[peer] = self.announce_rank1.get(peer, 0) + 1
                    if lat is not None:
                        p["lat_sum"] += lat
                        p["lat_n"] += 1
            elif "adopted" in schema and lat is not None:
                self.latencies.append(lat)

        elif kind == log_parser.PEER_EVENT:
            self.peer_events_seen += 1
            peer = str(f.get("peer", "") or "")
            if peer:
                entry = self.peers.setdefault(peer, {"announces": 0, "rank1": 0, "lat_sum": 0.0, "lat_n": 0})
                if "disconnected" in schema or "removed" in schema:
                    entry["connected"] = False
                elif "added" in schema or "connected" in schema:
                    entry["connected"] = True
                if "direction" in f:
                    entry["direction"] = str(f["direction"])

    # ----------------------------------------------------------------- queries
    def blocks_per_sec(self, window=60.0):
        now = time.time()
        pts = [(t, h) for t, h in self.height_points if now - t <= window]
        if len(pts) < 2:
            return 0.0
        dt = pts[-1][0] - pts[0][0]
        dh = pts[-1][1] - pts[0][1]
        return dh / dt if dt > 0 else 0.0

    def latency_percentages(self):
        """Share of recent blocks arriving within 1s/3s/5s of slot start."""
        lats = list(self.latencies)
        if not lats:
            return None, None, None, 0
        n = len(lats)
        le1 = sum(1 for x in lats if x <= 1000) / n
        le3 = sum(1 for x in lats if x <= 3000) / n
        le5 = sum(1 for x in lats if x <= 5000) / n
        return le1, le3, le5, n

    def avg_latency_ms(self):
        lats = list(self.latencies)
        return sum(lats) / len(lats) if lats else None

    def peer_counts(self):
        connected = sum(1 for p in self.peers.values() if p.get("connected"))
        return connected, len(self.peers)

    def top_peers(self, limit=6):
        rows = []
        for addr, p in self.peers.items():
            avg = p["lat_sum"] / p["lat_n"] if p["lat_n"] else None
            rows.append((addr, p.get("rank1", 0), p.get("announces", 0), avg, p.get("connected")))
        rows.sort(key=lambda r: (-r[1], -(r[2] or 0)))
        return rows[:limit]

    def epoch_progress(self, epoch_length=432000):
        """slot_in_epoch / epoch_length, or None."""
        if self.slot_in_epoch is None:
            return None
        try:
            return min(int(self.slot_in_epoch) / epoch_length, 1.0)
        except (TypeError, ValueError, ZeroDivisionError):
            return None
