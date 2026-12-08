#!/usr/bin/env bash
set -euo pipefail

# Gaussian Elimination with Markowitz Pivoting

declare -a equations=()
declare -A mentions=()

while read instr; do
  case "$instr" in
  *at*) # a is at coords
    a=${instr% is*}
    coords=${instr#*at }
    mentions[$a]="${mentions[$a]:- }${#equations[@]} "
    equations+=("$a 1=$coords")
    ;;
  *from*) # a is offset from b
    a=${instr% is*}
    offset="${instr#*is }"
    offset=${offset% from*}
    b=${instr#*from }
    mentions[$a]="${mentions[$a]:- }${#equations[@]} "
    mentions[$b]="${mentions[$b]:- }${#equations[@]} "
    equations+=("$a 1 $b -1=$offset")
    ;;
  *between*) # a is between b and c
    a=${instr% is*}
    b="${instr#*between }"
    b=${b% and*}
    c=${instr#*and }
    mentions[$a]="${mentions[$a]:- }${#equations[@]} "
    mentions[$b]="${mentions[$b]:- }${#equations[@]} "
    mentions[$c]="${mentions[$c]:- }${#equations[@]} "
    equations+=("$a 2 $b -1 $c -1=0,0")
    ;;
  esac
done

function gcd {
  if (( $1 % $2 == 0)); then
    echo $2
  else
    gcd $2 $(( $1 % $2 ))
  fi
}

declare -A active_set
for idx in ${!equations[@]}; do
  active_set[$idx]=
done

declare -a elim_stack_var
declare -a elim_stack_idx

# eliminate variable $1 with equation $2
function eliminate {
  unset active_set[$2]
  elim_stack_var+=($1)
  elim_stack_idx+=($2)

  local eq=${equations[$2]}
  local -A "lhs=(${eq%=*})"
  local rhs=${eq#*=}

  local var
  for var in ${!lhs[@]}; do
    mentions[$var]="${mentions[$var]/ $2 / }"
  done

  local idx
  for idx in ${mentions[$1]}; do
    local eq1=${equations[$idx]}
    local -A "lhs1=(${eq1%=*})"
    local rhs1=${eq1#*=}
    local g=${ gcd ${lhs[$1]} ${lhs1[$1]}; }
    local scale=$(( lhs[$1] / g ))
    local scale1=$(( lhs1[$1] / g ))
    local var
    for var in ${!lhs1[@]}; do
      lhs1[$var]=$(( ${lhs1[$var]} * scale ))
    done
    for var in ${!lhs[@]}; do
      if [[ ! -v lhs1[$var] ]]; then
        mentions[$var]+="$idx "
      fi
      lhs1[$var]=$(( ${lhs1[$var]:-0} - ${lhs[$var]} * scale1 ))
      if (( lhs1[$var] == 0 )); then
        unset lhs1[$var]
        mentions[$var]="${mentions[$var]/ $idx / }"
      fi
    done
    rhs1=$(( ${rhs1%,*} * scale - ${rhs%,*} * scale1 )),$(( ${rhs1#*,} * scale - ${rhs#*,} * scale1 ))
    equations[$idx]="${lhs1[@]@K}=$rhs1"
  done
}

while (( ${#active_set[@]} > 0 || ${#mentions[@]} > 0 )); do
  for idx in ${!active_set[@]}; do
    eq=${equations[$idx]}
    declare -A "lhs=(${eq%=*})"
    if (( ${#lhs[@]} == 0 )); then
      unset active_set[$idx]
    elif (( ${#lhs[@]} == 1 )); then
      eliminate ${!lhs[@]} $idx
    fi
  done

  for var in ${!mentions[@]}; do
    idxs=(${mentions[$var]})
    if (( ${#idxs[@]} == 0 )); then
      unset mentions[$var]
    elif (( ${#idxs[@]} == 1 )); then
      eliminate $var ${idxs[@]}
    fi
  done

  # Seems we don't really need to implement full elimination
done

# solutions are represented as fractions num/den
declare -A solutions=()

while (( ${#elim_stack_var[@]} > 0 )); do
  var=${elim_stack_var[-1]}
  idx=${elim_stack_idx[-1]}
  unset elim_stack_var[-1]
  unset elim_stack_idx[-1]
  eq=${equations[$idx]}
  declare -A "lhs=(${eq%=*})"
  rhs=${eq#*=}
  den=1
  for var1 in ${!lhs[@]}; do
    [[ $var1 != $var ]] || continue
    # den * (lhs[var] * var + lhs[var1] * var1 + ...) = rhs
    # var1 = num1 / den1
    # => den * (lhs[var] * var + ...) = rhs - lhs[var1] * den * num1 / den1
    # => den * den1 * (lhs[var] * var + ...) = den1 * rhs - den * lhs[var1] * num1
    sol1=${solutions[$var1]:-0,0/1} # free variables are filled with zero
    num1=${sol1%/*}
    den1=${sol1#*/}
    rhs=$(( ${rhs%,*} * den1 - ${num1%,*} * den * ${lhs[$var1]} )),$(( ${rhs#*,} * den1 - ${num1#*,} * den * ${lhs[$var1]} ))
    (( den *= den1 ))
  done
  (( den *= ${lhs[$var]} ))
  g=$den
  [[ ${rhs%,*} == 0 ]] || g=${ gcd $g ${rhs%,*}; }
  [[ ${rhs#*,} == 0 ]] || g=${ gcd $g ${rhs#*,}; }
  (( g * den > 0 || (g = -g) ))
  solutions[$var]=$(( ${rhs%,*} / g )),$(( ${rhs#*,} / g ))/$(( den / g ))
done

echo ${solutions[SHOVEL]} ${solutions[X]}
