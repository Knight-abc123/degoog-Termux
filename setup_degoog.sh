#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "[1/4] Downloading Degoog repository..."
if [ -d ~/degoog/.git ]; then
    cd ~/degoog && git pull
else
    git clone https://github.com/degoog-org/degoog.git ~/degoog
    cd ~/degoog
fi

mkdir -p ~/degoog/data

echo "[2/4] Creating .env configuration..."
if [ ! -f ~/degoog/.env ]; then
    read -sp "Set admin settings password (for Extensions/Settings): " DG_PASS
    echo ""
    DG_PASS=${DG_PASS:-changeme}
    printf 'DEGOOG_PORT=4444\nDEGOOG_SETTINGS_PASSWORDS=%s\nLOG_LEVEL=info\n# Uncomment if behind Cloudflare Tunnel / reverse proxy:\n# DEGOOG_BASE_URL=https://search.yourdomain.com\n# DEGOOG_DISTRUST_PROXY=0\n' "$DG_PASS" > ~/degoog/.env
    chmod 600 ~/degoog/.env
    echo "[+] Saved config to ~/degoog/.env"
else
    echo "[*] Existing ~/degoog/.env kept untouched."
fi

echo "[3/4] Installing Node/Bun packages..."
bun install

echo "[4/4] Building Degoog..."
bun run build

echo ""
echo "============================================="
echo "  Degoog Setup Complete!                     "
echo "  Run ./start_degoog.sh to start it.         "
echo "============================================="
