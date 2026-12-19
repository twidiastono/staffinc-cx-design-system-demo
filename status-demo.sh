#!/bin/bash
# =============================================================================
# Staffinc CX Design System — LOCAL DEMO SERVER : STATUS
# Menampilkan: running/stopped, port, PID (+PPID), project directory,
# local URL, HTTP response status, lokasi log.
# =============================================================================
set -u

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_DIR="$PROJECT_DIR/.local"
PID_FILE="$LOCAL_DIR/server.pid"
PORT_FILE="$LOCAL_DIR/server.port"
LOG_FILE="$LOCAL_DIR/server.log"

cwd_of() { lsof -a -d cwd -p "$1" -Fn 2>/dev/null | sed -n 's/^n//p' | head -1; }
listener_pid() { lsof -tiTCP:"$1" -sTCP:LISTEN 2>/dev/null | head -1; }
# PPID via ps; fallback ke proc_pidinfo (Python) bila ps tidak tersedia.
ppid_of() {
  local v
  v="$(ps -o ppid= -p "$1" 2>/dev/null | tr -d ' ')"
  if [ -n "$v" ]; then echo "$v"; return; fi
  v="$(python3 - "$1" <<'PYEOF' 2>/dev/null
import ctypes, ctypes.util, sys
libc = ctypes.CDLL(ctypes.util.find_library('c'))
libc.proc_pidinfo.argtypes = [ctypes.c_int, ctypes.c_int, ctypes.c_ulonglong, ctypes.c_void_p, ctypes.c_int]
libc.proc_pidinfo.restype = ctypes.c_int
pid = int(sys.argv[1])
buf = (ctypes.c_int32 * 64)()
n = libc.proc_pidinfo(pid, 2, 0, ctypes.c_void_p(ctypes.addressof(buf)), 256)
if n >= 20 and buf[3] == pid:
    print(buf[4])
PYEOF
)"
  echo "$v"
}
is_our_server() {
  local pid="$1"
  [ -n "$pid" ] || return 1
  kill -0 "$pid" 2>/dev/null || return 1
  [ "$(cwd_of "$pid")" = "$PROJECT_DIR" ] || return 1
  lsof -p "$pid" 2>/dev/null | head -2 | grep -qi "python" || return 1
  return 0
}

pid=""; port=""
if [ -f "$PID_FILE" ]; then
  p="$(cat "$PID_FILE" 2>/dev/null)"
  if is_our_server "$p"; then
    pid="$p"
    port="$(cat "$PORT_FILE" 2>/dev/null)"
  fi
fi
if [ -z "$pid" ]; then
  for p in 8090 8091; do
    cand="$(listener_pid "$p")"
    if is_our_server "$cand"; then pid="$cand"; port="$p"; break; fi
  done
fi

echo "=== Staffinc CX Design System — local demo server ==="
echo "Project directory : $PROJECT_DIR"
if [ -n "$pid" ]; then
  if [ -z "$port" ]; then
    port="$(lsof -nP -iTCP -sTCP:LISTEN -a -p "$pid" 2>/dev/null | awk '{print $NF}' | grep -oE '[0-9]+$' | head -1)"
  fi
  code="$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "http://127.0.0.1:$port/index.html" 2>/dev/null)"
  ppid="$(ppid_of "$pid")"
  echo "Status            : RUNNING"
  if [ -n "$ppid" ]; then
    if [ "$ppid" = "1" ]; then
      echo "PID               : $pid  (PPID 1 = launchd — independen dari sesi WorkBuddy)"
    else
      echo "PID               : $pid  (PPID $ppid)"
    fi
  else
    echo "PID               : $pid  (PPID tidak diketahui — ps tidak tersedia)"
  fi
  echo "Port              : $port"
  echo "Local URL         : http://localhost:$port/  (juga http://127.0.0.1:$port/)"
  echo "HTTP /index.html  : $code"
  echo "Log               : $LOG_FILE"
else
  echo "Status            : STOPPED"
  echo "Cara menjalankan  : ./start-demo.sh"
fi
echo "Online demo       : https://twidiastono.github.io/staffinc-cx-design-system-demo/"