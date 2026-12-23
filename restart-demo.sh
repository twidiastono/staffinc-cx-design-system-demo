#!/bin/bash
# =============================================================================
# Staffinc CX Design System — LOCAL DEMO SERVER : RESTART
# 1) stop-demo.sh   → hentikan HANYA server milik project ini
#                     (bootout launchd atau kill manual, sesuai mode aktif)
# 2) start-demo.sh  → jalankan ulang (8090, fallback 8091) + health check
# 3) status-demo.sh → laporan akhir
# =============================================================================
set -u
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"

"$PROJECT_DIR/stop-demo.sh"
echo ""
"$PROJECT_DIR/start-demo.sh"
echo ""
"$PROJECT_DIR/status-demo.sh"