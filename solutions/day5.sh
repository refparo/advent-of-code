#!/usr/bin/env bash
set -euo pipefail

read -a input

reachable_sequences=([0]="")
reachable_at_current_length=(0)
total_within_length=(0)

while [[ -v reachable_at_current_length[0] ]]; do
  reachable_at_prev_length=("${reachable_at_current_length[@]}")
  reachable_at_current_length=()
  total_within_length+=(${total_within_length[-1]})

  for prev_num in "${reachable_at_prev_length[@]}"; do
    sequence="${reachable_sequences[$prev_num]}"

    for btn in "${input[@]}"; do
      num=$prev_num

      case "$btn" in
      "[*"*"]")
        a=${btn:2:-1}
        (( num *= a )) || true
        ;;
      "[/"*"]")
        a=${btn:2:-1}
        (( num /= a )) || true
        ;;
      "["*"->"*"]")
        ab=${btn:1:-1}
        a=${ab%->*}
        b=${ab#*->}
        num=${num//$a/$b}
        ;;
      "[oct]")
        num=$(printf "%o" $num)
        ;;
      "[bksp]")
        (( num /= 10 )) || true
        ;;
      "["*"]")
        a=${btn:1:-1}
        (( num = num * 10 + a )) || true
        ;;
      esac

      if (( ${#num} < 5 )) && [[ ! -v reachable_sequences[$num] ]]; then
        reachable_sequences[$num]="$sequence$btn"
        reachable_at_current_length+=($num)
        (( total_within_length[-1] += $num ))

        # if (( ${#total_within_length[@]} <= 4 )); then
        #   echo $num \<- "${reachable_sequences[$num]}"
        # fi
      fi
    done
  done
done

# for num in "${!reachable_sequences[@]}"; do
#   echo $num \<- "${reachable_sequences[$num]}"
# done

echo ${total_within_length[3]} ${total_within_length[-1]}
