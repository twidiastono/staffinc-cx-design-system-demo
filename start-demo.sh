#!/bin/bash
# =============================================================================
# Staffinc CX Design System — LOCAL DEMO SERVER : START
# Menjalankan `python3 -m http.server` sebagai background process (nohup)
# yang TIDAK bergantung pada sesi terminal WorkBuddy.
# PID + port + log disimpan di .local/ (dikecualikan dari ZIP & GitHub Pages).
#
# Aturan:
#   - Port 8090 target utama; bila dipakai proses lain → fallback 8091
#     (proses pemillik port TIDAK dihentikan).
#   - Server project ini sudah jalan (PID file / port+cwd cocok) → report,
#     tidak duplikat.
# =============================================================================
set -u

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_DIR="$PROJECT_DIR/.local"
PID_FILE="$LOCAL_DIR/server.pid"
PORT_FILE="$LOCAL_DIR/server.port"
LOG_FILE="$LOCAL_DIR/server.log"

mkdir -p "$LOCAL_DIR"

if [ ! -f "$PROJECT_DIR/index.html" ]; then
  echo "ERROR: index.html tidak ditemukan di $PROJECT_DIR — lokasi project berubah?" >&2
  exit 1
fi

cwd_of() { lsof -a -d cwd -p "$1" -Fn 2>/dev/null | sed -n 's/^n//p' | head -1; }
listener_pid() { lsof -tiTCP:"$1" -sTCP:LISTEN 2>/dev/null | head -1; }
# Server "milik project ini" = proses hidup + cwd == PROJECT_DIR + python
is_our_server() {
  local pid="$1"
  [ -n "$pid" ] || return 1
  kill -0 "$pid" 2>/dev/null || return 1
  [ "$(cwd_of "$pid")" = "$PROJECT_DIR" ] || return 1
  lsof -p "$pid" 2>/dev/null | head -2 | grep -qi "python" || return 1
  return 0
}
health_code() {
  curl -s -o /dev/null -w "%{http_code}" --max-time 3 "http://127.0.0.1:$1/index.html" 2>/dev/null
}

# --- 1. Sudah dikelola kita (PID file valid)? ---
if [ -f "$PID_FILE" ]; then
  pid="$(cat "$PID_FILE" 2>/dev/null)"
  if is_our_server "$pid"; then
    port="$(cat "$PORT_FILE" 2>/dev/null || echo 8090)"
    code="$(health_code "$port")"
    echo "Server sudah berjalan — PID $pid, port $port (HTTP $code)"
    echo "URL: http://localhost:$port/"
    [ "$code" != "200" ] && echo "NOTE: health check bukan 200 — coba ./restart-demo.sh"
    exit 0
  fi
  rm -f "$PID_FILE" "$PORT_FILE"
fi

# --- 2. Pilih port: 8090 → 8091 (jangan bunuh proses asing) ---
PORT=""; ADOPT=0
for p in 8090 8091; do
  holder="$(listener_pid "$p")"
  if [ -z "$holder" ]; then PORT="$p"; break; fi
  if is_our_server "$holder"; then PORT="$p"; ADOPT=1; break; fi
done
if [ -z "$PORT" ]; then
  echo "ERROR: port 8090 dan 8091 sama-sama dipakai proses lain." >&2
  echo "Cek: lsof -nP -iTCP:8090-8091 -sTCP:LISTEN" >&2
  exit 1
fi

# --- 3. Jalankan (setsid + nohup → own session, bertahan setelah terminal/sesi ditutup) ---
cd "$PROJECT_DIR"
if [ "$ADOPT" = "1" ]; then
  pid="$holder"
  echo "Mengadopsi server project yang sudah ada di port $PORT (PID $pid)…"
else
  : > "$LOG_FILE"
  # os.setsid() membuat session/process-group baru sehingga server tidak ikut
  # mati saat cleanup proses grup shell pemanggil; execvp mengganti proses
  # tanpa fork tambahan (PID tetap sama).
  nohup python3 -c "import os; os.setsid(); os.execvp('python3', ['python3','-m','http.server','$PORT','--bind','127.0.0.1'])" >> "$LOG_FILE" 2>&1 &
  pid="$!"
  disown "$pid" 2>/dev/null || true
fi
echo "$pid" > "$PID_FILE"
echo "$PORT" > "$PORT_FILE"

# --- 4. Health check ---
code=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
  code="$(health_code "$PORT")"
  [ "$code" = "200" ] && break
  sleep 1
done

echo "----------------------------------------------------------------"
echo "Staffinc CX Design System — local demo server"
echo "  PID   : $pid"
echo "  Port  : $PORT"
echo "  URL   : http://localhost:$PORT/  (juga http://127.0.0.1:$PORT/)"
echo "  Dir   : $PROJECT_DIR"
echo "  Log   : $LOG_FILE"
echo "  HTTP  : $code (/index.html)"
echo "----------------------------------------------------------------"
if [ "$code" != "200" ]; then
  echo "WARNING: health check bukan 200 — cek log di atas / jalankan ./restart-demo.sh" >&2
  exit 1
fi
exit 0