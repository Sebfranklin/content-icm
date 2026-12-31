#!/usr/bin/env bash
# guard.sh — refuse a stage when the one before it is unproven
# usage: hooks/guard.sh next <run-dir>            prints the folder you may work in
#        hooks/guard.sh check <run-dir> <stage>  exits 1 unless every earlier stage has a
#                                                done receipt AND its artefact exists on disk
# exits: 0 open · 1 blocked · 2 bad usage or unknown stage
set -u
cd "$(dirname "$0")/.." || exit 2
STAGES=(00-brief 01-search 02-hooks 03-script 04-text-check 05-voice 06-pictures 07-assemble 08-check 09-deliver)

# a stage is done only if RECEIPT.md has "stage | done | <artefacts> | <date>"
# and at least one named artefact exists under the run, the stage folder, or the repo.
done_stage() {
  local run="$1" stage="$2" line art a
  line=$(grep -E "^$stage \| done" "$run/RECEIPT.md" 2>/dev/null | tail -1) || return 1
  [ -n "$line" ] || return 1
  art=$(printf '%s' "$line" | awk -F'|' '{print $3}')
  printf '%s\n' "$art" | tr ',' '\n' | while read -r a; do
    a=$(printf '%s' "$a" | sed 's/^ *//;s/ *$//')
    [ -z "$a" ] && continue
    for base in "$run/$stage" "$run" "."; do
      [ -e "$base/$a" ] && { echo found; return 0; }
    done
  done | grep -q found
}

usage() { echo "usage: guard.sh next <run-dir> | guard.sh check <run-dir> <stage>" >&2; exit 2; }

cmd="${1:-}"; run="${2:-}"; want="${3:-}"
[ -n "$cmd" ] && [ -n "$run" ] && [ -f "$run/RECEIPT.md" ] || usage

if [ "$cmd" = "next" ]; then
  for s in "${STAGES[@]}"; do
    done_stage "$run" "$s" || { echo "$s"; exit 0; }
  done
  echo "all stages done"; exit 0
fi

if [ "$cmd" = "check" ]; then
  for s in "${STAGES[@]}"; do
    if [ "$s" = "$want" ]; then echo "RESULT: $want is open"; exit 0; fi
    if ! done_stage "$run" "$s"; then
      echo "RESULT: blocked — $s has no done receipt or its artefact is missing, so $want cannot start" >&2
      echo "open $s/GUIDE.md first" >&2
      exit 1
    fi
  done
  echo "unknown stage: $want" >&2; exit 2
fi

usage
