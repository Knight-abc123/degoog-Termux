#!/data/data/com.termux/files/usr/bin/bash

PORT=$(grep -E '^DEGOOG_PORT=' ~/degoog/.env 2>/dev/null | cut -d'=' -f2)
PORT=${PORT:-4444}

echo "[1/2] Stopping Degoog..."
pkill -9 -f "src/server/index.ts" 2>/dev/null || true
pkill -9 -f "bun run start" 2>/dev/null || true
sleep 1

echo "[2/2] Verifying port ${PORT} is closed..."
if ! curl -fsS "http://127.0.0.1:${PORT}/readyz" >/dev/null 2>&1; then
    echo "[+] Degoog stopped."
else
    echo "[-] Warning: Port ${PORT} is still responding."
fi
