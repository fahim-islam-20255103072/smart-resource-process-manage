#!/bin/bash
# disk.sh : Disk Scheduling (FCFS, SSTF, SCAN, C-SCAN, Compare ALL)

D_MAX=199
D_HEAD=53
D_REQ=()
D_PATH=()
D_TOTAL=0

disk_sample() {
    D_MAX=199
    D_HEAD=53
    D_REQ=(98 183 37 122 14 124 65 67)
    echo "Loaded sample: Max=$D_MAX, Head=$D_HEAD, Queue=(${D_REQ[*]})"
}

disk_manual() {
    read_int "Max cylinder (e.g. 199): " 10 10000
    D_MAX=$RESULT
    read_int "Initial head position (0-$D_MAX): " 0 $D_MAX
    D_HEAD=$RESULT
    read_int "Number of requests (1-20): " 1 20
    local n=$RESULT
    D_REQ=()
    for ((i = 1; i <= n; i++)); do
        read_int "  Request $i (0-$D_MAX): " 0 $D_MAX
        D_REQ+=("$RESULT")
    done
}

disk_random() {
    D_MAX=199
    D_HEAD=$(( RANDOM % 200 ))
    read_int "How many random requests (1-15)? " 1 15
    local n=$RESULT
    D_REQ=()
    for ((i = 0; i < n; i++)); do
        D_REQ+=("$(( RANDOM % 200 ))")
    done
    echo "Generated: Max=$D_MAX, Head=$D_HEAD, Queue=(${D_REQ[*]})"
}

ensure_disk_data() {
    if [ ${#D_REQ[@]} -eq 0 ]; then
        echo "No disk queue set - loading sample data."
        disk_sample
    fi
}

show_disk_input() {
    ensure_disk_data
    echo ""
    echo "Max Cylinder : $D_MAX (0..$D_MAX)"
    echo "Head Position: $D_HEAD"
    echo "Request Queue: ${D_REQ[*]}"
}

# D_PATH থেকে মোট head movement হিসাব করে
calc_disk_total() {
    D_TOTAL=0
    for ((i = 1; i < ${#D_PATH[@]}; i++)); do
        local d=$(( D_PATH[i] - D_PATH[i-1] ))
        if [ $d -lt 0 ]; then d=$(( -d )); fi
        D_TOTAL=$(( D_TOTAL + d ))
    done
}

disk_fcfs() {
    D_PATH=("$D_HEAD" "${D_REQ[@]}")
    calc_disk_total
}

disk_sstf() {
    local n=${#D_REQ[@]} used=() i step
    for ((i = 0; i < n; i++)); do used[i]=0; done
    D_PATH=("$D_HEAD")
    local cur=$D_HEAD

    for ((step = 0; step < n; step++)); do
        local best=-1 best_d=1000000
        for ((i = 0; i < n; i++)); do
            if [ ${used[i]} -eq 1 ]; then continue; fi
            local d=$(( D_REQ[i] - cur ))
            if [ $d -lt 0 ]; then d=$(( -d )); fi
            if [ $d -lt $best_d ]; then best_d=$d; best=$i; fi
        done
        used[$best]=1
        cur=${D_REQ[$best]}
        D_PATH+=("$cur")
    done
    calc_disk_total
}

# dir: 1 = Right (up to D_MAX), 0 = Left (down to 0)
disk_scan() {
    local dir=$1 left=() right=() 
    for r in "${D_REQ[@]}"; do
        if [ $dir -eq 1 ]; then
            if [ $r -ge $D_HEAD ]; then right+=("$r"); else left+=("$r"); fi
        else
            if [ $r -le $D_HEAD ]; then left+=("$r"); else right+=("$r"); fi
        fi
    done

    if [ ${#left[@]}  -gt 0 ]; then left=($(printf "%s\n" "${left[@]}" | sort -n)); fi
    if [ ${#right[@]} -gt 0 ]; then right=($(printf "%s\n" "${right[@]}" | sort -n)); fi

    D_PATH=("$D_HEAD")
    if [ $dir -eq 1 ]; then
        for r in "${right[@]}"; do D_PATH+=("$r"); done
        if [ ${#left[@]} -gt 0 ]; then
            if [ ${D_PATH[-1]} -lt $D_MAX ]; then D_PATH+=("$D_MAX"); fi
            for ((i = ${#left[@]} - 1; i >= 0; i--)); do D_PATH+=("${left[i]}"); done
        fi
    else
        for ((i = ${#left[@]} - 1; i >= 0; i--)); do D_PATH+=("${left[i]}"); done
        if [ ${#right[@]} -gt 0 ]; then
            if [ ${D_PATH[-1]} -gt 0 ]; then D_PATH+=("0"); fi
            for r in "${right[@]}"; do D_PATH+=("$r"); done
        fi
    fi
    calc_disk_total
}

# dir: 1 = Right (up to D_MAX -> 0), 0 = Left (down to 0 -> D_MAX)
disk_cscan() {
    local dir=$1 left=() right=() 
    for r in "${D_REQ[@]}"; do
        if [ $dir -eq 1 ]; then
            if [ $r -ge $D_HEAD ]; then right+=("$r"); else left+=("$r"); fi
        else
            if [ $r -le $D_HEAD ]; then left+=("$r"); else right+=("$r"); fi
        fi
    done

    if [ ${#left[@]}  -gt 0 ]; then left=($(printf "%s\n" "${left[@]}" | sort -n)); fi
    if [ ${#right[@]} -gt 0 ]; then right=($(printf "%s\n" "${right[@]}" | sort -n)); fi

    D_PATH=("$D_HEAD")
    if [ $dir -eq 1 ]; then
        for r in "${right[@]}"; do D_PATH+=("$r"); done
        if [ ${#left[@]} -gt 0 ]; then
            if [ ${D_PATH[-1]} -lt $D_MAX ]; then D_PATH+=("$D_MAX"); fi
            D_PATH+=("0")
            for r in "${left[@]}"; do D_PATH+=("$r"); done
        fi
    else
        for ((i = ${#left[@]} - 1; i >= 0; i--)); do D_PATH+=("${left[i]}"); done
        if [ ${#right[@]} -gt 0 ]; then
            if [ ${D_PATH[-1]} -gt 0 ]; then D_PATH+=("0"); fi
            D_PATH+=("$D_MAX")
            for ((i = ${#right[@]} - 1; i >= 0; i--)); do D_PATH+=("${right[i]}"); done
        fi
    fi
    calc_disk_total
}

print_disk_result() {
    echo ""
    echo "== $1 =="
    echo -n "Head Path: ${D_PATH[0]}"
    for ((i = 1; i < ${#D_PATH[@]}; i++)); do
        echo -n " -> ${D_PATH[i]}"
    done
    echo ""
    echo "Total Head Movement: $D_TOTAL cylinders"
    awk -v t=$D_TOTAL -v n=${#D_REQ[@]} 'BEGIN { printf "Average Seek Length: %.2f\n", t / n }'

    # ASCII Track Visualization (width = 40)
    local w=40
    echo ""
    printf "Track: %-40s %s\n" "0" "$D_MAX"
    echo "       |----------------------------------------|"
    for ((i = 0; i < ${#D_PATH[@]}; i++)); do
        local pos=$(( D_PATH[i] * w / D_MAX ))
        printf "  %2d   |%*s* (%s)\n" "$i" "$pos" "" "${D_PATH[i]}"
    done
}

disk_compare() {
    local dir=$1
    local names=("FCFS" "SSTF" "SCAN" "C-SCAN")
    local totals=()

    disk_fcfs;        totals+=("$D_TOTAL")
    disk_sstf;        totals+=("$D_TOTAL")
    disk_scan $dir;   totals+=("$D_TOTAL")
    disk_cscan $dir;  totals+=("$D_TOTAL")

    local n=${#D_REQ[@]} best=${totals[0]} i
    echo ""
    echo "== Disk Algorithm Comparison =="
    printf "%-10s %-16s %-12s\n" "Algorithm" "Total Movement" "Avg Seek"
    for ((i = 0; i < 4; i++)); do
        local avg=$(awk -v t=${totals[i]} -v n=$n 'BEGIN { printf "%.2f", t / n }')
        printf "%-10s %-16s %-12s\n" "${names[i]}" "${totals[i]}" "$avg"
        if [ ${totals[i]} -lt $best ]; then best=${totals[i]}; fi
    done

    local winners=""
    for ((i = 0; i < 4; i++)); do
        if [ ${totals[i]} -eq $best ]; then
            if [ -n "$winners" ]; then winners+=", "; fi
            winners+="${names[i]}"
        fi
    done
    echo ""
    echo "Lowest Head Movement: $winners ($best cylinders)"
}

disk_menu() {
    while true; do
        echo ""
        echo "---- DISK SCHEDULING ----"
        echo " [1] Enter queue manually"
        echo " [2] Generate random queue"
        echo " [3] Load sample data (textbook)"
        echo " [4] Show current input"
        echo " [5] FCFS"
        echo " [6] SSTF"
        echo " [7] SCAN (Elevator)"
        echo " [8] C-SCAN (Circular)"
        echo " [9] Compare ALL"
        echo " [0] Back"
        read_int "Choice: " 0 9

        if [ $RESULT -eq 0 ]; then return; fi

        case $RESULT in
            1) disk_manual ;;
            2) disk_random ;;
            3) disk_sample ;;
            4) show_disk_input ;;
            5) ensure_disk_data; disk_fcfs; print_disk_result "Disk FCFS" ;;
            6) ensure_disk_data; disk_sstf; print_disk_result "Disk SSTF" ;;
            7) ensure_disk_data
               read_int "Direction (1=Right/Up, 0=Left/Down): " 0 1
               disk_scan $RESULT
               print_disk_result "Disk SCAN" ;;
            8) ensure_disk_data
               read_int "Direction (1=Right/Up, 0=Left/Down): " 0 1
               disk_cscan $RESULT
               print_disk_result "Disk C-SCAN" ;;
            9) ensure_disk_data
               read_int "Direction for SCAN/C-SCAN (1=Right/Up, 0=Left/Down): " 0 1
               disk_compare $RESULT ;;
        esac
        pause
    done
}