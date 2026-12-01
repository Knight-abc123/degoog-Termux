#!/data/data/com.termux/files/usr/bin/bash

read -p "WARNING: This will DELETE ~/degoog and all saved plugins/settings. Continue? [y/N]: " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo "[1/3] Stopping Degoog..."
pkill -9 -f "src/server/index.ts" 2>/dev/null || true
pkill -9 -f "bun run start" 2>/dev/null || true

echo "[2/3] Removing Degoog directory and logs..."
rm -rf ~/degoog ~/degoog.log

read -p "[3/3] Also uninstall Bun runtime? [y/N]: " DEL_BUN
if [[ "$DEL_BUN" =~ ^[Yy]$ ]]; then
    pkg uninstall -y bun
    echo "[+] Bun removed."
fi

read -p "Also delete all Degoog .sh scripts (including this one)? [y/N]: " DEL_SCRIPTS
if [[ "$DEL_SCRIPTS" =~ ^[Yy]$ ]]; then
    rm -f ~/install_dependencies_degoog.sh ~/setup_degoog.sh ~/start_degoog.sh ~/stop_degoog.sh ~/update_degoog.sh ~/uninstall_degoog.sh
    echo "[+] All Degoog scripts deleted."
fi

echo ""
echo "============================================="
echo "  Degoog Uninstalled!                        "
echo "============================================="
