#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "[1/2] Updating Termux packages..."
pkg update -y && pkg upgrade -y

echo "[2/2] Installing Bun, Git, Curl, and certificates..."
pkg install -y bun git curl ca-certificates procps

echo "[+] Degoog dependencies installed! Bun version: $(bun --version)"
