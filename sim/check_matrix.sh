#!/usr/bin/env bash
# Run in a disposable build directory. Never changes the existing sim/run.do.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
mode=${1:-matrix}
case "$mode" in
  1|2|4) sizes=("$mode") ;;
  all|matrix) sizes=(1 2 4) ;;
  *) echo 'Usage: bash sim/check_matrix.sh [1|2|4|matrix|all]'; exit 2 ;;
esac
for cmd in vlib vcom vsim; do
  command -v "$cmd" >/dev/null || { echo "Missing $cmd. Try module load QuestaSim/2025.3"; exit 1; }
done
mkdir -p build
cd "$(mktemp -d "$root/build/matrix.XXXXXX")"
echo "Simulation directory: $PWD"
vlib work
for unit in half_adder full_adder adder16 mult16 adder19 mac matmul_ctrl matmul_datapath matmul; do
  vcom -2008 "$root/src/$unit.vhd"
done
vcom -2008 "$root/tb/matrix_cases.vhd" "$root/tb/matmul_tb.vhd"

simulate() {
  local log=$1 marker=$2
  shift 2
  vsim -c "$@" -do "$root/sim/matrix_batch.do" 2>&1 | tee "$log"
  if ! grep -Fq "$marker" "$log" || grep -Eq 'FAIL |\*\* (Error|Fatal|Failure):' "$log"; then
    echo "Check $PWD/$log"
    exit 1
  fi
}
for n in "${sizes[@]}"; do
  simulate "matrix_$n.log" "PASS matmul LANES=$n cases=10 " "-gLANES=$n" work.matmul_tb
done
if [[ $mode == all ]]; then
  for unit in half_adder full_adder adder16 mult16 adder19 mac; do
    vcom -2008 "$root/tb/${unit}_tb.vhd"
    case "$unit" in
      mac) marker='PASS mac: 31 cycles' ;;
      adder19) marker='PASS adder19: 46 checks' ;;
      *) marker='all tests passed' ;;
    esac
    simulate "$unit.log" "$marker" "work.${unit}_tb"
  done
  echo 'PASS regression: 6 unit tests + 3 matrix configurations'
else
  echo "PASS matrix configurations: ${sizes[*]}"
fi
grep -h 'PASS matmul LANES=' matrix_*.log
