#!/bin/bash
# Mechrevo Xingyao 14 - Performance Mode OSD Uninstall Script

echo "=== Mechrevo Xingyao 14 Performance Mode OSD Uninstaller ==="
echo ""

# Stop and disable service
echo "[1/3] Stopping and disabling service..."
systemctl --user stop mechrevo-hotkey-osd.service 2>/dev/null || true
systemctl --user disable mechrevo-hotkey-osd.service 2>/dev/null || true

# Remove files
echo "[2/3] Removing files..."
rm -f ~/.local/bin/mechrevo-hotkey-monitor.sh
rm -f ~/.config/systemd/user/mechrevo-hotkey-osd.service

# Reload systemd
echo "[3/3] Reloading systemd..."
systemctl --user daemon-reload

# Clean up runtime file
rm -f /tmp/mechrevo-osd-notify-id

echo ""
echo "=== Uninstallation Complete ==="
echo ""
