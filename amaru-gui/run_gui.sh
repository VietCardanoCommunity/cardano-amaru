#!/usr/bin/env bash
# Chay Amaru Node Manager GUI trong moi truong headless (Xvfb) hoac display thuc.
# Cach dung:
#   ./run_gui.sh              # tu dong: dung $DISPLAY neu co, khoi tao Xvfb :99 neu khong
#   ./run_gui.sh :99          # chi dinh display cu the

set -u

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

DISP="${1:-}"
if [ -z "$DISP" ]; then
  if [ -n "${DISPLAY:-}" ]; then
    DISP="$DISPLAY"
  else
    DISP=":99"
  fi
fi

export DISPLAY="$DISP"

# Neu display bat dau bang :N va chua co X server, khoi dong Xvfb
if [[ "$DISP" == :* ]]; then
  NUM="${DISP#:}"
  NUM="${NUM%%.*}"
  if [ ! -e "/tmp/.X11-unix/X$NUM" ]; then
    echo "[run_gui] Khoi dong Xvfb tren $DISP (1440x900x24)..."
    mkdir -p /tmp/.X11-unix
    Xvfb "$DISP" -screen 0 1440x900x24 -nolisten tcp >/tmp/xvfb.log 2>&1 &
    XVFB_PID=$!
    for i in $(seq 1 50); do
      [ -e "/tmp/.X11-unix/X$NUM" ] && break
      sleep 0.1
    done
    if [ ! -e "/tmp/.X11-unix/X$NUM" ]; then
      echo "[run_gui] Loi: Xvfb khong khoi dong duoc. Xem /tmp/xvfb.log" >&2
      exit 1
    fi
    echo "[run_gui] Xvfb da chay (PID $XVFB_PID)."
  fi
fi

echo "[run_gui] DISPLAY=$DISPLAY"
echo "[run_gui] Khoi dong Amaru Node Manager..."
exec python3 "$DIR/main.py"