#!/bin/bash
# deadlock.sh : Deadlock Avoidance (Banker's Algorithm)

DL_N=0
DL_M=0
DL_ALLOC=()
DL_MAX=()
DL_NEED=()
DL_AVAIL=()

calc_need() {
    DL_NEED=()
    local i j idx
    for ((i = 0; i < DL_N; i++)); do
        for ((j = 0; j < DL_M; j++)); do
            idx=$(( i * DL_M + j ))
            DL_NEED[idx]=$(( DL_MAX[idx] - DL_ALLOC[idx] ))
        done
    done
}

dl_sample() {
    DL_N=5; DL_M=3
    DL_ALLOC=(
        0 1 0
        2 0 0
        3 0 2
        2 1 1
        0 0 2
    )
    DL_MAX=(
        7 5 3
        3 2 2
        9 0 2
        2 2 2
        4 3 3
    )
    DL_AVAIL=(3 3 2)
    calc_need
    echo "Loaded textbook sample (5 processes P0-P4, 3 resources R0-R2)."
}

dl_manual() {
    read_int "Number of processes (1-8): " 1 8
    DL_N=$RESULT
    read_int "Number of resource types (1-5): " 1 5
    DL_M=$RESULT
    DL_ALLOC=(); DL_MAX=(); DL_AVAIL=()

    local i j idx
    echo "-- Allocation Matrix --"
    for ((i = 0; i < DL_N; i++)); do
        for ((j = 0; j < DL_M; j++)); do
            read_int "  P$i Resource R$j Allocation: " 0 100
            DL_ALLOC+=("$RESULT")
        done
    done

    echo "-- Max Matrix --"
    for ((i = 0; i < DL_N; i++)); do
        for ((j = 0; j < DL_M; j++)); do
            idx=$(( i * DL_M + j ))
            read_int "  P$i Resource R$j Max (>=${DL_ALLOC[idx]}): " ${DL_ALLOC[idx]} 100
            DL_MAX+=("$RESULT")
        done
    done

    echo "-- Available Resources --"
    for ((j = 0; j < DL_M; j++)); do
        read_int "  Available R$j: " 0 100
        DL_AVAIL+=("$RESULT")
    done
    calc_need
    echo "Custom data saved."
}

ensure_dl_data() {
    if [ $DL_N -eq 0 ]; then
        echo "No deadlock data set - loading sample data."
        dl_sample
    fi
}

dl_show() {
    ensure_dl_data
    local i j idx
    echo ""
    echo "== Banker's State Table =="
    printf "%-5s %-15s %-15s %-15s\n" "Proc" "Allocation" "Max" "Need"
    for ((i = 0; i < DL_N; i++)); do
        local a="" m="" n=""
        for ((j = 0; j < DL_M; j++)); do
            idx=$(( i * DL_M + j ))
            a+="${DL_ALLOC[idx]} "
            m+="${DL_MAX[idx]} "
            n+="${DL_NEED[idx]} "
        done
        printf "P%-4s %-15s %-15s %-15s\n" "$i" "$a" "$m" "$n"
    done
    echo "Available: ${DL_AVAIL[*]}"
}

# Return 0 = SAFE, 1 = UNSAFE
dl_safety() {
    ensure_dl_data
    local work=("${DL_AVAIL[@]}") finish=() seq=()
    local i j idx count=0 found
    for ((i = 0; i < DL_N; i++)); do finish[i]=0; done

    while [ $count -lt $DL_N ]; do
        found=0
        for ((i = 0; i < DL_N; i++)); do
            if [ ${finish[i]} -eq 0 ]; then
                local ok=1
                for ((j = 0; j < DL_M; j++)); do
                    idx=$(( i * DL_M + j ))
                    if [ ${DL_NEED[idx]} -gt ${work[j]} ]; then
                        ok=0; break
                    fi
                done
                if [ $ok -eq 1 ]; then
                    for ((j = 0; j < DL_M; j++)); do
                        idx=$(( i * DL_M + j ))
                        work[j]=$(( work[j] + DL_ALLOC[idx] ))
                    done
                    finish[i]=1
                    seq+=("P$i")
                    count=$(( count + 1 ))
                    found=1
                fi
            fi
        done
        if [ $found -eq 0 ]; then break; fi
    done

    echo ""
    if [ $count -eq $DL_N ]; then
        echo "Result: SAFE STATE (No Deadlock)"
        echo -n "Safe Sequence: ${seq[0]}"
        for ((i = 1; i < ${#seq[@]}; i++)); do echo -n " -> ${seq[i]}"; done
        echo ""
        return 0
    else
        echo "Result: UNSAFE STATE (Possible Deadlock!)"
        return 1
    fi
}

dl_request() {
    ensure_dl_data
    local max_p=$(( DL_N - 1 ))
    read_int "Requesting process number (0-$max_p for P0-P$max_p): " 0 $max_p
    local p=$RESULT req=() j idx

    for ((j = 0; j < DL_M; j++)); do
        read_int "  Request R$j: " 0 100
        req+=("$RESULT")
    done

    for ((j = 0; j < DL_M; j++)); do
        idx=$(( p * DL_M + j ))
        if [ ${req[j]} -gt ${DL_NEED[idx]} ]; then
            echo "Error: Request exceeds P$p's Need (${DL_NEED[idx]} for R$j)."
            return
        fi
        if [ ${req[j]} -gt ${DL_AVAIL[j]} ]; then
            echo "P$p must WAIT: Requested R$j (${req[j]}) > Available (${DL_AVAIL[j]})."
            return
        fi
    done

    local old_avail=("${DL_AVAIL[@]}")
    local old_alloc=("${DL_ALLOC[@]}")
    local old_need=("${DL_NEED[@]}")

    for ((j = 0; j < DL_M; j++)); do
        idx=$(( p * DL_M + j ))
        DL_AVAIL[j]=$(( DL_AVAIL[j] - req[j] ))
        DL_ALLOC[idx]=$(( DL_ALLOC[idx] + req[j] ))
        DL_NEED[idx]=$(( DL_NEED[idx] - req[j] ))
    done

    if dl_safety; then
        echo "Request GRANTED for P$p! New state saved."
    else
        DL_AVAIL=("${old_avail[@]}")
        DL_ALLOC=("${old_alloc[@]}")
        DL_NEED=("${old_need[@]}")
        echo "Request DENIED for P$p! State rolled back."
    fi
}

dl_theory() {
    echo ""
    echo "== Banker's Algorithm Theory =="
    echo "1. Need[i] = Max[i] - Allocation[i]"
    echo "2. Safety Check: Find an unfinished process with Need <= Work,"
    echo "   simulate finishing it (Work += Allocation). All finish => SAFE."
    echo "3. Resource Request: If Req <= Need and Req <= Available,"
    echo "   test temporarily; grant only if the resulting state is SAFE."
}

deadlock_menu() {
    while true; do
        echo ""
        echo "---- DEADLOCK (BANKER'S ALGORITHM) ----"
        echo " [1] Load sample data (textbook)"
        echo " [2] Enter data manually"
        echo " [3] Show Allocation / Max / Need / Available"
        echo " [4] Run Safety Algorithm"
        echo " [5] Request Resources (Check & Grant)"
        echo " [6] Banker's Theory (Short)"
        echo " [0] Back"
        read_int "Choice: " 0 6

        if [ $RESULT -eq 0 ]; then return; fi

        case $RESULT in
            1) dl_sample ;;
            2) dl_manual ;;
            3) dl_show ;;
            4) dl_safety ;;
            5) dl_request ;;
            6) dl_theory ;;
        esac
        pause
    done
}