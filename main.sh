#!/bin/bash
# main.sh : মূল ফাইল — মেনু দেখায় আর বাকি ফাইলগুলো লোড করে

trap 'echo ""; echo "Interrupted. Goodbye!"; exit 0' INT

for f in utils.sh process.sh scheduling.sh deadlock.sh disk.sh; do
    if [ ! -f "./$f" ]; then
        echo "Error: Required file '$f' not found!"
        exit 1
    fi
done

source ./utils.sh
source ./process.sh
source ./scheduling.sh
source ./deadlock.sh
source ./disk.sh

while true; do
    echo ""
    echo "=================================="
    echo "  SMART RESOURCE & PROCESS MANAGER"
    echo "=================================="
    echo " [1] Process Management"
    echo " [2] CPU Scheduling"
    echo " [3] Deadlock (Banker's)"
    echo " [4] Disk Scheduling"
    echo " [0] Exit"
    echo ""
    read -p "Enter your choice: " choice || break

    case $choice in
        1) process_menu ;;
        2) scheduling_menu ;;
        3) deadlock_menu ;;
        4) disk_menu ;;
        0) echo "Goodbye!"
           break ;;
        *) echo "Invalid input. Enter a number between 0 and 4." ;;
    esac
done