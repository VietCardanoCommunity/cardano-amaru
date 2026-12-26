"""Amaru Complete Web UI — Flask server.

Phục vụ HTML UI và API endpoints để:
  - GET  /                    → index.html
  - GET  /api/status          → Trạng thái index + node (cùng nhau)
  - POST /api/init            → chạy CLI `amaru-index init`
  - POST /api/sync            → chạy CLI `amaru-index sync`
  - POST /api/node/start      → Chạy Amaru node
  - POST /api/node/stop       → Dừng Amaru node
  - GET  /api/node/status     → Trạng thái node (chạy/dừng, height, sync)
  - POST /api/query/address   → query payment_assets theo address bytes
  - POST /api/query/stake     → query stake_assets theo (kind, hash)
  - POST /api/export          → đổ toàn bộ index ra JSON
  - GET  /api/export/download → tải file JSON vừa xuất

Chạy:  python3 server.py  →  http://127.0.0.1:5055
"""

import json
import os
import re
import subprocess
import sys
import threading
import time
from pathlib import Path

from flask import Flask, jsonify, request, send_file, send_from_directory

# ---------------------------------------------------------------------------
# Path setup
# ---------------------------------------------------------------------------
GUI_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(GUI_DIR))

from core.config import Config  # noqa: E402

CFG = Config()

HOST = "127.0.0.1"
PORT = int(os.environ.get("AMARU_WEB_PORT", "5055"))

app = Flask(__name__, static_folder=None)

# ---------------------------------------------------------------------------
# Global state
# ---------------------------------------------------------------------------
data_dir_path = Path(CFG.data_dir).expanduser()
DB_PATH = None  # sẽ được set theo network
NODE_PROC = None  # subprocess.Popen for node
INDEX_SYNC_PROC = None  # subprocess.Popen for index sync
INDEX_STATE = "initialized"  # "uninitialized", "initialized", "syncing", "error"
INDEX_LOCK = threading.Lock()

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def data_dir() -> Path:
    override = os.environ.get("AMARU_DATA_DIR", "")
    if override:
        return Path(override).expanduser()
    return data_dir_path

def db_path(network: str | None = None) -> Path:
    net = network or CFG.network
    d = data_dir()
    for name in (f"index.{net}.db", "index.db"):
        p = d / name
        if p.exists():
            return p
    return d / f"index.{net}.db"

def build_cli_cmd(*args: str, node: bool = False, network: str | None = None) -> list[str]:
    net = network or CFG.network
    cli_args = list(args)
    if net and "--network" not in cli_args:
        cli_args += ["--network", net]

    # 1) configured binary
    configured = CFG.get("index_binary_path") or CFG.get("amaru_binary_path") or ""
    if configured and Path(configured).is_file():
        return [configured, *cli_args]

    # 2) which amaru-index / amaru
    for name in ("amaru-index", "amaru-index.exe", "amaru", "amaru.exe"):
        found = subprocess.find_executable(name)
        if found:
            return [found, *cli_args]

    # 3) cargo run
    repo = CFG.get("amaru_repo_path") or str(GUI_DIR.parent / "amaru")
    manifest = Path(repo) / "Cargo.toml"
    if manifest.is_file():
        return ["cargo", "run", "--manifest-path", str(manifest),
                "-p", "amaru-index", "--release", "--", *cli_args]

    # 4) fallback
    return ["amaru-index", *cli_args]

def open_db_ro(path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True, timeout=5)
    conn.row_factory = sqlite3.Row
    return conn

def table_count(conn: sqlite3.Connection, table: str) -> int:
    try:
        return conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    except sqlite3.Error:
        return 0

# ---------------------------------------------------------------------------
# Node process state
# ---------------------------------------------------------------------------
class NodeState:
    def __init__(self):
        self.proc: subprocess.Popen | None = None
        self.lock = threading.Lock()
        self.started_at: float | None = None
        self.last_known_height: int | None = None
        self.last_known_max: int | None = None
        self.trace_log: list[str] = []

    @property
    def running(self) -> bool:
        return self.proc is not None and self.proc.poll() is None

    def log(self, text: str, cls: str = "l-info"):
        with self.lock:
            self.trace_log.append({"text": text, "cls": cls, "t": time.time()})
            # keep last 300
            if len(self.trace_log) > 300:
                self.trace_log = self.trace_log[-300:]

    def drain(self) -> list[dict]:
        with self.lock:
            return list(self.trace_log)

NODE = NodeState()

def _node_reader(proc: subprocess.Popen):
    """Đọc stdout/stderr của node và parse các event quan trọng."""
    streams = [proc.stdout, proc.stderr]

    def read_stream(stream, is_err):
        for raw in iter(stream.readline, ""):
            line = raw.rstrip()
            if not line:
                continue
            cls = "l-info"
            low = line.lower()
            if "error" in low or "fail" in low:
                cls = "l-err"
            elif "rollback" in low or "warn" in low:
                cls = "l-warn"
            elif "tip_adopt" in low or "block_height" in low or "height" in low:
                cls = "l-ok"
                # parse height
                m = re.search(r'"block_height":\s*(\d+)', low)
                if m:
                    NODE.last_known_height = int(m.group(1))
                    try:
                        m2 = re.search(r'"max_block_height":\s*(\d+)', low)
                        if m2:
                            NODE.last_known_max = int(m2.group(1))
                    except:
                        pass
                elif NODE.last_known_height is not None and NODE.last_known_max is not None:
                    NODE.log(f"Height {NODE.last_known_height} / {NODE.last_known_max}", "l-ok")
            NODE.log(line, cls)

    threads = [threading.Thread(target=read_stream, args=(s, i == 1), daemon=True)
               for i, s in enumerate(streams) if s]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    rc = proc.poll()
    NODE.log(f"[node] kết thúc (code {rc})", "l-ok" if rc == 0 else "l-err")
    with NODE.lock:
        NODE.trace_log = NODE.trace_log[-300:]

# ---------------------------------------------------------------------------
# Routes — UI
# ---------------------------------------------------------------------------
@app.get("/")
def index():
    return send_from_directory(Path(__file__).parent, "index.html")

# ---------- STATUS ----------
@app.get("/api/status")
def api_status():
    p = db_path()
    idx_info = {
        "initialized": p.exists(),
        "network": CFG.network,
        "db_file": str(p) if p else "",
        "counts": {},
        "tip_height": None, "tip_slot": None, "tip_hash": "",
        "baseline_slot": None, "baseline_hash": "",
        "retention": None, "pruned": False,
        "db_size": None, "db_size_text": "",
        "node": {"running": False, "height": None, "max_height": None, "summary": "chưa chạy"},
    }
    if p and p.exists():
        idx_info["db_size"] = p.stat().st_size
        idx_info["db_size_text"] = fmt_bytes(p.stat().st_size)
        try:
            conn = open_db_ro(p)
            idx_info["counts"] = {
                "asset_utxos": table_count(conn, "asset_utxos"),
                "payment_assets": table_count(conn, "payment_assets"),
                "stake_assets": table_count(conn, "stake_assets"),
                "blocks": table_count(conn, "blocks"),
            }
            row = conn.execute(
                "SELECT network, baseline_slot, baseline_hash, tip_slot, tip_hash,"
                " tip_height, retention, pruned FROM meta WHERE id = 1").fetchone()
            if row:
                idx_info.update({
                    "network": row["network"] or idx_info["network"],
                    "baseline_slot": row["baseline_slot"],
                    "baseline_hash": row["baseline_hash"],
                    "tip_slot": row["tip_slot"],
                    "tip_hash": row["tip_hash"],
                    "tip_height": row["tip_height"],
                    "retention": row["retention"],
                    "pruned": bool(row["pruned"]),
                })
            conn.close()
        except sqlite3.Error as e:
            idx_info["error_db"] = str(e)

    # Node state
    idx_info["node"] = {
        "running": NODE.running,
        "height": NODE.last_known_height,
        "max_height": NODE.last_known_max,
        "summary": f"chạy {((time.time() - NODE.started_at) / 60):.1f} phút" if NODE.started_at else "chưa chạy",
    }

    return jsonify(idx_info)

# ---------- INIT ----------
@app.post("/api/init")
def api_init():
    body = request.get_json(silent=True) or {}
    ledger = (body.get("ledger_dir") or "").strip()
    network = (body.get("network") or CFG.network).strip()
    force = bool(body.get("force"))

    if not ledger:
        return jsonify({"error": "Thiếu ledger_dir"}), 400
    ledger_p = Path(ledger).expanduser()
    if not ledger_p.is_dir():
        return jsonify({"error": f"Thư mục không tồn tại: {ledger_p}"}), 400

    cmd = build_cli_cmd("init", "--ledger-dir", str(ledger_p),
                        "--db", str(db_path(network)), network=network)
    if force:
        cmd.append("--force")

    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=3600)
        output = (r.stdout or "") + (r.stderr or "")
        ok = r.returncode == 0
        if ok:
            CFG.set("network", network)
        return jsonify({"success": ok, "cmd": " ".join(cmd), "output": output.strip()[-8000:]})
    except subprocess.TimeoutExpired:
        return jsonify({"success": False, "output": "Lệnh init quá 1 giờ — dừng."}), 200
    except FileNotFoundError as e:
        return jsonify({
            "success": False,
            "output": f"Không tìm thấy lệnh: {e}\n"
                      "Hãy build trước: cargo build --release -p amaru-index\n"
                      "hoặc đặt index_binary_path/settings.json",
        }), 200

# ---------- SYNC ----------
@app.post("/api/sync")
def api_sync():
    if INDEX_STATE == "syncing":
        return jsonify({"error": "Sync đang chạy"}), 409

    body = request.get_json(silent=True) or {}
    retention = int(body.get("retention") or 2160)
    peer = (body.get("peer") or "127.0.0.1:3001").strip()
    network = (body.get("network") or CFG.network).strip()

    with INDEX_LOCK:
        INDEX_STATE = "syncing"
        INDEX_SYNC_PROC = None
        NODE.trace_log.clear()

    cmd = build_cli_cmd("sync", "--retention", str(retention),
                        "--db", str(db_path(network)), network=network)
    if peer and peer != "127.0.0.1:3001":
        cmd += ["--peer", peer]

    NODE.log("$ " + " ".join(cmd), "l-info")
    try:
        proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                text=True, bufsize=1)
    except FileNotFoundError as e:
        INDEX_STATE = "error"
        NODE.log(f"Không tìm thấy lệnh: {e}", "l-err")
        return jsonify({"error": f"Không tìm thấy lệnh: {e}. Build: cargo build --release -p amaru-index"}), 400

    with INDEX_LOCK:
        INDEX_SYNC_PROC = proc
    threading.Thread(target=_sync_reader, args=(proc,), daemon=True).start()
    return jsonify({"started": True, "cmd": " ".join(cmd)})

def _sync_reader(proc: subprocess.Popen):
    streams = [proc.stdout, proc.stderr]
    def read_stream(stream, is_err):
        for raw in iter(stream.readline, ""):
            line = raw.rstrip()
            if not line:
                continue
            cls = "l-info"
            low = line.lower()
            if "error" in low or "fail" in low:
                cls = "l-err"
            elif "rollback" in low or "warn" in low:
                cls = "l-warn"
            elif "applied" in low or "rollforward" in low or "tip" in low or "synced" in low:
                cls = "l-ok"
            INDEX_SYNC_PROC = proc  # lưu reference
            with INDEX_LOCK:
                INDEX_SYNC_PROC.log(line, cls)
    threads = [threading.Thread(target=read_stream, args=(s, i == 1), daemon=True)
               for i, s in enumerate(streams) if s]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    rc = proc.poll()
    with INDEX_LOCK:
        INDEX_SYNC_PROC = None
        INDEX_STATE = "initialized"
        INDEX_SYNC_PROC.log(f"[sync] kết thúc (code {rc})", "l-ok" if rc == 0 else "l-err")

# ---------- NODE ----------
@app.post("/api/node/start")
def api_node_start():
    global NODE_PROC  # noqa: ENFORCE
    if NODE.running:
        return jsonify({"error": "Node đang chạy"}), 409

    network = request.get_json(silent=True).get("network") or CFG.network
    data = data_dir()

    # Kiểm tra DB bootstrap
    ledger_db = data / f"ledger.{network}.db"
    chain_db = data / f"chain.{network}.db"
    if not ledger_db.is_dir() and not ledger_db.exists():
        return jsonify({"error": f"Chua bootstrap — khong thay {ledger_db}. Vao tab Bootstrap truoc."}), 400
    if not chain_db.is_dir() and not chain_db.exists():
        # Chắc chắn user đãbootstrap, nếu chưa thì thông báo nhưng vẫn cho chạy (might fail later)
        pass

    cmd = build_cli_cmd("node", "run", "--network", network, "--log-json", "--tui=false")
    try:
        proc = subprocess.Popen(cmd, cwd=str(data),
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                text=True, bufsize=1,
                                env={**os.environ, "AMARU_TRACE": "error,amaru=info,amaru_pure_stage=warn"})
    except FileNotFoundError as e:
        return jsonify({"error": f"Khong tim thay lenh: {e}"}), 400

    NODE.proc = proc
    NODE.started_at = time.time()
    NODE.last_known_height = None
    NODE.last_known_max = None
    NODE.trace_log.clear()

    threading.Thread(target=_node_reader, args=(proc,), daemon=True).start()
    return jsonify({"started": True, "cmd": " ".join(cmd)})

@app.post("/api/node/stop")
def api_node_stop():
    global NODE_PROC
    if not NODE.running:
        return jsonify({"stopped": False, "note": "khong co node nao dang chay"})
    proc = NODE.proc
    try:
        proc.terminate()
        try:
            proc.wait(timeout=8)
        except subprocess.TimeoutExpired:
            proc.kill()
        NODE.log("[node] da dung nguoi dung", "l-warn")
    except Exception as e:
        return jsonify({"error": str(e)}), 500
    NODE.proc = None
    NODE.started_at = None
    NODE.last_known_height = None
    NODE.last_known_max = None
    return jsonify({"stopped": True})

@app.get("/api/node/state")
def api_node_state():
    logs = NODE.drain()
    return jsonify({
        "running": NODE.running,
        "height": NODE.last_known_height,
        "max_height": NODE.last_known_max,
        "summary": f"chay {(time.time() - NODE.started_at)/60:.1f} phut" if NODE.started_at else "chua chay",
        "logs": logs[-100:],  # chỉ trả 100 log cuối
    })

# ---------- QUERY ----------
@app.post("/api/query/address")
def api_query_address():
    addr_hex = (request.get_json(silent=True) or {}).get("address", "").strip().lower().removeprefix("0x")
    if not addr_hex or len(addr_hex) % 2 != 0 or not re.fullmatch(r"[0-9a-f]+", addr_hex):
        return jsonify({"error": "Address hex khong hop le"}), 400
    addr = bytes.fromhex(addr_hex)

    p = db_path()
    if not p.exists():
        return jsonify({"error": "Chua co index DB — hay chay init truoc"}), 400
    try:
        conn = open_db_ro(p)
        rows = conn.execute(
            "SELECT policy, asset_name, quantity FROM payment_assets WHERE address_bytes = ?"
            " ORDER BY policy, asset_name", (addr,)).fetchall()
        conn.close()
    except sqlite3.Error as e:
        return jsonify({"error": f"Loi SQLite: {e}"}), 500
    return jsonify({"assets": [
        {"policy": hexify(r["policy"]), "asset_name": hexify(r["asset_name"]),
         "quantity": r["quantity"]} for r in rows]})

@app.post("/api/query/stake")
def api_query_stake():
    body = request.get_json(silent=True) or {}
    kind = int(body.get("kind", 0))
    hash_hex = (body.get("hash") or "").strip().lower()
    if len(hash_hex) != 28 * 2 or not re.fullmatch(r"[0-9a-f]+", hash_hex):
        return jsonify({"error": "Hash phai 56 ky tu hex (28 bytes)"}), 400
    h = bytes.fromhex(hash_hex)

    p = db_path()
    if not p.exists():
        return jsonify({"error": "Chua co index DB — hay chay init truoc"}), 400
    try:
        conn = open_db_ro(p)
        rows = conn.execute(
            "SELECT policy, asset_name, quantity FROM stake_assets"
            " WHERE stake_kind = ? AND stake_hash = ? ORDER BY policy, asset_name",
            (kind, h)).fetchall()
        conn.close()
    except sqlite3.Error as e:
        return jsonify({"error": f"Loi SQLite: {e}"}), 500
    return jsonify({"assets": [
        {"policy": hexify(r["policy"]), "asset_name": hexify(r["asset_name"]),
         "quantity": r["quantity"]} for r in rows]})

# ---------- EXPORT ----------
def _export_to(path: Path) -> dict:
    p = db_path()
    if not p.exists():
        raise RuntimeError("Chua co index DB — hay chay init truoc")

    conn = open_db_ro(p)
    def rows_to_dicts(sql: str):
        return [dict(r) for r in conn.execute(sql).fetchall()]

    data = {
        "exported_at": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
        "db_file": str(p),
        "addresses": rows_to_dicts(
            "SELECT hex(address_bytes) AS address_hex, bech32, address_type,"
            " payment_credential_kind, hex(payment_credential_hash) AS payment_hash,"
            " stake_ref_type, stake_credential_kind,"
            " hex(stake_credential_hash) AS stake_hash,"
            " pointer_slot, pointer_transaction, pointer_certificate, network"
            " FROM addresses"),
        "asset_utxos": rows_to_dicts(
            "SELECT hex(outpoint_transaction) AS tx_hex, outpoint_index,"
            " hex(address_bytes) AS address_hex FROM asset_utxos"),
        "utxo_assets": rows_to_dicts(
            "SELECT hex(outpoint_transaction) AS tx_hex, outpoint_index,"
            " hex(policy) AS policy_hex, hex(asset_name) AS asset_name_hex, quantity"
            " FROM utxo_assets"),
        "payment_assets": rows_to_dicts(
            "SELECT hex(address_bytes) AS address_hex, hex(policy) AS policy_hex,"
            " hex(asset_name) AS asset_name_hex, quantity FROM payment_assets"),
        "stake_assets": rows_to_dicts(
            "SELECT stake_kind, hex(stake_hash) AS stake_hash_hex,"
            " hex(policy) AS policy_hex, hex(asset_name) AS asset_name_hex, quantity"
            " FROM stake_assets"),
        "blocks": rows_to_dicts(
            "SELECT height, slot, hex(hash) AS hash_hex, hex(parent_hash) AS parent_hash,"
            " timestamp FROM blocks ORDER BY height"),
    }
    conn.close()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2), encoding="utf-8")
    return {
        "path": str(path),
        "size": path.stat().st_size,
        "size_text": fmt_bytes(path.stat().st_size),
        "counts": {k: len(v) for k, v in data.items() if isinstance(v, list)},
    }

@app.post("/api/export")
def api_export():
    body = request.get_json(silent=True) or {}
    raw = (body.get("path") or "").strip()
    if not raw:
        return jsonify({"error": "Thieu path"}), 400
    path = Path(raw).expanduser()
    if not path.is_absolute():
        path = data_dir() / path
    try:
        result = _export_to(path)
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 400

@app.get("/api/export/download")
def api_export_download():
    raw = request.args.get("path", "")
    path = Path(raw).expanduser()
    if not path.is_absolute():
        path = data_dir() / path
    if not path.is_file():
        return jsonify({"error": "File khong ton tai"}), 404
    return send_file(path, as_attachment=True)

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
if __name__ == "__main__":
    print(f"Amaru Complete Web UI -> http://{HOST}:{PORT}")
    print(f"data_dir = {data_dir()}  |  network = {CFG.network}")
    app.run(host=HOST, port=PORT, debug=False, threaded=True)
