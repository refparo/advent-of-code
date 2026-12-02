#!/usr/bin/env bash
set -euo pipefail

read input
declare -A idx_of_color=([r]=0 [o]=1 [y]=2 [g]=3 [b]=4 [v]=5)
color_count=${#idx_of_color[@]}
position=${idx_of_color[r]}
distance=0
for ((i=0; i<${#input}; i++)); do
  next=${idx_of_color[${input:i:1}]}
  ((distance+=(next - position + color_count - 1) % color_count + 1))
  position=$next
done
echo $distance
echo $((${#input} * 6 - 5)) # assuming input contains 'o'
