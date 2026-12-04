#!/bin/bash
# process.sh : Process Management (প্রসেস বানানো ও PCB টেবিল)

P_ID=()      # Process ID
P_AT=()      # Arrival Time
P_BT=()      # Burst Time
P_PRI=()     # Priority (1 = সবচেয়ে বেশি গুরুত্ব)

add_manual() {
    P_ID=(); P_AT=(); P_BT=(); P_PRI=()
    read_int "How many processes (1-10)? " 1 10
    n=$RESULT

    for ((i = 1; i <= n; i++)); do
        echo ""
        echo "-- Process P$i --"
        read_int "  Arrival Time (AT)   : " 0 1000
        at=$RESULT
        read_int "  Burst Time (BT)     : " 1 1000
        bt=$RESULT
        read_int "  Priority (1=highest): " 1 100
        pr=$RESULT

        P_ID+=("$i")
        P_AT+=("$at")
        P_BT+=("$bt")
        P_PRI+=("$pr")
    done
    echo ""
    echo "$n processes created."
}
generate_random() {
    P_ID=(); P_AT=(); P_BT=(); P_PRI=()
    n=${1:-0}                         # সংখ্যা দেওয়া থাকলে সেটা, না থাকলে 0
    if [ $n -eq 0 ]; then
        read_int "How many random processes (1-10)? " 1 10
        n=$RESULT
    fi

    for ((i = 1; i <= n; i++)); do
        if [ $i -eq 1 ]; then
            at=0                          # প্রথম প্রসেস সবসময় 0 সময়ে আসে
        else
            at=$(( RANDOM % 7 ))          # 0 থেকে 6
        fi
        bt=$(( 1 + RANDOM % 8 ))          # 1 থেকে 8
        pr=$(( 1 + RANDOM % 5 ))          # 1 থেকে 5

        P_ID+=("$i")
        P_AT+=("$at")
        P_BT+=("$bt")
        P_PRI+=("$pr")
    done
    echo "$n random processes generated."
}

show_pcb() {
    echo ""
    echo "== Process Control Block (PCB) Table =="
    if [ ${#P_ID[@]} -eq 0 ]; then
        echo "No processes yet."
        return
    fi
    printf "%-6s %-6s %-6s %-8s\n" "PID" "AT" "BT" "Priority"
    for ((i = 0; i < ${#P_ID[@]}; i++)); do
        printf "P%-5s %-6s %-6s %-8s\n" "${P_ID[i]}" "${P_AT[i]}" "${P_BT[i]}" "${P_PRI[i]}"
    done
}

process_menu() {
    while true; do
        echo ""
        echo "---- PROCESS MANAGEMENT ----"
        echo " [1] Create processes manually"
        echo " [2] Generate random processes"
        echo " [3] Show PCB table"
        echo " [0] Back"
        read_int "Choice: " 0 3

        case $RESULT in
            1) add_manual
               show_pcb ;;
            2) generate_random
               show_pcb ;;
            3) show_pcb ;;
            0) return ;;
        esac
        pause
    done
}