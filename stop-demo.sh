#!/bin/bash
# =============================================================================
# Staffinc CX Design System — LOCAL DEMO SERVER : STOP
# Menghentikan HANYA proses server milik project ini (validasi PID:
# proses hidup + cwd == folder project + python). Proses lain tidak disentuh.
# =============================================================================
set -u

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_DIR="$PROJECT_DIR/.local"
PID_FILE="$LOCAL_DIR/server.pid"
PORT_FILE="$LOCAL_DIR/server.port"

cwd_of() { lsof -a -d cwd -p "$1" -Fn 2>/dev/null | sed -n 's/^n//p' | head -1; }
listener_pid() { lsof -tiTCP:"$1" -sTCP:LISTEN 2>/dev/null | head -1; }
is_our_server() {
  local pid="$1"
  [ -n "$pid" ] || return 1
  kill -0 "$pid" 2>/dev/null || return 1
  [ "$(cwd_of "$pid")" = "$PROJECT_DIR" ] || return 1
  lsof -p "$pid" 2>/dev/null | head -2 | grep -qi "python" || return 1
  return 0
}

QUIET="${QUIET:-0}"
say() { [ "$QUIET" = "1" ] || echo "$@"; }

pid=""
if [ -f "$PID_FILE" ]; then
  pid="$(cat "$PID_FILE" 2>/dev/null)"
  is_our_server "$pid" || pid=""
fi
if [ -z "$pid" ]; then
  # adopsi: cari di port 8090/8091 proses dengan cwd == project ini
  for p in 8090 8091; do
    cand="$(listener_pid "$p")"
    if is_our_server "$cand"; then pid="$cand"; break; fi
  done
fi

if [ -z "$pid" ]; then
  say "Tidak ada server Staffinc CX Design System yang berjalan."
  rm -f "$PID_FILE" "$PORT_FILE"
  exit 0
fi

say "Menghentikan server PID ${pid}..."
kill "$pid" 2>/dev/null
alive=1
for _ in 1 2 3 4 5; do
  kill -0 "$pid" 2>/dev/null || { alive=0; break; }
  sleep 1
done
if [ "$alive" = "1" ]; then
  say "PID $pid tidak merespons TERM — mengirim KILL."
  kill -9 "$pid" 2>/dev/null
fi
rm -f "$PID_FILE" "$PORT_FILE"
say "Server PID $pid dihentikan."
exit 0