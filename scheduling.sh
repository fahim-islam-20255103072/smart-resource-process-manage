#!/bin/bash
# scheduling.sh : CPU Scheduling
# ধাপ ৭: FCFS + SJF + Priority + Round Robin

P_CT=()      # Completion Time (কখন শেষ হলো)
P_TAT=()     # Turnaround Time = CT - AT
P_WT=()      # Waiting Time    = TAT - BT
P_RT=()      # Response Time   = প্রথমবার CPU পাওয়া - AT

# ---------- Gantt Chart ----------
G_PID=()     # কোন প্রসেস (-1 মানে CPU idle)
G_S=()       # শুরুর সময়
G_E=()       # শেষের সময়

# একটা ঘর যোগ করে। আগের ঘরের প্রসেস একই হলে ঘর জোড়া লাগিয়ে দেয়
add_block() {
    pid=$1; s=$2; e=$3
    last=$(( ${#G_PID[@]} - 1 ))
    if [ $last -ge 0 ] && [ "${G_PID[last]}" -eq $pid ] && [ "${G_E[last]}" -eq $s ]; then
        G_E[last]=$e
    else
        G_PID+=("$pid"); G_S+=("$s"); G_E+=("$e")
    fi
}

print_gantt() {
    echo "Gantt Chart:"
    total=${#G_PID[@]}
    for ((k = 0; k < total; k += 8)); do          # এক লাইনে সর্বোচ্চ ৮টা ঘর
        last=$(( k + 8 ))
        if [ $last -gt $total ]; then last=$total; fi

        printf "|"                                # উপরের লাইন: প্রসেসের নাম
        for ((i = k; i < last; i++)); do
            if [ ${G_PID[i]} -eq -1 ]; then label="idle"; else label="P${G_PID[i]}"; fi
            printf "%s|" "$(center "$label" 6)"
        done
        echo ""

        for ((i = k; i < last; i++)); do          # নিচের লাইন: সময়
            printf "%-7s" "${G_S[i]}"
        done
        echo "${G_E[last-1]}"
    done
}

# প্রসেস না থাকলে নিজে থেকে ৫টা বানিয়ে দেয়
ensure_processes() {
    if [ ${#P_ID[@]} -eq 0 ]; then
        echo "No processes found - generating 5 random processes."
        generate_random 5
        show_pcb
    fi
}

# প্রসেসের index-গুলো আসার সময় (AT), তারপর PID অনুযায়ী সাজিয়ে দেয়
# এখানে Unix-এর sort ও awk command ব্যবহার হয়েছে
sorted_by_arrival() {
    for ((i = 0; i < ${#P_ID[@]}; i++)); do
        echo "${P_AT[i]} ${P_ID[i]} $i"
    done | sort -k1,1n -k2,2n | awk '{print $3}'
}

# ---------- FCFS (First Come First Served) ----------
algo_fcfs() {
    P_CT=(); P_TAT=(); P_WT=(); P_RT=()
    G_PID=(); G_S=(); G_E=()                 # Gantt Chart পরিষ্কার করো

    # ধাপ ১: আসার সময় (AT) অনুযায়ী সাজাও
    order=($(sorted_by_arrival))

    time=0                                   # বর্তমান সময় (ঘড়ি)
    for idx in "${order[@]}"; do
        if [ $time -lt ${P_AT[idx]} ]; then  # কেউ আসেনি -> CPU বসে আছে
            add_block -1 $time ${P_AT[idx]}
            time=${P_AT[idx]}
        fi
        P_RT[idx]=$(( time - P_AT[idx] ))    # প্রথমবার CPU পাওয়ার আগে অপেক্ষা
        add_block ${P_ID[idx]} $time $(( time + P_BT[idx] ))
        time=$(( time + P_BT[idx] ))         # শেষ না হওয়া পর্যন্ত চলে
        P_CT[idx]=$time
        P_TAT[idx]=$(( P_CT[idx] - P_AT[idx] ))
        P_WT[idx]=$(( P_TAT[idx] - P_BT[idx] ))
    done
}

# ---------- SJF ও Priority (Non-preemptive) ----------
# mode = 1 হলে SJF (ছোট Burst Time আগে), mode = 2 হলে Priority (ছোট সংখ্যা আগে)
algo_nonpreemptive() {
    mode=$1
    P_CT=(); P_TAT=(); P_WT=(); P_RT=()
    G_PID=(); G_S=(); G_E=()

    n=${#P_ID[@]}
    done_flag=()                             # কে শেষ করেছে (0 = না, 1 = হ্যাঁ)
    for ((i = 0; i < n; i++)); do done_flag[i]=0; done

    time=0
    finished=0
    while [ $finished -lt $n ]; do
        # Ready Queue থেকে সেরা প্রসেস খোঁজা: যারা এসে গেছে (AT <= time) কিন্তু শেষ হয়নি
        best=-1
        for ((i = 0; i < n; i++)); do
            if [ ${done_flag[i]} -eq 1 ] || [ ${P_AT[i]} -gt $time ]; then
                continue                     # শেষ হয়েছে বা এখনো আসেনি, বাদ
            fi
            if [ $best -eq -1 ]; then
                best=$i                      # প্রথম প্রার্থী
            else
                # তুলনার মাপকাঠি: SJF হলে Burst Time, Priority হলে Priority
                if [ $mode -eq 1 ]; then
                    k1=${P_BT[i]};  k2=${P_BT[best]}
                else
                    k1=${P_PRI[i]}; k2=${P_PRI[best]}
                fi
                # ছোট হলে সেরা, সমান হলে আগে আসা, তাও সমান হলে ছোট PID
                if [ $k1 -lt $k2 ] ||
                   { [ $k1 -eq $k2 ] && [ ${P_AT[i]} -lt ${P_AT[best]} ]; } ||
                   { [ $k1 -eq $k2 ] && [ ${P_AT[i]} -eq ${P_AT[best]} ] && [ ${P_ID[i]} -lt ${P_ID[best]} ]; }; then
                    best=$i
                fi
            fi
        done

        if [ $best -eq -1 ]; then            # কেউ তৈরি নেই -> CPU বসে আছে
            next=1000000
            for ((i = 0; i < n; i++)); do
                if [ ${done_flag[i]} -eq 0 ] && [ ${P_AT[i]} -lt $next ]; then
                    next=${P_AT[i]}
                fi
            done
            add_block -1 $time $next
            time=$next
            continue
        fi

        P_RT[best]=$(( time - P_AT[best] ))
        add_block ${P_ID[best]} $time $(( time + P_BT[best] ))
        time=$(( time + P_BT[best] ))        # শুরু করলে শেষ পর্যন্ত চলে
        P_CT[best]=$time
        P_TAT[best]=$(( P_CT[best] - P_AT[best] ))
        P_WT[best]=$(( P_TAT[best] - P_BT[best] ))
        done_flag[best]=1
        finished=$(( finished + 1 ))
    done
}

# ---------- Round Robin (Preemptive) ----------
# যারা এসে গেছে (AT <= time) তাদের লাইনের (queue) পেছনে দাঁড় করায়
enqueue_arrived() {
    while [ $nxt -lt $n ] && [ ${P_AT[${order[nxt]}]} -le $time ]; do
        queue+=(${order[nxt]})
        nxt=$(( nxt + 1 ))
    done
}

algo_rr() {
    quantum=$1
    P_CT=(); P_TAT=(); P_WT=(); P_RT=()
    G_PID=(); G_S=(); G_E=()

    n=${#P_ID[@]}
    remaining=(); started=()
    for ((i = 0; i < n; i++)); do
        remaining[i]=${P_BT[i]}              # প্রতিটা প্রসেসের বাকি কাজ
        started[i]=0                         # CPU পেয়েছে কি না
    done
    order=($(sorted_by_arrival))             # আসার ক্রমে প্রসেসের নম্বর

    queue=()                                 # Ready Queue (সামনে থেকে বেরোবে, পেছনে ঢুকবে)
    qhead=0                                  # লাইনের সামনে কে
    time=0; nxt=0; finished=0

    while [ $finished -lt $n ]; do
        enqueue_arrived                      # যারা এসে গেছে তারা লাইনে দাঁড়ায়

        if [ $qhead -ge ${#queue[@]} ]; then # লাইন ফাঁকা -> CPU বসে আছে
            t=${P_AT[${order[nxt]}]}
            add_block -1 $time $t
            time=$t
            continue
        fi

        cur=${queue[qhead]}                  # লাইনের সামনের প্রসেস CPU পায়
        qhead=$(( qhead + 1 ))
        if [ ${started[cur]} -eq 0 ]; then
            started[cur]=1
            P_RT[cur]=$(( time - P_AT[cur] ))
        fi

        run=$quantum                         # সর্বোচ্চ এক Time Quantum চলবে
        if [ ${remaining[cur]} -lt $run ]; then
            run=${remaining[cur]}            # বাকি কাজ কম হলে ততটুকুই চলবে
        fi
        add_block ${P_ID[cur]} $time $(( time + run ))
        time=$(( time + run ))
        remaining[cur]=$(( remaining[cur] - run ))

        enqueue_arrived                      # চলার সময় যারা এল তারা আগে দাঁড়ায়

        if [ ${remaining[cur]} -gt 0 ]; then
            queue+=($cur)                    # কাজ বাকি -> লাইনের শেষে ফিরে যায়
        else
            P_CT[cur]=$time
            P_TAT[cur]=$(( P_CT[cur] - P_AT[cur] ))
            P_WT[cur]=$(( P_TAT[cur] - P_BT[cur] ))
            finished=$(( finished + 1 ))
        fi
    done
}
# ---------- SRTF (Shortest Remaining Time First, Preemptive) ----------
algo_srtf() {
    P_CT=(); P_TAT=(); P_WT=(); P_RT=()
    G_PID=(); G_S=(); G_E=()

    n=${#P_ID[@]}
    remaining=(); started=()
    for ((i = 0; i < n; i++)); do
        remaining[i]=${P_BT[i]}              # প্রতিটা প্রসেসের বাকি কাজ
        started[i]=0
    done

    time=0
    finished=0
    while [ $finished -lt $n ]; do
        # প্রতি ১ ইউনিট সময় পরপর নতুন করে বাছাই: যার বাকি সময় সবচেয়ে কম সে চলবে
        best=-1
        for ((i = 0; i < n; i++)); do
            if [ ${remaining[i]} -eq 0 ] || [ ${P_AT[i]} -gt $time ]; then
                continue                     # শেষ হয়েছে বা এখনো আসেনি, বাদ
            fi
            if [ $best -eq -1 ]; then
                best=$i
            elif [ ${remaining[i]} -lt ${remaining[best]} ] ||
                 { [ ${remaining[i]} -eq ${remaining[best]} ] && [ ${P_AT[i]} -lt ${P_AT[best]} ]; } ||
                 { [ ${remaining[i]} -eq ${remaining[best]} ] && [ ${P_AT[i]} -eq ${P_AT[best]} ] && [ ${P_ID[i]} -lt ${P_ID[best]} ]; }; then
                best=$i
            fi
        done

        if [ $best -eq -1 ]; then            # কেউ তৈরি নেই -> CPU বসে আছে
            t=1000000
            for ((i = 0; i < n; i++)); do
                if [ ${remaining[i]} -gt 0 ] && [ ${P_AT[i]} -lt $t ]; then
                    t=${P_AT[i]}
                fi
            done
            add_block -1 $time $t
            time=$t
            continue
        fi

        if [ ${started[best]} -eq 0 ]; then
            started[best]=1
            P_RT[best]=$(( time - P_AT[best] ))
        fi
        add_block ${P_ID[best]} $time $(( time + 1 ))   # মাত্র ১ ইউনিট চলে
        time=$(( time + 1 ))
        remaining[best]=$(( remaining[best] - 1 ))

        if [ ${remaining[best]} -eq 0 ]; then
            P_CT[best]=$time
            P_TAT[best]=$(( P_CT[best] - P_AT[best] ))
            P_WT[best]=$(( P_TAT[best] - P_BT[best] ))
            finished=$(( finished + 1 ))
        fi
    done
}

# ফলাফল টেবিল ও গড়
show_result() {
    echo ""
    echo "== $1 =="
    printf "%-5s %-4s %-4s %-9s %-4s %-5s %-4s %-4s\n" "PID" "AT" "BT" "Priority" "CT" "TAT" "WT" "RT"

    sum_wt=0; sum_tat=0; sum_rt=0
    for ((i = 0; i < ${#P_ID[@]}; i++)); do
        printf "P%-4s %-4s %-4s %-9s %-4s %-5s %-4s %-4s\n" "${P_ID[i]}" "${P_AT[i]}" "${P_BT[i]}" \
               "${P_PRI[i]}" "${P_CT[i]}" "${P_TAT[i]}" "${P_WT[i]}" "${P_RT[i]}"
        sum_wt=$(( sum_wt + P_WT[i] ))
        sum_tat=$(( sum_tat + P_TAT[i] ))
        sum_rt=$(( sum_rt + P_RT[i] ))
    done

    n=${#P_ID[@]}
    echo ""
    print_gantt
    echo ""
    # bash-এ দশমিক হিসাব নেই, তাই awk দিয়ে ভাগ করি
    awk -v a=$sum_wt  -v n=$n 'BEGIN { printf "Average Waiting Time    = %.2f\n", a / n }'
    awk -v a=$sum_tat -v n=$n 'BEGIN { printf "Average Turnaround Time = %.2f\n", a / n }'
    awk -v a=$sum_rt  -v n=$n 'BEGIN { printf "Average Response Time   = %.2f\n", a / n }'
}

# ---------- Compare ALL ----------
count_cs() {
    cs=0
    for ((i = 0; i < ${#G_PID[@]}; i++)); do
        if [ ${G_PID[i]} -ne -1 ]; then
            cs=$(( cs + 1 ))
        fi
    done
    cs=$(( cs - 1 ))
    if [ $cs -lt 0 ]; then cs=0; fi
}

C_NAME=(); C_WT=(); C_TAT=(); C_RT=(); C_CS=()

save_metrics() {
    sw=0; st=0; sr=0
    for ((i = 0; i < ${#P_ID[@]}; i++)); do
        sw=$(( sw + P_WT[i] ))
        st=$(( st + P_TAT[i] ))
        sr=$(( sr + P_RT[i] ))
    done
    count_cs
    C_NAME+=("$1"); C_WT+=("$sw"); C_TAT+=("$st"); C_RT+=("$sr"); C_CS+=("$cs")
}

best_of() {
    vals=("$@")
    best=${vals[0]}
    for v in "${vals[@]}"; do
        if [ $v -lt $best ]; then best=$v; fi
    done
    names=""
    for ((i = 0; i < ${#vals[@]}; i++)); do
        if [ ${vals[i]} -eq $best ]; then
            if [ -n "$names" ]; then names+=", "; fi
            names+="${C_NAME[i]}"
        fi
    done
    echo "$names"
}

compare_all() {
    q=$1
    C_NAME=(); C_WT=(); C_TAT=(); C_RT=(); C_CS=()
    algo_fcfs;             save_metrics "FCFS"
    algo_nonpreemptive 1;  save_metrics "SJF"
    algo_nonpreemptive 2;  save_metrics "Priority"
    algo_rr $q;            save_metrics "Round Robin (q=$q)"
    algo_srtf;             save_metrics "SRTF"

    n=${#P_ID[@]}
    echo ""
    echo "== Algorithm Comparison =="
    printf "%-20s %-8s %-8s %-8s %-8s\n" "Algorithm" "Avg WT" "Avg TAT" "Avg RT" "Ctx Switch"
    for ((i = 0; i < ${#C_NAME[@]}; i++)); do
        w=$(awk -v a=${C_WT[i]}  -v n=$n 'BEGIN { printf "%.2f", a / n }')
        t=$(awk -v a=${C_TAT[i]} -v n=$n 'BEGIN { printf "%.2f", a / n }')
        r=$(awk -v a=${C_RT[i]}  -v n=$n 'BEGIN { printf "%.2f", a / n }')
        printf "%-20s %-8s %-8s %-8s %-8s\n" "${C_NAME[i]}" "$w" "$t" "$r" "${C_CS[i]}"
    done

    echo ""
    echo "Lowest Avg Waiting Time : $(best_of "${C_WT[@]}")"
    echo "Lowest Avg Response Time: $(best_of "${C_RT[@]}")"
    echo "Fewest Context Switches : $(best_of "${C_CS[@]}")"
}

scheduling_menu() {
    while true; do
        echo ""
        echo "---- CPU SCHEDULING ----"
        echo " [1] FCFS"
        echo " [2] SJF (Non-preemptive)"
        echo " [3] Priority (Non-preemptive)"
        echo " [4] Round Robin (Preemptive)"
        echo " [5] SRTF (Preemptive SJF)"
        echo " [6] Compare ALL algorithms"
        echo " [0] Back"
        read_int "Choice: " 0 6

        if [ $RESULT -eq 0 ]; then
            return
        fi
        ensure_processes

        case $RESULT in
            1) algo_fcfs
               show_result "FCFS" ;;
            2) algo_nonpreemptive 1
               show_result "SJF (Non-preemptive)" ;;
            3) algo_nonpreemptive 2
               show_result "Priority (Non-preemptive, 1 = highest)" ;;
            4) read_int "Time Quantum (1-20): " 1 20
               quantum=$RESULT
               algo_rr $quantum
               show_result "Round Robin (quantum = $quantum)" ;;
            5) algo_srtf
               show_result "SRTF (Preemptive)" ;;
            6) read_int "Time Quantum for Round Robin (1-20): " 1 20
               compare_all $RESULT ;;
               esac
        pause
    done
}