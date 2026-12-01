#!/data/data/com.termux/files/usr/bin/bash
set -e

termux-wake-lock || true

PORT=$(grep -E '^DEGOOG_PORT=' ~/degoog/.env 2>/dev/null | cut -d'=' -f2)
PORT=${PORT:-4444}

WAS_RUNNING=false
if curl -fsS "http://127.0.0.1:${PORT}/readyz" >/dev/null 2>&1; then
    WAS_RUNNING=true
    echo "[*] Stopping running Degoog instance..."
    [ -x ~/stop_degoog.sh ] && ~/stop_degoog.sh || pkill -9 -f "src/server/index.ts" 2>/dev/null || true
fi

echo "[1/4] Updating Bun..."
pkg update -y && pkg install -y bun git curl

echo "[2/4] Pulling latest Degoog source..."
cd ~/degoog
git pull

echo "[3/4] Installing packages & rebuilding..."
bun install
bun run build

echo "[4/4] Finishing up..."
if [ "$WAS_RUNNING" = true ] && [ -x ~/start_degoog.sh ]; then
    ~/start_degoog.sh
fi

echo "============================================="
echo "  Degoog Update Complete!                    "
echo "============================================="
