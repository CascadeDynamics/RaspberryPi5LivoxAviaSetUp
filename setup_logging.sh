#!/usr/bin/env bash

set -euo pipefail

# Prompt user for broadcast code
echo "Enter the Livox LiDAR broadcast code:"
read -r BROADCAST_CODE
# Update the broadcast code in logging.sh
sed -i "s/BROADCAST_CODE=\"\"/BROADCAST_CODE=\"$BROADCAST_CODE\"/" logging.sh
echo "Broadcast code updated in logging.sh: $BROADCAST_CODE"

echo "Enter scanning time in seconds:"
read -r SCAN_TIME

sed -i "s/SCAN_TIME=/SCAN_TIME=$SCAN_TIME/" logging.sh
echo "Scanning time updated in logging.sh: $SCAN_TIME"
