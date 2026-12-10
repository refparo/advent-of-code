#!/usr/bin/env bash
set -euo pipefail

# map[region:x,y]=tile
declare -A map
declare -a robots

for (( region = 0; ${| read row; REPLY=1; }; region++ )); do
  for (( y = 0; ${#row} > 0; y++ )); do
    for (( x = 0; x < ${#row}; x++ )); do
      map[$region:$x,$y]=${row:x:1}
      [[ ${row:x:1} == "@" ]] && robots+=("$region:$x,$y") || true
    done
    read row || break 2
  done
done

# region:x,y
declare -A visited=()
# region:x,y@cost
declare -a working=()
# costs[region]=cost
declare -A costs=()

for robot in ${robots[@]}; do
  visited[$robot]=
  working+=($robot@0)
done
while (( ${#working[@]} > 0 )); do
  robot=${working[-1]}
  unset working[-1]
  region=${robot%:*}
  cost=${robot#*@}
  xy=${robot#*:}
  xy=${xy%@*}
  x=${xy%,*}
  y=${xy#*,}
  for xy in "$((x+1)),$y" "$x,$((y+1))" "$((x-1)),$y" "$x,$((y-1))"; do
    [[ ! -v visited[$region:$xy] ]] || continue
    visited[$region:$xy]=
    case ${map[$region:$xy]} in
    ".")
      working=("$region:$xy@$((cost+1))" "${working[@]}")
      ;;
    "S")
      (( costs[$region] += cost + 1 ))
      ;;
    esac
  done
done

total_cost=1
for cost in ${costs[@]}; do
  (( total_cost *= cost ))
done
echo $total_cost
