#!/bin/bash
# setup-timeshift.sh

# update the system & install required packages
sudo apt update && sudo apt upgrade -y
sudo apt install timeshift jq -y

# Exit on error
set -e

# Optional: first snapshot comment
FIRST_SNAPSHOT_COMMENT="Initial weekly backup"

echo "Setting up Timeshift for weekly snapshots..."

# Ensure Timeshift config directory exists
TIMESHIFT_CONFIG="/etc/timeshift/timeshift.json"
if [ ! -f "$TIMESHIFT_CONFIG" ]; then
    echo "Timeshift config not found, initializing..."
    sudo timeshift --create --comments "$FIRST_SNAPSHOT_COMMENT" --tags W
fi

# Configure weekly snapshots in timeshift.json
sudo jq '. + {
    "schedule_hourly": false,
    "schedule_daily": false,
    "schedule_weekly": true,
    "schedule_monthly": false,
    "schedule_boot": false,
    "count_weekly": 3
}' "$TIMESHIFT_CONFIG" | sudo tee "$TIMESHIFT_CONFIG" > /dev/null

echo "Timeshift configured for weekly snapshots."

# Optional: create first snapshot
echo "Creating initial Timeshift snapshot..."
sudo timeshift --create --comments "$FIRST_SNAPSHOT_COMMENT" --tags W

# Ensure cron or systemd timer is enabled
echo "Enabling Timeshift automatic snapshots..."
if systemctl list-timers | grep -q timeshift; then
    echo "Systemd timer already active."
else
    sudo systemctl enable --now timeshift.timer || echo "Timeshift timer may not exist; rely on built-in scheduler."
fi

echo "Setup complete! Timeshift will now create weekly snapshots automatically."
