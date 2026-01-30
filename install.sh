#!/bin/bash
# Mechrevo Xingyao 14 - Performance Mode OSD Install Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Mechrevo Xingyao 14 Performance Mode OSD Installer ==="
echo ""

# Check if huawei-wmi is loaded
if ! lsmod | grep -q huawei_wmi; then
    echo "[Warning] huawei-wmi module not loaded."
    echo "This tool requires huawei-wmi driver to work."
    echo "Your device may not be compatible."
    read -p "Continue anyway? [y/N] " -n 1 -r
    echo
    [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
fi

# Check for notify-send
if ! command -v notify-send &> /dev/null; then
    echo "[Error] notify-send not found. Please install libnotify."
    echo "  Fedora: sudo dnf install libnotify"
    echo "  Ubuntu: sudo apt install libnotify-bin"
    exit 1
fi

# Create directories
echo "[1/4] Creating directories..."
mkdir -p ~/.local/bin
mkdir -p ~/.config/systemd/user

# Install script
echo "[2/4] Installing script..."
cp "$SCRIPT_DIR/scripts/mechrevo-hotkey-monitor.sh" ~/.local/bin/
chmod +x ~/.local/bin/mechrevo-hotkey-monitor.sh

# Install service
echo "[3/4] Installing systemd service..."
cp "$SCRIPT_DIR/systemd/mechrevo-hotkey-osd.service" ~/.config/systemd/user/

# Enable and start service
echo "[4/4] Enabling and starting service..."
systemctl --user daemon-reload
systemctl --user enable --now mechrevo-hotkey-osd.service

echo ""
echo "=== Installation Complete ==="
echo ""
echo "The OSD will now show when you press Fn+X to switch performance modes."
echo ""
echo "Useful commands:"
echo "  Status:  systemctl --user status mechrevo-hotkey-osd.service"
echo "  Stop:    systemctl --user stop mechrevo-hotkey-osd.service"
echo "  Restart: systemctl --user restart mechrevo-hotkey-osd.service"
echo ""
