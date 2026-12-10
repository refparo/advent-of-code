#!/usr/bin/env bash
set -euo pipefail

# note: part 2 runs for about 1 min

# map[region:x,y]=tile
declare -A map
# robots[region]="x,y x,y ... "
declare -A robots

for (( region = 0; ${| read row; REPLY=1; }; region++ )); do
  for (( y = 0; ${#row} > 0; y++ )); do
    for (( x = 0; x < ${#row}; x++ )); do
      map[$region:$x,$y]=${row:x:1}
      # work in reverse in part 1 to prepare the distance map for part 2
      [[ ${row:x:1} == "S" ]] && robots[$region]+="$x,$y " || true
    done
    read row || break 2
  done
done

# part 1: standard BFS

# dircosts[region:x,y]="r_cost d_cost l_cost u_cost"
declare -A dircosts=()
# region:x,y@cost&r_cost d_cost l_cost u_cost
declare -a working=()
working_head=0
# costs[region]=cost
declare -A costs=()

for region in ${!robots[@]}; do
  for robot in ${robots[$region]}; do
    dircosts[$region:$robot]="0 0 0 0"
    working+=($region:$robot@0)
  done
  unset robots[$region]
done
while (( working_head < ${#working[@]} )); do
  robot=${working[$working_head]}
  (( working_head += 1 ))
  region=${robot%:*}
  cost_dircost=${robot#*@}
  cost=$((${cost_dircost%&*}+1))
  dircost="${cost_dircost#*&}"
  xy=${robot#*:}
  xy=${xy%@*}
  x=${xy%,*}
  y=${xy#*,}
  options=("$((x-1)),$y" "$x,$((y-1))" "$((x+1)),$y" "$x,$((y+1))")
  for i in ${!options[@]}; do
    xy=${options[$i]}
    [[ ! -v dircosts[$region:$xy] ]] || continue
    this_dircost=($dircost)
    (( this_dircost[$i] += 1 ))
    dircosts[$region:$xy]="${this_dircost[*]}"
    case ${map[$region:$xy]} in
    ".")
      working+=("$region:$xy@$cost&${this_dircost[*]}")
      ;;
    "@")
      working+=("$region:$xy@$cost&${this_dircost[*]}")
      (( costs[$region] += cost ))
      robots[$region]+="$xy "
      ;;
    esac
  done
done

total_cost=1
for cost in ${costs[@]}; do
  (( total_cost *= cost ))
done
echo $total_cost

# part 2: A* on product space with heuristic
# (sum (max cost_xy_dir for xy in robots) for dir)

total_cost=1
for region in ${!robots[@]}; do
  # costs["x,y x,y ... "]=cost
  declare -A costs=(["${robots[$region]}"]=0)

  dir_heuristic=(0 0 0 0)
  for xy in ${robots[$region]}; do
    dircost=(${dircosts[$region:$xy]})
    for i in ${!dircost[@]}; do
      (( dir_heuristic[i] = dircost[i] > dir_heuristic[i] ? dircost[i] : dir_heuristic[i] ))
    done
  done
  min_score=0
  for s in ${dir_heuristic[@]}; do
    (( min_score += s ))
  done
  # working[cost+heuristic]="'x,y x,y ... @cost' 'x,y x,y ... @cost' ..."
  declare -a working=([$min_score]="'${robots[$region]}@0'")

  while (( ${#working[@]} > 0 )); do
    while [[ ! -v working[$min_score] ]]; do
      (( min_score += 1 ))
    done

    declare -a "working_min_score=(${working[$min_score]})"
    unset working[$min_score]
    while (( ${#working_min_score[@]} > 0 )); do
      state=${working_min_score[-1]}
      unset working_min_score[-1]
      cost=$((${state#*@}+1))
      state=(${state%@*})
      score=$min_score

      for dxy in "1,0" "0,1" "-1,0" "0,-1"; do
        new_state=""
        dir_heuristic=(0 0 0 0)
        shelter_reached=0
        for i in ${!state[@]}; do
          xy=${state[$i]}
          new_xy=$((${xy%,*}+${dxy%,*})),$((${xy#*,}+${dxy#*,}))
          case ${map[$region:$new_xy]} in
          "."|"@")
            new_state+="$new_xy "
            ;;
          "S")
            new_state+="$new_xy "
            (( shelter_reached += 1 ))
            ;;
          "#")
            new_state+="$xy "
            [[ ${map[$region:$xy]} != "S" ]] || (( shelter_reached += 1 ))
            new_xy=$xy
            ;;
          esac
          dircost=(${dircosts[$region:$new_xy]})
          for i in ${!dircost[@]}; do
            (( dir_heuristic[i] = dircost[i] > dir_heuristic[i] ? dircost[i] : dir_heuristic[i] )) || true
          done
        done
        [[ ! -v costs[$new_state] ]] || (( cost < costs[$new_state] )) || continue
        if [[ $shelter_reached == ${#state[@]} ]]; then
          (( total_cost *= cost ))
          continue 4
        else
          costs[$new_state]=$cost
          heuristic=0
          for s in ${dir_heuristic[@]}; do
            (( heuristic += s )) || true
          done
          score=$((cost+heuristic))
          if (( score > min_score )); then
            working[$score]+=" '$new_state@$cost'"
          else
            working_min_score+=("$new_state@$cost")
          fi
        fi
      done
    done
  done
done
echo $total_cost
