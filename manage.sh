#!/bin/bash

# --- Simplified Menu (No complex nesting) ---
echo "======================================="
echo "      POWER MONITOR MANAGER           "
echo "======================================="
echo " 1) START Monitor (Quickstart)"
echo " 2) STOP EVERYTHING (App, Sound, Toast)"
echo " 3) Check Status"
echo " 4) Mute Music Volume"
echo " 5) Restore Music Volume"
echo " 6) Clear Screen"
echo " 7) Update README"
echo " 8) Sync to Git"
echo " 0) Exit"
echo "---------------------------------------"

while true; do
    printf "\nSelect option [0-8]: "
    read choice
    case $choice in
        1) 
            echo "Starting monitor..."
            ./start.sh
            sleep 1
            tail -n 2 power_monitor.log
            ;;
        2) 
            echo "Stopping all processes..."
            # Kill by pattern and by name
            pkill -9 -f "monitor.py"
            pkill -9 -f "termux-media-player"
            pkill -9 -f "gtts"
            # Hard kill all python3 instances running monitor
            ps -ef | grep "monitor.py" | grep -v grep | awk '{print $2}' | xargs -r kill -9
            # Release any wakelock
            termux-wake-unlock
            echo "All stopped and wakelocks released."
            ;;
        3) 
            echo "Current Monitor Processes:"
            pgrep -af "monitor.py" || echo "None found."
            ;;
        4) termux-volume music 0 && echo "Muted." ;;
        5) termux-volume music 10 && echo "Restored." ;;
        6) clear ;;
        7) echo "# Power Monitor" > README.md && echo "README updated." ;;
        8) 
            git add .
            printf "Message: "
            read msg
            git commit -m "${msg:-Update}"
            git push
            ;;
        0) exit 0 ;;
        *) echo "Invalid option." ;;
    esac
    # Redraw menu after each action for visibility
    echo "---------------------------------------"
    echo " 1)START 2)STOP 3)Status 4)Mute 5)Vol 0)Exit"
done
