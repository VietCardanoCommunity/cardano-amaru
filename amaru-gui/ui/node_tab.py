"""Node tab: start/stop the amaru node, live dashboard with chain health, peers, mempool, resources."""
import os
import time

import customtkinter as ctk

from core import log_parser
from core.log_parser import format_bytes
from core.process_manager import AmaruProcess
from core.procmon import ProcessMonitor, DbSizeTracker
from core.stats import NodeStats
from ui.sparkline import Sparkline, LatencyBars

TRACE_FILTER = (
    "error,amaru=info,amaru_pure_stage=warn"
    ",amaru::ledger=debug"
    ",amaru::blockperf=debug"
    ",amaru::mempool=debug"
)

EPOCH_LENGTH = 432000  # mainnet/preprod/preview all use 5-day epochs in slots


def _num(n):
    try:
        return f"{int(n):,}".replace(",", ".")
    except (TypeError, ValueError):
        return str(n)


class StatCard(ctk.CTkFrame):
    def __init__(self, master, title, **kwargs):
        super().__init__(master, **kwargs)
        ctk.CTkLabel(self, text=title, text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(padx=10, pady=(6, 0))
        self.value = ctk.CTkLabel(self, text="-", font=ctk.CTkFont(size=13, weight="bold"))
        self.value.pack(padx=10, pady=(0, 6))

    def set(self, text):
        self.value.configure(text=text)


class Section(ctk.CTkFrame):
    def __init__(self, master, title, **kwargs):
        super().__init__(master, **kwargs)
        ctk.CTkLabel(self, text=title, font=ctk.CTkFont(size=14, weight="bold"), anchor="w").pack(
            anchor="w", padx=10, pady=(8, 2))
        self.body = ctk.CTkFrame(self, fg_color="transparent")
        self.body.pack(fill="x", padx=6, pady=(0, 8))


class NodeTab(ctk.CTkFrame):
    def __init__(self, master, app, **kwargs):
        super().__init__(master, **kwargs)
        self.app = app
        self.proc = None
        self.started_at = None
        self.height_history = []
        self.stats = NodeStats()
        self.procmon = ProcessMonitor()
        self.db_sizes = DbSizeTracker()
        self._db_size_counter = 0

        scroll = ctk.CTkScrollableFrame(self)
        scroll.pack(fill="both", expand=True)

        # ---------------------------------------------------------- controls
        box = ctk.CTkFrame(scroll)
        box.pack(fill="x", padx=10, pady=(10, 4))

        header = ctk.CTkFrame(box, fg_color="transparent")
        header.pack(fill="x", padx=12, pady=(10, 2))
        ctk.CTkLabel(header, text="Node", font=ctk.CTkFont(size=18, weight="bold")).pack(side="left")
        self.status_label = ctk.CTkLabel(header, text="● Dung", text_color="#8a8a8a",
                                         font=ctk.CTkFont(size=14, weight="bold"))
        self.status_label.pack(side="right")

        row = ctk.CTkFrame(box, fg_color="transparent")
        row.pack(anchor="w", padx=12, pady=4)
        self.start_btn = ctk.CTkButton(row, text="Chay node", fg_color="#2e7d32", command=self.start_node)
        self.start_btn.pack(side="left", padx=(0, 8))
        self.stop_btn = ctk.CTkButton(row, text="Dung node", fg_color="#8b3a3a", command=self.stop_node,
                                      state="disabled")
        self.stop_btn.pack(side="left")
        self.network_label = ctk.CTkLabel(row, text="", text_color="#8a8a8a")
        self.network_label.pack(side="left", padx=16)

        self.progress = ctk.CTkProgressBar(box, width=600)
        self.progress.set(0)
        self.progress.pack(anchor="w", padx=12, pady=(8, 2))
        self.sync_label = ctk.CTkLabel(box, text="Node chua chay", anchor="w")
        self.sync_label.pack(anchor="w", padx=12, pady=(0, 8))

        # ------------------------------------------------- chain health section
        chain = Section(scroll, "Chain health")
        chain.pack(fill="x", padx=10, pady=4)
        self.chain_cards = {}
        chain_stats = [
            ("epoch", "Epoch"), ("slot_epoch", "Slot trong epoch"), ("density", "Chain density"),
            ("bps", "Blocks/s"), ("forks", "Fork switches"), ("rollbacks", "Rollbacks"),
            ("kes", "KES periods con lai"), ("tip_txs", "Txs trong tip block"), ("hash", "Tip hash"),
        ]
        for i, (key, title) in enumerate(chain_stats):
            card = StatCard(chain.body, title)
            card.grid(row=i // 3, column=i % 3, padx=4, pady=4, sticky="nsew")
            self.chain_cards[key] = card
        for c in range(3):
            chain.body.columnconfigure(c, weight=1)

        epochrow = ctk.CTkFrame(chain.body, fg_color="transparent")
        epochrow.grid(row=3, column=0, columnspan=3, sticky="ew", padx=4, pady=(2, 4))
        ctk.CTkLabel(epochrow, text="Epoch progress", text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(side="left")
        self.epoch_bar = ctk.CTkProgressBar(epochrow, width=400)
        self.epoch_bar.set(0)
        self.epoch_bar.pack(side="left", padx=8)
        self.epoch_bar_label = ctk.CTkLabel(epochrow, text="-", font=ctk.CTkFont(size=11))
        self.epoch_bar_label.pack(side="left")

        bpsrow = ctk.CTkFrame(chain.body, fg_color="transparent")
        bpsrow.grid(row=4, column=0, columnspan=3, sticky="ew", padx=4, pady=(0, 6))
        ctk.CTkLabel(bpsrow, text="Blocks/s (5 phut)", text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(side="left")
        self.bps_spark = Sparkline(bpsrow, width=300, height=44, color="#98c379")
        self.bps_spark.pack(side="left", padx=8)

        # ------------------------------------------------------- peers section
        peers = Section(scroll, "Peers & block propagation")
        peers.pack(fill="x", padx=10, pady=4)

        prow = ctk.CTkFrame(peers.body, fg_color="transparent")
        prow.pack(fill="x", padx=4, pady=2)
        self.peer_cards = {}
        for key, title in [("peers_conn", "Peers connected"), ("avg_lat", "Latency TB"),
                           ("lat_samples", "Mau latency")]:
            card = StatCard(prow, title)
            card.pack(side="left", padx=4, expand=True, fill="x")
            self.peer_cards[key] = card

        latrow = ctk.CTkFrame(peers.body, fg_color="transparent")
        latrow.pack(fill="x", padx=4, pady=4)
        ctk.CTkLabel(latrow, text="Blocks den trong:", text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(side="left")
        self.lat_bars = LatencyBars(latrow, width=300, height=64)
        self.lat_bars.pack(side="left", padx=8)
        self.lat_spark = Sparkline(latrow, width=300, height=64, color="#e5c07b")
        self.lat_spark.pack(side="left", padx=8)
        ctk.CTkLabel(latrow, text="latency ms", text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(side="left")

        ctk.CTkLabel(peers.body, text="Top peers (announce nhanh nhat):", text_color="#8a8a8a",
                     font=ctk.CTkFont(size=11), anchor="w").pack(anchor="w", padx=8)
        self.peer_table = ctk.CTkLabel(peers.body, text="(chua co du lieu)", anchor="w", justify="left",
                                       font=ctk.CTkFont(family="Consolas", size=11))
        self.peer_table.pack(anchor="w", padx=10, pady=(0, 6))

        # ----------------------------------------------------- mempool section
        mempool = Section(scroll, "Mempool")
        mempool.pack(fill="x", padx=10, pady=4)
        self.mempool_cards = {}
        mp_stats = [
            ("mp_txs", "Txs pending"), ("mp_bytes", "Kich thuoc"), ("mp_acc", "Accepted"),
            ("mp_rej", "Rejected"), ("mp_evi", "Evicted"), ("mp_rej_reasons", "Reject reasons"),
        ]
        for i, (key, title) in enumerate(mp_stats):
            card = StatCard(mempool.body, title)
            card.grid(row=i // 3, column=i % 3, padx=4, pady=4, sticky="nsew")
            self.mempool_cards[key] = card
        for c in range(3):
            mempool.body.columnconfigure(c, weight=1)

        mprow = ctk.CTkFrame(mempool.body, fg_color="transparent")
        mprow.grid(row=2, column=0, columnspan=3, sticky="ew", padx=4, pady=(0, 4))
        ctk.CTkLabel(mprow, text="Txs pending", text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(side="left")
        self.mempool_spark = Sparkline(mprow, width=300, height=44, color="#61afef")
        self.mempool_spark.pack(side="left", padx=8)

        self.recent_txs_label = ctk.CTkLabel(mempool.body, text="", anchor="w", justify="left",
                                             font=ctk.CTkFont(family="Consolas", size=10), text_color="#8a8a8a")
        self.recent_txs_label.grid(row=3, column=0, columnspan=3, sticky="w", padx=10, pady=(0, 4))

        # ---------------------------------------------------- resource section
        res = Section(scroll, "Tai nguyen process")
        res.pack(fill="x", padx=10, pady=4)
        self.res_cards = {}
        res_stats = [
            ("rss", "RAM (RSS)"), ("cpu", "CPU"), ("threads", "Threads"),
            ("disk_r", "Disk doc"), ("disk_w", "Disk ghi"), ("uptime", "Uptime"),
            ("db_chain", "Chain DB"), ("db_ledger", "Ledger DB"), ("db_snap", "Snapshots"),
        ]
        for i, (key, title) in enumerate(res_stats):
            card = StatCard(res.body, title)
            card.grid(row=i // 3, column=i % 3, padx=4, pady=4, sticky="nsew")
            self.res_cards[key] = card
        for c in range(3):
            res.body.columnconfigure(c, weight=1)

        resrow = ctk.CTkFrame(res.body, fg_color="transparent")
        resrow.grid(row=3, column=0, columnspan=3, sticky="ew", padx=4, pady=(0, 6))
        ctk.CTkLabel(resrow, text="RAM MB", text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(side="left")
        self.rss_spark = Sparkline(resrow, width=300, height=44, color="#c678dd")
        self.rss_spark.pack(side="left", padx=8)
        ctk.CTkLabel(resrow, text="CPU %", text_color="#8a8a8a", font=ctk.CTkFont(size=11)).pack(side="left")
        self.cpu_spark = Sparkline(resrow, width=300, height=44, color="#e06c75")
        self.cpu_spark.pack(side="left", padx=8)

        ctk.CTkLabel(
            scroll,
            text="Luu y: chi coi node la da sync khi tip trung voi chain tip tren explorer cong khai.",
            text_color="#e5c07b", anchor="w",
        ).pack(anchor="w", padx=14, pady=(2, 10))

        self._update_network_label()
        self.after(1000, self._tick)

    def _update_network_label(self):
        self.network_label.configure(
            text=f"Network: {self.app.config.network} — data: {self.app.config.data_dir}")

    def on_network_changed(self):
        self._update_network_label()

    # ----- control ---------------------------------------------------------
    def start_node(self):
        exe = self.app.binary_path()
        if not exe:
            self.app.log("ERROR", "Chua cai dat amaru.exe — vao tab Cai dat truoc")
            return
        if self.proc and self.proc.running:
            return
        bootstrap = getattr(self.app, "bootstrap_tab", None)
        if bootstrap and bootstrap.proc and bootstrap.proc.running:
            msg = "Bootstrap dang chay (download/import) — doi den khi hien BOOTSTRAP XONG."
            self.app.log("WARN", msg)
            self.sync_label.configure(text=msg)
            return
        network = self.app.config.network
        data_dir = self.app.config.data_dir
        ledger_db = os.path.join(data_dir, f"ledger.{network}.db")
        chain_db = os.path.join(data_dir, f"chain.{network}.db")
        if not os.path.isdir(ledger_db):
            self.app.log("ERROR", f"Chua bootstrap — khong thay {ledger_db}. Vao tab Bootstrap truoc.")
            self.sync_label.configure(text="Chua bootstrap — vao tab Bootstrap truoc.")
            return
        if not os.path.isdir(chain_db):
            msg = ("Bootstrap chua hoan tat: co ledger db nhung chua co chain db. "
                   "Neu bootstrap bi ngat giua chung, vao tab Bootstrap va bam 'Xoa DB & bootstrap lai' "
                   "(snapshots da tai san, khong can tai lai).")
            self.app.log("ERROR", msg)
            self.sync_label.configure(text="Bootstrap chua hoan tat — xem tab Bootstrap.")
            return
        os.makedirs(data_dir, exist_ok=True)
        self.height_history.clear()
        self.stats.reset()
        self.progress.set(0)
        self.proc = AmaruProcess(
            exe, ["node", "run", "--network", network, "--log-json", "--tui=false"],
            cwd=data_dir,
            extra_env={"AMARU_TRACE": TRACE_FILTER},
        ).start()
        self.procmon.attach(self.proc.proc.pid)
        self.started_at = time.time()
        self.start_btn.configure(state="disabled")
        self.stop_btn.configure(state="normal")
        self.status_label.configure(text="● Dang chay", text_color="#98c379")
        self.sync_label.configure(text="Dang khoi dong node...")
        self.app.log("INFO", f"Chay node tren {network}")
        self.after(100, self._poll)

    def stop_node(self):
        if self.proc and self.proc.running:
            self.app.log("WARN", "Dang dung node...")
            self.status_label.configure(text="● Dang dung...", text_color="#e5c07b")
            self.proc.stop()

    # ----- event loop ------------------------------------------------------
    def _poll(self):
        proc = self.proc
        if not proc:
            return
        while True:
            try:
                event = proc.events.get_nowait()
            except Exception:
                break
            if event.get("kind") == "process_exit":
                self._on_exit(event.get("returncode"))
                break
            self._handle(event)
        if self.proc and self.proc.running:
            self.after(150, self._poll)

    def _handle(self, event):
        self.app.log_event(event)
        self.stats.update(event)
        if event["kind"] != log_parser.TIP_ADOPT:
            return
        f = event["fields"]
        height = f.get("block_height", 0)
        max_height = f.get("max_block_height", 0)
        header_hash = str(f.get("header_hash", ""))

        pct = min(height / max_height, 1.0) if max_height else 0
        self.progress.set(pct)
        synced = max_height and height >= max_height

        now = time.time()
        self.height_history.append((now, height))
        self.height_history = self.height_history[-40:]
        eta_text = "-"
        if not synced and len(self.height_history) >= 2 and max_height:
            t0, h0 = self.height_history[0]
            dt = now - t0
            dh = height - h0
            if dt > 2 and dh > 0:
                rate = dh / dt
                remaining = max_height - height
                eta_s = int(remaining / rate) if rate > 0 else 0
                eta_text = self._fmt_duration(eta_s)

        if synced:
            self.sync_label.configure(text=f"DA SYNC — dang o tip (height {_num(height)}) — ETA -")
            self.status_label.configure(text="● Da sync", text_color="#61afef")
        else:
            self.sync_label.configure(
                text=f"Dang sync: {pct * 100:.2f}% — height {_num(height)} / {_num(max_height)} — ETA {eta_text}"
            )
        self.chain_cards["hash"].set(header_hash[:16] + "…" if len(header_hash) > 16 else header_hash)

    def _on_exit(self, returncode):
        self.proc = None
        self.procmon.detach()
        self.start_btn.configure(state="normal")
        self.stop_btn.configure(state="disabled")
        self.status_label.configure(text="● Dung", text_color="#8a8a8a")
        self.started_at = None
        if returncode == 0:
            self.sync_label.configure(text="Node da dung sach.")
            self.app.log("INFO", "Node da dung (ma 0)")
        else:
            self.sync_label.configure(text=f"Node thoat voi ma {returncode}.")
            self.app.log("WARN", f"Node thoat voi ma {returncode}")

    # ----- periodic refresh (1s) --------------------------------------------
    def _tick(self):
        st = self.stats

        # chain health
        self.chain_cards["epoch"].set(_num(st.epoch) if st.epoch is not None else "-")
        if st.slot_in_epoch is not None:
            self.chain_cards["slot_epoch"].set(f"{_num(st.slot_in_epoch)} / {_num(EPOCH_LENGTH)}")
        if st.density is not None:
            self.chain_cards["density"].set(f"{st.density * 100:.2f}%")
        bps = st.blocks_per_sec(window=300)
        self.chain_cards["bps"].set(f"{bps:.2f}")
        self.bps_spark.push(bps)
        self.chain_cards["forks"].set(_num(st.fork_switches))
        avg_depth = (st.rollback_depth_total / st.rollbacks) if st.rollbacks else 0
        self.chain_cards["rollbacks"].set(
            f"{st.rollbacks}" + (f" (depth tb {avg_depth:.1f})" if st.rollbacks else ""))
        self.chain_cards["kes"].set(_num(st.kes_remaining) if st.kes_remaining is not None else "-")
        self.chain_cards["tip_txs"].set(_num(st.tip_tx_count) if st.tip_tx_count is not None else "-")

        prog = st.epoch_progress(EPOCH_LENGTH)
        if prog is not None:
            self.epoch_bar.set(prog)
            self.epoch_bar_label.configure(text=f"{prog * 100:.1f}%")

        # peers
        conn, total = st.peer_counts()
        self.peer_cards["peers_conn"].set(f"{conn} / {total} biet")
        avg_lat = st.avg_latency_ms()
        self.peer_cards["avg_lat"].set(f"{avg_lat:.0f} ms" if avg_lat is not None else "-")
        le1, le3, le5, n = st.latency_percentages()
        self.lat_bars.set_shares(le1, le3, le5)
        self.peer_cards["lat_samples"].set(_num(n))
        if avg_lat is not None:
            self.lat_spark.push(avg_lat)

        rows = st.top_peers(6)
        if rows:
            lines = [f"{'peer':<24} {'rank1':>5} {'ann':>5} {'lat tb':>8}"]
            for addr, rank1, ann, avg, connected in rows:
                lat_txt = f"{avg:.0f}ms" if avg is not None else "-"
                mark = "●" if connected else "○"
                lines.append(f"{mark}{addr:<23} {rank1:>5} {ann:>5} {lat_txt:>8}")
            self.peer_table.configure(text="\n".join(lines))

        # mempool
        self.mempool_cards["mp_txs"].set(_num(st.mempool_txs))
        self.mempool_cards["mp_bytes"].set(format_bytes(st.mempool_bytes))
        self.mempool_cards["mp_acc"].set(_num(st.mempool_accepted))
        self.mempool_cards["mp_rej"].set(_num(st.mempool_rejected))
        self.mempool_cards["mp_evi"].set(_num(st.mempool_evicted))
        if st.mempool_reject_reasons:
            reasons = ", ".join(f"{k}:{v}" for k, v in sorted(st.mempool_reject_reasons.items()))
            self.mempool_cards["mp_rej_reasons"].set(reasons[:40])
        self.mempool_spark.push(st.mempool_txs)
        if st.recent_txs:
            txt = "  ".join(f"{tid}({status})" for tid, status in list(st.recent_txs)[:4])
            self.recent_txs_label.configure(text=f"Txs gan nhat: {txt}")

        # resources
        m = self.procmon.poll()
        if m:
            self.res_cards["rss"].set(f"{m['rss_mb']:.0f} MB")
            self.res_cards["cpu"].set(f"{m['cpu_pct']:.0f}%")
            self.res_cards["threads"].set(str(m["threads"]))
            self.res_cards["disk_r"].set(f"{m['read_kbs'] / 1024:.1f} MB/s")
            self.res_cards["disk_w"].set(f"{m['write_kbs'] / 1024:.1f} MB/s")
            self.rss_spark.push(m["rss_mb"])
            self.cpu_spark.push(m["cpu_pct"])

        self._db_size_counter += 1
        if self._db_size_counter % 30 == 1:
            self.db_sizes.refresh(self.app.config.data_dir, self.app.config.network)
        if self.db_sizes.sizes:
            self.res_cards["db_chain"].set(format_bytes(self.db_sizes.sizes.get("chain", 0)))
            self.res_cards["db_ledger"].set(format_bytes(self.db_sizes.sizes.get("ledger", 0)))
            self.res_cards["db_snap"].set(format_bytes(self.db_sizes.sizes.get("snapshots", 0)))

        if self.started_at:
            up = int(time.time() - self.started_at)
            self.res_cards["uptime"].set(self._fmt_duration(up))
        else:
            self.res_cards["uptime"].set("-")
        self.after(1000, self._tick)

    @staticmethod
    def _fmt_duration(seconds):
        seconds = int(seconds)
        h, rem = divmod(seconds, 3600)
        m, s = divmod(rem, 60)
        if h:
            return f"{h}h {m}m {s}s"
        if m:
            return f"{m}m {s}s"
        return f"{s}s"
