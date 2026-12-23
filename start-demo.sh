#!/bin/bash
# =============================================================================
# Staffinc CX Design System — LOCAL DEMO SERVER : START (launchd-first)
#
# Urutan prioritas:
#   1. Job launchd (com.staffinc.cx-demo) sudah terdaftar & jalan → report
#      (tanpa duplikat).
#   2. Server manual (nohup) sudah jalan (PID file / port+cwd+python) → report.
#   3. Selain itu:
#      a. Tulis LaunchAgent plist (absolute path, --directory = document root,
#         RunAtLoad + KeepAlive) lalu coba `launchctl bootstrap`.
#      b. Bila bootstrap gagal (konteks sandbox/izin) → fallback server
#         nohup + os.setsid() (tetap independen dari terminal).
#      Port: 8090 utama; bila dipakai proses lain → 8091 (pemilik port TIDAK
#      dihentikan). Kedua port dipakai proses lain → error.
#
# PID + port + mode + log disimpan di .local/ (dikecualikan dari ZIP & Pages).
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
PY="/usr/bin/python3"
PORT_MAIN=8090
PORT_ALT=8091

mkdir -p "$LOCAL_DIR"

if [ ! -f "$PROJECT_DIR/index.html" ]; then
  echo "ERROR: index.html tidak ditemukan di $PROJECT_DIR — lokasi project berubah?" >&2
  exit 1
fi

cwd_of() { lsof -a -d cwd -p "$1" -Fn 2>/dev/null | sed -n 's/^n//p' | head -1; }
listener_pid() { lsof -tiTCP:"$1" -sTCP:LISTEN 2>/dev/null | head -1; }
port_of() { lsof -nP -iTCP -sTCP:LISTEN -a -p "$1" 2>/dev/null | awk '{print $NF}' | grep -oE '[0-9]+$' | head -1; }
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
launchd_registered() { launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; }
launchd_pid() { launchctl print "$DOMAIN/$LABEL" 2>/dev/null | awk '/ pid = /{print $NF; exit}'; }

report() {
  local mode="$1" pid="$2" port="$3" code="$4"
  echo "----------------------------------------------------------------"
  echo "Staffinc CX Design System — local demo server"
  echo "  Mode  : $mode"
  echo "  PID   : $pid"
  echo "  Port  : $port"
  echo "  URL   : http://localhost:$port/  (juga http://127.0.0.1:$port/)"
  echo "  Dir   : $PROJECT_DIR"
  echo "  Log   : $LOG_FILE"
  echo "  HTTP  : $code (/index.html)"
  echo "----------------------------------------------------------------"
}

# --- 1. Job launchd sudah terdaftar & jalan? (tanpa duplikat) ---
if launchd_registered; then
  pid="$(launchd_pid)"
  if [ -n "$pid" ]; then
    port="$(port_of "$pid")"
    [ -z "$port" ] && port="$(cat "$PORT_FILE" 2>/dev/null || echo "$PORT_MAIN")"
    code="$(health_code "$port")"
    echo "$pid" > "$PID_FILE"; echo "$port" > "$PORT_FILE"; echo "launchd" > "$MODE_FILE"
    report "launchd ($LABEL — auto-start saat login + KeepAlive)" "$pid" "$port" "$code"
    if [ "$code" != "200" ]; then
      echo "NOTE: health check bukan 200 — coba ./restart-demo.sh"
    elif [ "$port" != "$PORT_MAIN" ]; then
      [ -z "$(listener_pid "$PORT_MAIN")" ] && \
        echo "NOTE: jalan di port $port; port $PORT_MAIN bebas — ./restart-demo.sh untuk pindah."
    fi
    exit 0
  fi
fi

# --- 2. Server manual sudah jalan? ---
if [ -f "$PID_FILE" ]; then
  pid="$(cat "$PID_FILE" 2>/dev/null)"
  if is_our_server "$pid"; then
    port="$(port_of "$pid")"
    [ -z "$port" ] && port="$(cat "$PORT_FILE" 2>/dev/null || echo "$PORT_MAIN")"
    code="$(health_code "$port")"
    echo "$port" > "$PORT_FILE"; echo "manual" > "$MODE_FILE"
    report "manual (nohup)" "$pid" "$port" "$code"
    [ "$code" != "200" ] && echo "NOTE: health check bukan 200 — coba ./restart-demo.sh"
    exit 0
  fi
  rm -f "$PID_FILE" "$PORT_FILE" "$MODE_FILE"
fi

# --- 3. Pilih port: 8090 → 8091 (jangan bunuh proses asing) ---
PORT=""; CONFLICT=""
for p in "$PORT_MAIN" "$PORT_ALT"; do
  holder="$(listener_pid "$p")"
  if [ -z "$holder" ]; then PORT="$p"; break; fi
  if is_our_server "$holder"; then
    # server lama project ini tanpa PID file → adopsi
    acode="$(health_code "$p")"
    echo "$holder" > "$PID_FILE"; echo "$p" > "$PORT_FILE"; echo "manual" > "$MODE_FILE"
    report "manual (nohup, adopsi)" "$holder" "$p" "$acode"
    [ "$acode" != "200" ] && echo "NOTE: health check bukan 200 — coba ./restart-demo.sh"
    exit 0
  fi
  CONFLICT="$holder"
done
if [ -z "$PORT" ]; then
  echo "ERROR: port $PORT_MAIN dan $PORT_ALT sama-sama dipakai proses lain." >&2
  [ -n "$CONFLICT" ] && echo "  (contoh pemilik: PID $CONFLICT)" >&2
  echo "Cek: lsof -nP -iTCP:$PORT_MAIN-$PORT_ALT -sTCP:LISTEN" >&2
  exit 1
fi
[ -n "$CONFLICT" ] && echo "NOTE: port $PORT_MAIN dipakai proses lain (PID $CONFLICT) — memakai $PORT."

# --- 4. Tulis LaunchAgent plist (absolute path + document root eksplisit) ---
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>$PY</string>
        <string>-m</string>
        <string>http.server</string>
        <string>$PORT</string>
        <string>--bind</string>
        <string>127.0.0.1</string>
        <string>--directory</string>
        <string>$PROJECT_DIR</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>$LOG_FILE</string>
    <key>StandardErrorPath</key>
    <string>$LOG_FILE</string>
</dict>
</plist>
EOF

# --- 5. Coba launchd bootstrap; fallback nohup bila gagal ---
MODE=""; pid=""
launchctl bootout "$DOMAIN/$LABEL" >/dev/null 2>&1 || true   # bersihkan job stale
if launchctl bootstrap "$DOMAIN" "$PLIST" 2>/dev/null; then
  for _ in 1 2 3 4 5; do
    pid="$(launchd_pid)"
    [ -n "$pid" ] && break
    sleep 1
  done
fi
if [ -n "$pid" ]; then
  MODE="launchd"
  echo "Mode: launchd LaunchAgent ($LABEL) — auto-start saat login + KeepAlive."
else
  MODE="manual"
  echo "NOTE: launchctl bootstrap tidak tersedia di konteks ini — memakai fallback nohup."
  echo "      LaunchAgent plist siap di $PLIST (auto-start saat login berikutnya)."
  launchctl bootout "$DOMAIN/$LABEL" >/dev/null 2>&1 || true  # cegah job duplikat
  cd "$PROJECT_DIR"
  nohup "$PY" -c "import os; os.setsid(); os.execvp('$PY', ['$PY','-m','http.server','$PORT','--bind','127.0.0.1','--directory','$PROJECT_DIR'])" >> "$LOG_FILE" 2>&1 &
  pid="$!"
  disown "$pid" 2>/dev/null || true
fi

echo "$pid" > "$PID_FILE"
echo "$PORT" > "$PORT_FILE"
echo "$MODE" > "$MODE_FILE"

# --- 6. Health check ---
code=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
  code="$(health_code "$PORT")"
  [ "$code" = "200" ] && break
  sleep 1
done

if [ "$MODE" = "launchd" ]; then
  report "launchd ($LABEL — auto-start saat login + KeepAlive)" "$pid" "$PORT" "$code"
else
  report "manual (nohup + setsid — independen dari terminal)" "$pid" "$PORT" "$code"
fi
if [ "$code" != "200" ]; then
  echo "WARNING: health check bukan 200 — cek log / jalankan ./restart-demo.sh" >&2
  exit 1
fi
exit 0