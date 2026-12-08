#!/usr/bin/env bash
set -euo pipefail

read -d": "
read seed
read -d": "
read start
read -d": "
read length

(( start -= 1 ))
(( end = start + length ))

step=0
state=$seed
while (( ${#state} < end )); do
  state+=$(rev <<< ${state:step:step+1})
  (( step += 1 ))
done
echo ${state:start:length}

# tail[0:1] == rev state[0:1]
# tail[1:3] == rev state[1:3]
# tail[3:6] == rev state[2:5]
# tail[n(n+1)/2:(n+1)(n+2)/2] == rev state[n:2n+1] = state[2n:n-1]
# n(n+1)/2 = x => n^2 + n - 2x = 0 => n = (sqrt(1 + 8x) - 1) / 2

offset=100000000000000
(( start += offset ))
(( end += offset ))

for (( i = start; i < end; i++ )); do
  (( x = i ))
  while (( x >= ${#seed} )); do
    (( x -= ${#seed} )) || true
    n=$(awk 'BEGIN { printf "%d", (sqrt(1 + 8 * '$x') - 1) / 2 }')
    (( offset = x - (n * (n + 1)) / 2 )) || true
    (( x = 2 * n - offset )) || true
  done
  printf ${seed:x:1}
done
echo
