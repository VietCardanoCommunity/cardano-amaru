"""Parse amaru output lines (JSON tracing format and human text format) into normalized events.

JSON format (`node run --log-json`):
  {"timestamp":"...","level":"INFO","fields":{"message":"build.version",...},"target":"amaru::setup"}

Text format (bootstrap, which has no --log-json flag):
  2026-12-19T09:34:34.588874Z  INFO amaru::bootstrap: progress.snapshots_selected snapshot_count=3 total_bytes=977700930
"""
import json
import re

# event kinds
LOG = "log"
BOOTSTRAP_STAGE = "bootstrap_stage"
BOOTSTRAP_SNAPSHOTS_SELECTED = "bootstrap_snapshots_selected"
BOOTSTRAP_DOWNLOAD = "bootstrap_download"
BOOTSTRAP_PHASE_COMPLETED = "bootstrap_phase_completed"
BOOTSTRAP_COMPLETE = "bootstrap_complete"
BOOTSTRAP_ERROR_DB_EXISTS = "bootstrap_error_db_exists"
TIP_ADOPT = "tip_adopt"
PROCESS_ERROR = "process_error"
LEDGER_TIP = "ledger_tip"
MEMPOOL_STATE = "mempool_state"
MEMPOOL_TX = "mempool_tx"
BLOCKPERF = "blockperf"
PEER_EVENT = "peer_event"
ROLLBACK_EVENT = "rollback_event"

TEXT_RE = re.compile(
    r"^(?P<ts>\S+)\s+(?P<level>TRACE|DEBUG|INFO|WARN|ERROR)\s+(?P<target>[\w:]+):\s+(?P<rest>.*)$"
)
KV_RE = re.compile(r"(\w+)=((?:\"[^\"]*\")|\S+)")


def _coerce(value):
    if isinstance(value, str):
        v = value.strip('"')
        try:
            return int(v)
        except ValueError:
            try:
                return float(v)
            except ValueError:
                return v
    return value


def _parse_kv_pairs(text):
    fields = {}
    for m in KV_RE.finditer(text):
        fields[m.group(1)] = _coerce(m.group(2))
    return fields


def parse_line(line):
    """Parse one output line. Returns event dict or None for empty lines.

    Event dict: {kind, timestamp, level, target, schema, fields, display, raw}
    """
    line = line.rstrip("\r\n")
    if not line.strip():
        return None

    obj = None
    if line.startswith("{"):
        try:
            obj = json.loads(line)
        except json.JSONDecodeError:
            obj = None

    if obj is not None:
        fields = dict(obj.get("fields") or {})
        schema = str(fields.pop("message", "") or "")
        # tracing may nest fields under span context; keep whatever is present
        event = {
            "timestamp": obj.get("timestamp", ""),
            "level": obj.get("level", "INFO"),
            "target": obj.get("target", ""),
            "schema": schema,
            "fields": fields,
        }
    else:
        m = TEXT_RE.match(line)
        if not m:
            return {
                "kind": LOG,
                "timestamp": "",
                "level": "INFO",
                "target": "",
                "schema": "",
                "fields": {},
                "display": line,
                "raw": line,
            }
        rest = m.group("rest")
        parts = rest.split(None, 1)
        schema = parts[0] if parts else ""
        fields = _parse_kv_pairs(parts[1] if len(parts) > 1 else "")
        event = {
            "timestamp": m.group("ts"),
            "level": m.group("level"),
            "target": m.group("target"),
            "schema": schema,
            "fields": fields,
        }

    # tracing span lifecycle events (enter/exit/close/new) carry no dashboard or
    # diagnostic value and account for the bulk of output volume - drop them early.
    if event["schema"] in ("enter", "exit", "close", "new"):
        return None

    event["raw"] = line
    event["kind"] = _classify(event)
    event["display"] = _display(event)
    return event


def _classify(event):
    schema = event["schema"].lower()
    target = (event.get("target") or "").lower()
    fields = event["fields"]
    level = event["level"]
    combined = f"{target}|{schema}"

    if level == "ERROR":
        return PROCESS_ERROR

    if "db_ledger" in schema and "exist" in schema or "db_chain" in schema and "exist" in schema:
        return BOOTSTRAP_ERROR_DB_EXISTS

    if "snapshots_selected" in schema:
        return BOOTSTRAP_SNAPSHOTS_SELECTED
    if schema.endswith("progress.download") or "progress.download" in schema:
        return BOOTSTRAP_DOWNLOAD
    if "phase_completed" in schema:
        return BOOTSTRAP_PHASE_COMPLETED
    if schema.endswith("progress.complete") or "progress.complete" in schema:
        return BOOTSTRAP_COMPLETE
    if "progress.stage" in schema:
        return BOOTSTRAP_STAGE

    # --- node runtime events ---------------------------------------------
    # consensus tip adoption (has max_block_height) vs ledger tip update (has density+epoch)
    if "adopt" in schema and "block_height" in fields and "max_block_height" in fields:
        return TIP_ADOPT

    if "density" in fields and "slot_in_epoch" in fields:
        return LEDGER_TIP

    if "tx_count" in fields and "size_bytes" in fields:
        return MEMPOOL_STATE

    if "mempool" in combined or "transaction" in combined:
        if any(k in schema for k in ("accepted", "rejected", "evicted", "received")) and "id" in fields:
            return MEMPOOL_TX

    if "blockperf" in combined or "slot_latency_ms" in fields:
        return BLOCKPERF

    if "peer_selection" in combined or "peer" in fields and any(
        k in schema for k in ("added", "disconnected", "removed", "demoted", "promoted", "connected", "remote_use")
    ):
        return PEER_EVENT

    if "roll_backward" in schema or "switch_fork" in schema or "rollback" in schema:
        return ROLLBACK_EVENT

    return LOG


def _display(event):
    schema = event["schema"]
    fields = event["fields"]
    if fields:
        kv = " ".join(f"{k}={v}" for k, v in fields.items())
        return f"{schema} {kv}".strip()
    return schema or event["raw"]


def format_bytes(n):
    try:
        n = float(n)
    except (TypeError, ValueError):
        return str(n)
    for unit in ("B", "KiB", "MiB", "GiB"):
        if n < 1024 or unit == "GiB":
            return f"{n:.1f} {unit}" if unit != "B" else f"{int(n)} B"
        n /= 1024
    return f"{n:.1f} GiB"
