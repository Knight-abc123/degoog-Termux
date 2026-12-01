# Host Degoog on your Android device without root or Shizuku.

## Install Termux: https://f-droid.org/packages/com.termux/

Download the scripts `install_dependencies_degoog.sh`, `setup_degoog.sh`, `update_degoog.sh`, `start_degoog.sh`, `stop_degoog.sh` and `uninstall_degoog.sh`.

Open Termux and run `termux-setup-storage` then open your file manager and add all of the scripts into the Termux directory.

Run the following in this specific order:

### Update Termux packages
```bash
pkg update && pkg upgrade -y
```

### Allow executing the scripts
```bash
chmod +x install_dependencies_degoog.sh
chmod +x setup_degoog.sh
chmod +x update_degoog.sh
chmod +x start_degoog.sh
chmod +x stop_degoog.sh
chmod +x uninstall_degoog.sh
```

### Now run the scripts in the following order:
```bash
./install_dependencies_degoog.sh
./setup_degoog.sh
./start_degoog.sh
```
*(During `./setup_degoog.sh`, make sure to set a settings password so strangers cannot install extensions if you expose your instance online).*

### To stop the instance, run this command:
```bash
./stop_degoog.sh
```

### To update the instance, run this command:
```bash
./update_degoog.sh
```

Once you're done, head to `http://127.0.0.1:4444`
To set it as your default search engine, copy this:
```text
http://127.0.0.1:4444/search?q=%s
```

### To uninstall the instance, run this command:
```bash
chmod +x uninstall_degoog.sh
./uninstall_degoog.sh
```

You can also access it privately across your devices through Tailscale: https://f-droid.org/packages/com.tailscale.ipn/

---

## Link it to a Domain via `cloudflared` (Cloudflare Tunnel)

If you own a domain managed on **Cloudflare**, you can expose your Degoog instance over HTTPS (e.g., `https://search.yourdomain.com`) with no port forwarding required.

### 1. Install `cloudflared`
```bash
pkg install -y cloudflared
```

### 2. Log in to your Cloudflare account
```bash
cloudflared tunnel login
```
Open the link printed in Termux in your browser and authorize your domain.

### 3. Create a Tunnel and DNS Route
Replace `my-tunnel` and `search.yourdomain.com` with your own tunnel name and subdomain:
```bash
cloudflared tunnel create my-tunnel
cloudflared tunnel route dns my-tunnel search.yourdomain.com
```
*(Take note of the **Tunnel ID** printed when creating the tunnel).*

### 4. Configure the Tunnel
Create `~/.cloudflared/config.yml` and replace `<TUNNEL_ID>` and `search.yourdomain.com` with your own values:
```bash
mkdir -p ~/.cloudflared
cat << 'EOF' > ~/.cloudflared/config.yml
tunnel: <TUNNEL_ID>
credentials-file: /data/data/com.termux/files/home/.cloudflared/<TUNNEL_ID>.json

ingress:
  - hostname: search.yourdomain.com
    service: http://127.0.0.1:4444
  - service: http_status:404
EOF
```

### 5. Update `~/degoog/.env` for Reverse Proxy
Open `~/degoog/.env` (`nano ~/degoog/.env`), uncomment these two lines, and update your domain:
```env
DEGOOG_BASE_URL=https://search.yourdomain.com
DEGOOG_DISTRUST_PROXY=0
```
Then restart Degoog:
```bash
./stop_degoog.sh && ./start_degoog.sh
```

### 6. Start the Tunnel
Run this to keep Android awake and launch the tunnel in the background:
```bash
termux-wake-lock
nohup cloudflared tunnel run my-tunnel > ~/.cloudflared/tunnel.log 2>&1 &
```

Once running, open **`https://search.yourdomain.com`** in any browser, or set your browser's default search engine to:
```text
https://search.yourdomain.com/search?q=%s
```

> **Security Note:** Always keep `DEGOOG_SETTINGS_PASSWORDS` set to a strong password inside `~/degoog/.env` before exposing your instance to the internet. An unlocked settings page allows anyone to install extensions on your server.
