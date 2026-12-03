#!/usr/bin/env bash
set -euo pipefail

readarray -t input
size=${#input[@]}

declare -A trees
declare -a tree_x tree_y
for ((i=0; i < size; i++)); do
  for ((j=0; j < size; j++)); do
    if [[ ${input[i]:j:1} = '#' ]]; then
      trees[$i $j]=1
      tree_y+=($i)
      tree_x+=($j)
    fi
  done
done
tree_count=${#trees[@]}

square_count=0
rot_square_count=0
for ((i=0; i < tree_count; i++)); do
  x0=${tree_x[i]}
  y0=${tree_y[i]}
  for ((j=i + 1; j < tree_count; j++)); do
    (((vx = tree_x[j] - x0) > 0)) || continue
    (((vy = tree_y[j] - y0) <= x0)) || break
    # vy >= 0 because of the insertion order of ${tree_pos[@]}
    if [[
      -v trees["$((y0+vx)) $((x0-vy))"]
      && -v trees["$((y0+vy+vx)) $((x0+vx-vy))"]
    ]]; then
      ((rot_square_count += 1))
      ((vy == 0)) && ((square_count += 1))
    fi
  done
done
echo $square_count $rot_square_count
