#!/usr/bin/env bash

set -euo pipefail

# Get the current directory where the scripts are located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGGING_SCRIPT="$SCRIPT_DIR/logging.sh"

# Create systemd service file
sudo tee /etc/systemd/system/livox-logging.service > /dev/null <<EOF
[Unit]
Description=Livox LiDAR Data Logging Service
After=network.target
Wants=network.target

[Service]
Type=simple
User=pi
Group=pi
WorkingDirectory=$SCRIPT_DIR
ExecStart=$LOGGING_SCRIPT
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

# Environment variables
Environment=HOME=/home/pi
Environment=USER=pi

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd to recognize the new service
sudo systemctl daemon-reload

# Enable the service to start on boot
sudo systemctl enable livox-logging.service

echo "Livox logging service created and enabled!"
echo ""
echo "Service management commands:"
echo "  Start service:    sudo systemctl start livox-logging"
echo "  Stop service:     sudo systemctl stop livox-logging"
echo "  Restart service:  sudo systemctl restart livox-logging"
echo "  Check status:     sudo systemctl status livox-logging"
echo "  View logs:        sudo journalctl -u livox-logging -f"
echo "  Disable service:  sudo systemctl disable livox-logging"
echo ""
echo "The service will automatically start on boot and restart if it crashes."
