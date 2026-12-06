#!/usr/bin/env bash
set -euo pipefail

declare -A net
while read line; do
  a=${line%-*}
  bs=${line#*-}
  for b in ${bs//,/ }; do
    net[$a]+=" $b"
    net[$b]+=" $a"
  done
done

corners=()
for light in ${!net[@]}; do
  arr=(${net[$light]})
  if (( ${#arr[@]} == 2 )); then
    corners+=($light)
  fi
done

size=$(awk 'BEGIN { printf "%d", sqrt('${#net[@]}') - 1 }')
distances=()

for corner in ${corners[@]}; do
  declare -A frontier=([$corner]=)
  declare -A visited=([$corner]=)

  for ((i=1; i <= size * 2; i++)); do
    declare -A next_frontier=()

    for light in ${!frontier[@]}; do
      for neighbor in ${net[$light]}; do
        [[ -v visited[$neighbor] ]] || {
          next_frontier[$neighbor]=
          visited[$neighbor]=
          if (( neighbor >= 1 && neighbor <= 3 || neighbor == 2026 )); then
            distances[$neighbor]+=" $i"
          fi
        }
      done
    done

    declare -A "frontier=(${next_frontier[@]@K})"

    if (( i == size )); then
      if ! declare -p intersection > /dev/null 2> /dev/null; then
        declare -A "intersection=(${frontier[@]@K})"
      else
        for light in ${!intersection[@]}; do
          [[ -v frontier[$light] ]] || unset intersection[$light]
        done
      fi
    fi
  done
done

echo ${!intersection[@]}

# My output:
#    1 "49 31 63 17"
#    2 "38 42 16 64"
#    3 "35 45 67 13"
# 2026 "45 35 53 27"
echo ${distances[@]@K}

# L1 = (47, 30)
# L2 = (29, 59)
# L3 = (56, 35)
#
# d(L, Corner-x-y) = (xL - xCorner-x-y) + (yL - yCorner-x-y)
#                  = (x + y)L - (x + y)Corner-x-y
# For corner at (-x, -y), d(L, Corner-x-y) - (x + y)L = const.
#
# d(L, Corner-x+y) = (xL - xCorner-x+y) + (yCorner-x+y - yL)
#                  = (x - y)L - (x - y)Corner-x+y
# Likewise, for corner at (-x, +y), d(L, Corner-x-y) - (x - y)L = const.
#
# (x + y)L1 = 77  (x - y)L1 = 17
# (x + y)L2 = 88  (x - y)L2 = -30
# (x + y)L3 = 91  (x - y)L3 = 21
#
# d(L, Corner-x-y) - (x + y)L:
#                *
# array([[-28, -46, -14, -60],
#        [-50, -46, -72, -24],
#        [-56, -46, -24, -78]])
#
# d(L, Corner-x+y) - (x - y)L:
#                  *
# array([[32, 14, 46,  0],
#        [68, 72, 46, 94],
#        [14, 24, 46, -8]])
#
# Now we have:
# (x + y)Corner-x-y = 46,
# (x - y)Corner-x+y = -46,
# d(L2026, Corner-x-y) = 35,
# d(L2026, Corner-x+y) = 53.
#
# Solve the equation:
# 35 = (x + y) - 46
# 53 = (x - y) - (-46)
#
# The answer is x = 44, y = 37.
