#!/usr/bin/env bash
set -euo pipefail

readarray input
declare -ai counts
for id in "${input[@]}"; do
  counts[$id]+=1
done
sorted=($(
  for id in "${!counts[@]}"; do
    echo $id ${counts[id]}
  done | sort -n -k2 | cut -d' ' -f1
))
echo $((sorted[-1] * sorted[-2] * sorted[-3]))
echo $((sorted[0] * sorted[1] * sorted[2]))
