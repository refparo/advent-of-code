#!/usr/bin/env bash
set -euo pipefail

# board["x,y"]=tile
declare -A board=()

for (( y = 0; ${| read row; REPLY=$?; } == 0; y++ )); do
  for (( x = 0; x < ${#row}; x++ )); do
    board[$x,$y]=${row:x:1}
  done
done

h=$y
w=$x

for (( x = 0; x < w; x++ )); do
  board[$x,-1]='#'
  board[$x,$h]='#'
done
for (( y = 0; y < h; y++ )); do
  board[-1,$y]='#'
  board[$w,$y]='#'
done

function print_board {
  local x y
  for (( y = 0; y < h; y++ )); do
    for (( x = 0; x < w; x++ )); do
      printf "%s" "${board[$x,$y]}"
    done
    printf "\n"
  done
}

function cost_board {
  local x y tile_cost cost=0
  for (( y = 0; y < h; y++ )); do
    for (( x = 0; x < w; x++ )); do
      case "${board[$x,$y]}" in
      "|") tile_cost=2;;
      "-") tile_cost=3;;
      "F") tile_cost=5;;
      "7") tile_cost=7;;
      "L") tile_cost=11;;
      "J") tile_cost=13;;
      *) continue;;
      esac
      (( cost += tile_cost * (1 + y + x * 1000) ))
    done
  done
  echo $cost
}

while true; do
  for (( y = 0; y < h; y++ )); do
    for (( x = 0; x < w; x++ )); do
      [[ "${board[$x,$y]}" == "." ]] || continue
      # up, right, down, left
      case "${board[$x,$((y-1))]}${board[$((x+1)),$y]}${board[$x,$((y+1))]}${board[$((x-1)),$y]}" in
      [#\-LJ][#\|FL]?? | ??[\|LJ][\-FL]) board[$x,$y]="7";;
      ?[#\|FL][#\-F7]? | [\|F7]??[\-FL]) board[$x,$y]="J";;
      ??[#\-F7][#\|7J] | [\|F7][\-7J]??) board[$x,$y]="L";;
      [#\-LJ]??[#\|7J] | ?[\-7J][\|LJ]?) board[$x,$y]="F";;
      [#\-LJ]?[#\-F7]? | ?[\-7J]?[\-FL]) board[$x,$y]="-";;
      ?[#\|FL]?[#\|7J] | [\|F7]?[\|LJ]?) board[$x,$y]="|";;
      *) continue;;
      esac
      progress=
    done
  done
  [[ -v progress ]] || break
  unset progress
done

cost_board
