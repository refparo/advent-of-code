#!/usr/bin/env bash
set -euo pipefail

readarray -t program

acc=2026
for instr in "${program[@]}"; do
  if [[ "$instr" == *if* ]]; then
    (( ${instr#*if } )) || continue
  fi
  (( ${instr% if*}, 1 ))
done
echo $acc

splits=()
counts=(1)

(( INF = 2**63-1 ))

for instr in "${program[@]}"; do
  if [[ "$instr" == *if* ]]; then
    cond=${instr#*if }
    cmp=${cond#* }
    cmp=${cmp% *}
    new_split=${cond##* }
    if [[ $cmp == ">" ]]; then
      (( new_split++, 1 ))
    fi

    # split the array at $new_split
    #  s s ... s   s ... s s
    # l l l   l l=r r   r r r
    # =>
    #  s s ... s new_split  |  new_split s ... s s
    # l l l   l l         0 | 0         r r   r r r
    splits_l=()
    splits_r=()
    counts_l=()
    counts_r=()
    for (( i = 0; i < ${#splits[@]} && splits[i] < new_split; i++ )); do
      (( splits_l[i] = splits[i], counts_l[i] = counts[i], 1 ))
    done
    (( splits_l[i] = new_split, counts_l[i] = counts[i], counts_l[i+1] = 0, 1 ))
    (( i < ${#splits[@]} && splits[i] == new_split && (i++), 1 ))
    (( splits_r[0] = new_split, counts_r[0] = 0, 1 ))
    for (( j = 1; i < ${#splits[@]}; i++, j++ )); do
      (( splits_r[j] = splits[i], counts_r[j] = counts[i], 1 ))
    done
    (( i <= ${#splits[@]} && (counts_r[j] = counts[i]), 1 ))

    if [[ $cmp == ">" ]]; then
      declare -n splits_work=splits_r counts_work=counts_r splits_base=splits_l counts_base=counts_l
    else
      declare -n splits_work=splits_l counts_work=counts_l splits_base=splits_r counts_base=counts_r
    fi

    op="${instr% if*}"
  else
    declare -n splits_work=splits counts_work=counts
    op="$instr"
  fi

  op=${op#*= }

  if [[ "$op" == *+* ]]; then
    offset=${op#*+ }
    for (( i = 0; i < ${#splits_work[@]}; i++ )); do
      (( splits_work[i] += offset, 1 ))
    done
  else
    offset=${op% -*}
    for (( i = 0; i < ${#splits_work[@]}; i++ )); do
      (( splits_work[i] = offset - splits_work[i] + 1, 1 ))
    done
    for (( i = 0, j = ${#splits_work[@]} - 1; i < j; i++, j-- )); do
      (( tmp = splits_work[i], splits_work[i] = splits_work[j], splits_work[j] = tmp, 1 ))
    done
    for (( i = 0, j = ${#counts_work[@]} - 1; i < j; i++, j-- )); do
      (( tmp = counts_work[i], counts_work[i] = counts_work[j], counts_work[j] = tmp, 1 ))
    done
  fi

  if [[ "$instr" == *if* ]]; then
    # merge splits_work and splits_base back together
    splits=()
    counts=()
    (( i = 0, j = 0, 1 ))
    for (( k = 0; ; k++ )); do
      (( counts[k] = counts_base[i] + counts_work[j], 1 ))
      split_base=${splits_base[i]:-$INF}
      split_work=${splits_work[j]:-$INF}
      if (( split_base == INF && split_work == INF )); then break; fi
      if (( split_base < split_work )); then
        (( splits[k] = split_base, i++, 1 ))
      elif (( split_base > split_work )); then
        (( splits[k] = split_work, j++, 1 ))
      else
        (( splits[k] = split_base, i++, j++, 1 ))
      fi
    done
  fi
done
for (( i = 0; i < ${#splits[@]}; i++ )); do
  if (( splits[i] > 2026 )); then break; fi
done
declare -p splits counts
echo ${counts[i]}
