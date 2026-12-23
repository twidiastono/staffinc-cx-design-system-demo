#!/bin/bash
# =============================================================================
# Staffinc CX Design System — LOCAL DEMO SERVER : STATUS
# Menampilkan: mode (launchd/manual), running/stopped, PID (+PPID), port,
# project directory, local URL, HTTP response status, lokasi log & plist.
# =============================================================================
set -u

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_DIR="$PROJECT_DIR/.local"
PID_FILE="$LOCAL_DIR/server.pid"
PORT_FILE="$LOCAL_DIR/server.port"
MODE_FILE="$LOCAL_DIR/server.mode"
LOG_FILE="$LOCAL_DIR/server.log"
PLIST="$HOME/Library/LaunchAgents/com.staffinc.cx-demo.plist"
LABEL="com.staffinc.cx-demo"
DOMAIN="gui/$(id -u)"

cwd_of() { lsof -a -d cwd -p "$1" -Fn 2>/dev/null | sed -n 's/^n//p' | head -1; }
listener_pid() { lsof -tiTCP:"$1" -sTCP:LISTEN 2>/dev/null | head -1; }
port_of() { lsof -nP -iTCP -sTCP:LISTEN -a -p "$1" 2>/dev/null | awk '{print $NF}' | grep -oE '[0-9]+$' | head -1; }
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
launchd_registered() { launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; }
launchd_pid() { launchctl print "$DOMAIN/$LABEL" 2>/dev/null | awk '/ pid = /{print $NF; exit}'; }

echo "=== Staffinc CX Design System — local demo server ==="
echo "Project directory : $PROJECT_DIR"

mode=""; pid=""; port=""
# 1) launchd?
if launchd_registered; then
  lpid="$(launchd_pid)"
  if [ -n "$lpid" ]; then
    mode="launchd"; pid="$lpid"
    port="$(port_of "$lpid")"
    [ -z "$port" ] && port="$(cat "$PORT_FILE" 2>/dev/null)"
  else
    mode="launchd-registered-stopped"
  fi
fi
# 2) manual?
if [ -z "$mode" ] || [ "$mode" = "launchd-registered-stopped" ]; then
  if [ -f "$PID_FILE" ]; then
    p="$(cat "$PID_FILE" 2>/dev/null)"
    if is_our_server "$p"; then
      mode="manual"; pid="$p"
      port="$(port_of "$p")"
      [ -z "$port" ] && port="$(cat "$PORT_FILE" 2>/dev/null)"
    fi
  fi
  if [ -z "$pid" ]; then
    for p in 8090 8091; do
      cand="$(listener_pid "$p")"
      if is_our_server "$cand"; then mode="manual"; pid="$cand"; port="$p"; break; fi
    done
  fi
fi

if [ -n "$pid" ]; then
  code="$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 "http://127.0.0.1:$port/index.html" 2>/dev/null)"
  ppid="$(ppid_of "$pid")"
  echo "Status            : RUNNING"
  echo "Mode              : $mode"
  case "$mode" in
    launchd)
      echo "                    (auto-start saat login [RunAtLoad] + pulih otomatis [KeepAlive])"
      ;;
    manual)
      echo "                    (nohup + setsid — independen dari terminal; LaunchAgent mengambil alih di login berikutnya)"
      ;;
  esac
  if [ -n "$ppid" ]; then
    if [ "$ppid" = "1" ]; then
      echo "PID               : $pid  (PPID 1 = launchd)"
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
  [ "$mode" = "launchd" ] && echo "Plist             : $PLIST"
elif [ "$mode" = "launchd-registered-stopped" ]; then
  echo "Status            : REGISTERED (launchd job terdaftar, proses tidak jalan)"
  echo "Menjalankan ulang : launchctl kickstart -k $DOMAIN/$LABEL   atau ./restart-demo.sh"
  [ -f "$PLIST" ] && echo "Plist             : $PLIST"
else
  echo "Status            : STOPPED"
  echo "Cara menjalankan  : ./start-demo.sh"
  [ -f "$PLIST" ] && echo "LaunchAgent       : $PLIST (siap — auto-start saat login berikutnya)"
fi
echo "Online demo       : https://twidiastono.github.io/staffinc-cx-design-system-demo/"