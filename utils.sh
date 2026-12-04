#!/bin/bash
# utils.sh : সাধারণ কাজের function (সব ফাইল এটা ব্যবহার করবে)

# ইনপুট নেওয়ার function (ভুল দিলে আবার জিজ্ঞেস করে)
# ব্যবহার: read_int "প্রশ্ন" সর্বনিম্ন সর্বোচ্চ     ফল থাকবে RESULT variable-এ
read_int() {
    while true; do
        read -p "$1" input || exit 0
        if [[ "$input" =~ ^[0-9]+$ ]] && [ "$input" -ge "$2" ] && [ "$input" -le "$3" ]; then
            RESULT=$input
            return
        fi
        echo "  Invalid input. Enter a number between $2 and $3."
    done
}

# লেখা মাঝখানে বসায়: center "লেখা" চওড়া
center() {
    local s="$1" w=$2
    local pad=$(( w - ${#s} ))
    local left=$(( pad / 2 ))
    local right=$(( pad - left ))
    printf "%*s%s%*s" $left "" "$s" $right ""
}
pause() {
    echo ""
    read -p "Press Enter to continue..." _ || exit 0
}