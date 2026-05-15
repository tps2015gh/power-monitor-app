#!/bin/bash

# --- Colors ---
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

show_menu() {
    echo -e "${BLUE}=======================================${NC}"
    echo -e "${GREEN}      POWER MONITOR MANAGER           ${NC}"
    echo -e "${BLUE}=======================================${NC}"
    echo "1) Quickstart (Start Monitor)"
    echo "2) List this app process"
    echo "3) Stop this apps all"
    echo "4) List services"
    echo "5) Stop all services"
    echo "6) Mute"
    echo "7) Sound"
    echo "8) Clear all"
    echo "9) Add README"
    echo "10) Git Add, Commit, and Push"
    echo "0) Exit"
    echo -e "${BLUE}---------------------------------------${NC}"
}

quickstart() {
    echo -e "${GREEN}Launching Power Monitor...${NC}"
    if [ -f ./start.sh ]; then
        ./start.sh
        echo -e "${BLUE}Showing last 5 lines of log:${NC}"
        sleep 2
        tail -n 5 power_monitor.log
    else
        echo -e "${RED}Error: start.sh not found.${NC}"
    fi
}

list_app_process() {
    echo -e "${GREEN}Listing app processes...${NC}"
    pgrep -af "python3 monitor.py" || echo "No monitor.py processes running."
}

stop_app_all() {
    echo -e "${RED}Stopping all app processes...${NC}"
    pkill -f "python3 monitor.py" && echo "Processes killed." || echo "No processes found."
}

list_services() {
    echo -e "${GREEN}Listing Termux services...${NC}"
    if command -v sv >/dev/null 2>&1; then
        sv status
    else
        echo "termux-services not installed. Use 'pkg install termux-services' to enable."
    fi
}

stop_all_services() {
    echo -e "${RED}Stopping all Termux services...${NC}"
    if command -v sv >/dev/null 2>&1; then
        # Get list of services from the status output and stop them
        services=$(sv status | awk '{print $2}' | sed 's/://')
        for s in $services; do
            echo "Stopping $s..."
            sv stop "$s"
        done
    else
        echo "termux-services not installed."
    fi
}

mute_sound() {
    echo -e "${BLUE}Muting music volume...${NC}"
    termux-volume music 0
}

restore_sound() {
    echo -e "${GREEN}Restoring music volume to 10...${NC}"
    termux-volume music 10
}

add_readme() {
    if [ ! -f README.md ]; then
        echo "# Power Monitor App" > README.md
        echo "A battery monitoring app for Termux." >> README.md
        echo "README.md created."
    else
        echo "README.md already exists."
    fi
}

git_sync() {
    echo -e "${GREEN}Adding changes...${NC}"
    git add .
    echo -ne "${BLUE}Enter commit message: ${NC}"
    read msg
    if [ -z "$msg" ]; then
        msg="Update from Power Monitor Manager"
    fi
    git commit -m "$msg"
    echo -e "${GREEN}Pushing to remote...${NC}"
    git push
}

while true; do
    show_menu
    echo -ne "${BLUE}Select an option [0-10]: ${NC}"
    read choice
    case $choice in
        1) quickstart ;;
        2) list_app_process ;;
        3) stop_app_all ;;
        4) list_services ;;
        5) stop_all_services ;;
        6) mute_sound ;;
        7) restore_sound ;;
        8) clear ;;
        9) add_readme ;;
        10) git_sync ;;
        0) exit 0 ;;
        *) echo -e "${RED}Invalid option, try again.${NC}" ;;
    esac
    echo ""
done
