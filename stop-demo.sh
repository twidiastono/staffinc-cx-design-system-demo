#!/bin/bash
# =============================================================================
# Staffinc CX Design System — LOCAL DEMO SERVER : STOP
# Menghentikan HANYA server milik project ini:
#   - Job launchd (com.staffinc.cx-demo) → `launchctl bootout` (hanya label
#     itu; proses/proses label lain tidak disentuh).
#   - Server manual (nohup) → kill dengan validasi PID (hidup + cwd == folder
#     project + python). Proses lain tidak disentuh.
# =============================================================================
set -u

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_DIR="$PROJECT_DIR/.local"
PID_FILE="$LOCAL_DIR/server.pid"
PORT_FILE="$LOCAL_DIR/server.port"
MODE_FILE="$LOCAL_DIR/server.mode"
PLIST="$HOME/Library/LaunchAgents/com.staffinc.cx-demo.plist"
LABEL="com.staffinc.cx-demo"
DOMAIN="gui/$(id -u)"

cwd_of() { lsof -a -d cwd -p "$1" -Fn 2>/dev/null | sed -n 's/^n//p' | head -1; }
listener_pid() { lsof -tiTCP:"$1" -sTCP:LISTEN 2>/dev/null | head -1; }
port_of() { lsof -nP -iTCP -sTCP:LISTEN -a -p "$1" 2>/dev/null | awk '{print $NF}' | grep -oE '[0-9]+$' | head -1; }
is_our_server() {
  local pid="$1"
  [ -n "$pid" ] || return 1
  kill -0 "$pid" 2>/dev/null || return 1
  [ "$(cwd_of "$pid")" = "$PROJECT_DIR" ] || return 1
  lsof -p "$pid" 2>/dev/null | head -2 | grep -qi "python" || return 1
  return 0
}
launchd_registered() { launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; }
launchd_pid() { launchctl print "$DOMAIN/$LABEL" 2>/dev/null | awk '/ pid = /{print $NF; exit}'; }

QUIET="${QUIET:-0}"
say() { [ "$QUIET" = "1" ] || echo "$@"; }

# --- A. Job launchd terdaftar? → bootout (hanya milik kita) ---
if launchd_registered; then
  pid="$(launchd_pid)"
  port=""
  [ -n "$pid" ] && port="$(port_of "$pid")"
  [ -z "$port" ] && port="$(cat "$PORT_FILE" 2>/dev/null)"
  if [ -n "$pid" ]; then
    say "Menghentikan launchd job ${LABEL} (PID ${pid})..."
  else
    say "Menghentikan launchd job ${LABEL} (terdaftar, tidak jalan)..."
  fi
  launchctl bootout "$DOMAIN/$LABEL" >/dev/null 2>&1
  for _ in 1 2 3 4 5; do
    launchd_registered || break
    sleep 1
  done
  if [ -n "$port" ]; then
    for _ in 1 2 3 4 5; do
      [ -z "$(listener_pid "$port")" ] && break
      sleep 1
    done
  fi
  rm -f "$PID_FILE" "$PORT_FILE" "$MODE_FILE"
  say "Launchd job ${LABEL} dihentikan.${pid:+ (PID $pid)}"
  exit 0
fi

# --- B. Server manual (PID file / adopsi port) ---
pid=""
if [ -f "$PID_FILE" ]; then
  pid="$(cat "$PID_FILE" 2>/dev/null)"
  is_our_server "$pid" || pid=""
fi
if [ -z "$pid" ]; then
  for p in 8090 8091; do
    cand="$(listener_pid "$p")"
    if is_our_server "$cand"; then pid="$cand"; break; fi
  done
fi

if [ -z "$pid" ]; then
  say "Tidak ada server Staffinc CX Design System yang berjalan."
  rm -f "$PID_FILE" "$PORT_FILE" "$MODE_FILE"
  exit 0
fi

say "Menghentikan server manual PID ${pid}..."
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
rm -f "$PID_FILE" "$PORT_FILE" "$MODE_FILE"
say "Server manual PID $pid dihentikan."
exit 0