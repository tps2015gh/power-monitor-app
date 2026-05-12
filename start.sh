#!/bin/bash

# Get the directory of this script
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

# Kill any existing monitor
pkill -f "python3 monitor.py"

# Start the monitor in background with unbuffered output
echo "Starting Power Monitor in background..."
nohup python3 -u monitor.py >> power_monitor.log 2>&1 &

echo "Monitor started. PID: $!"
echo "You can check logs with: tail -f power_monitor.log"
