#!/usr/bin/env bash
# guard.sh — refuse a stage when the one before it has no receipt
# usage: hooks/guard.sh next <run-dir>      prints the folder you are allowed to work in
#        hooks/guard.sh check <run-dir> <stage>   exits 1 if an earlier stage is unproven
set -u
STAGES=(00-brief 01-search 02-hooks 03-script 04-text-check 05-voice 06-pictures 07-assemble 08-check 09-deliver)

done_stage() {  # has this stage a done receipt?
  grep -qE "^$2 \| done" "$1/RECEIPT.md" 2>/dev/null
}

cmd="${1:-}"; run="${2:-}"; want="${3:-}"
if [ -z "$cmd" ] || [ -z "$run" ] || [ ! -f "$run/RECEIPT.md" ]; then
  echo "usage: guard.sh next <run-dir> | guard.sh check <run-dir> <stage>" >&2; exit 2
fi

if [ "$cmd" = "next" ]; then
  for s in "${STAGES[@]}"; do
    if ! done_stage "$run" "$s"; then echo "$s"; exit 0; fi
  done
  echo "all stages done"; exit 0
fi

if [ "$cmd" = "check" ]; then
  for s in "${STAGES[@]}"; do
    [ "$s" = "$want" ] && { echo "RESULT: $want is open"; exit 0; }
    if ! done_stage "$run" "$s"; then
      echo "RESULT: blocked — $s has no done receipt, so $want cannot start" >&2
      echo "open $s/GUIDE.md first" >&2
      exit 1
    fi
  done
  echo "unknown stage: $want" >&2; exit 2
fi

echo "unknown command: $cmd" >&2; exit 2
