#!/usr/bin/env bash
set -euo pipefail

readarray -t input

long_barcode=""
for barcode in "${input[@]}"; do
  long_barcode+="$barcode"
done
input+=("$long_barcode")

total=0
for barcode in "${input[@]}"; do
  for ((len=1; len <= ${#barcode}; len++)); do
    instr=${barcode:0:len}
    for ((i=len; i < ${#barcode}; i += len)); do
      for ((j=0; j < len && i + j < ${#barcode}; j++)); do
        [[ ${instr:j:1} == ${barcode:i+j:1} ]] || {
          [[ ${barcode:i+j:1} == ${instr:j:1} ]] &&
            instr="${instr:0:j}${barcode:i+j:1}${instr:j+1}"
        } || continue 3
      done
    done
    break
  done
  ((total += len))
done
echo $((total - len)) $len
