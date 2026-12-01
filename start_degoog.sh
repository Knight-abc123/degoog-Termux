#!/data/data/com.termux/files/usr/bin/bash
set -e

termux-wake-lock || true

PORT=$(grep -E '^DEGOOG_PORT=' ~/degoog/.env 2>/dev/null | cut -d'=' -f2)
PORT=${PORT:-4444}

if curl -fsS "http://127.0.0.1:${PORT}/readyz" >/dev/null 2>&1; then
    echo "[*] Degoog is already running on port ${PORT}."
    exit 0
fi

echo "[+] Starting Degoog on port ${PORT}..."
cd ~/degoog
nohup bun run start > ~/degoog.log 2>&1 &

for i in $(seq 1 10); do
    if curl -fsS "http://127.0.0.1:${PORT}/readyz" >/dev/null 2>&1; then
        echo ""
        echo "============================================="
        echo "  Degoog is Online!                          "
        echo "  Local URL: http://127.0.0.1:${PORT}        "
        echo "============================================="
        exit 0
    fi
    sleep 1
done

echo "[-] Degoog did not respond in time. Check: tail -n 20 ~/degoog.log"
