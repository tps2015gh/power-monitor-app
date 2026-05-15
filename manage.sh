#!/bin/bash

# --- Simple Colors ---
G='\033[0;32m'
R='\033[0;31m'
B='\033[0;34m'
NC='\033[0m'

show_menu() {
    echo -e "${B}=======================================${NC}"
    echo -e "${G}      POWER MONITOR MANAGER           ${NC}"
    echo -e "${B}=======================================${NC}"
    echo -e " 1) ${G}Quickstart${NC} (Start Monitor)"
    echo -e " 2) ${R}STOP ALL${NC} (Kill App & Sound)"
    echo -e " 3) Status (Check Processes)"
    echo -e " 4) List Services (sv status)"
    echo -e " 5) Stop All Services (sv stop)"
    echo -e " 6) Mute Volume"
    echo -e " 7) Restore Volume"
    echo -e " 8) Clear Screen"
    echo -e " 9) Update README"
    echo -e "10) Git Sync (Add, Commit, Push)"
    echo -e " 0) Exit"
    echo -e "${B}---------------------------------------${NC}"
}

quickstart() {
    echo -e "${G}Starting Monitor...${NC}"
    ./start.sh
    sleep 1
    echo -e "${B}Recent Logs:${NC}"
    tail -n 3 power_monitor.log
}

stop_all() {
    echo -e "${R}Aggressively stopping all processes...${NC}"
    # Kill Python monitor
    pkill -9 -f "monitor.py" && echo "Monitor killed." || echo "Monitor not running."
    # Kill media player
    pkill -9 -f "termux-media-player" && echo "Audio killed." || echo "Audio not playing."
    # Kill any leftover gTTS or similar if any
    pkill -9 -f "gtts"
}

status_check() {
    echo -e "${G}Current Application Processes:${NC}"
    pgrep -af "monitor.py" || echo "No monitor.py found."
    echo -e "${B}Recent Log entries:${NC}"
    tail -n 5 power_monitor.log 2>/dev/null || echo "No log file yet."
}

list_sv() {
    if command -v sv >/dev/null 2>&1; then
        sv status
    else
        echo "termux-services not installed."
    fi
}

stop_sv() {
    if command -v sv >/dev/null 2>&1; then
        services=$(sv status | awk '{print $2}' | sed 's/://')
        for s in $services; do
            echo "Stopping $s..."
            sv stop "$s"
        done
    else
        echo "termux-services not installed."
    fi
}

while true; do
    show_menu
    echo -n "Select option [0-10]: "
    read choice
    case $choice in
        1) quickstart ;;
        2) stop_all ;;
        3) status_check ;;
        4) list_sv ;;
        5) stop_sv ;;
        6) termux-volume music 0 && echo "Muted." ;;
        7) termux-volume music 10 && echo "Volume restored." ;;
        8) clear ;;
        9) echo "# Power Monitor" > README.md && echo "App updated." ;;
        10) 
            git add .
            echo -n "Commit message: "
            read msg
            git commit -m "${msg:-Update}"
            git push
            ;;
        0) exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
    echo ""
done
