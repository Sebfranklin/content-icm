#!/usr/bin/env bash
# guard.sh — refuse a stage until the one before it left a real artefact
# usage: hooks/guard.sh next <run-dir>
#        hooks/guard.sh check <run-dir> <stage>
# exits: 0 open · 1 blocked · 2 bad usage or unknown stage
#
# Each stage has its own required file, looked for ONLY under the run directory,
# so a receipt that names RECEIPT.md (or any repo file) proves nothing.
set -u
cd "$(dirname "$0")/.." || exit 2
STAGES=(00-brief 01-search 02-hooks 03-script 04-text-check 05-voice 06-pictures 07-assemble 08-check 09-deliver)

run_format() {  # the format decides which media stages are required at all
  python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("format","short_video"))' \
    "$1/00-brief/brief.json" 2>/dev/null || echo short_video
}

required() {   # echoes the space-separated artefacts a stage must leave behind
  local stage="$1" fmt="${2:-short_video}" media=0
  case "$fmt" in short_video|carousel|single_card) media=1 ;; esac
  case "$stage" in
    05-voice|06-pictures|07-assemble|08-check)
      [ "$media" = "1" ] || { echo ""; return 0; } ;; esac
  case "$stage" in
    00-brief)     echo "00-brief/brief.json" ;;
    01-search)    echo "01-search/facts.json" ;;
    02-hooks)     echo "02-hooks/hooks.json" ;;
    03-script)    echo "03-script/script.md 03-script/script-direct.txt 03-script/scenes.json" ;;
    04-text-check) echo "04-text-check/critic.md 04-text-check/factcheck.md 04-text-check/verdict.json" ;;
    05-voice)     echo "05-voice/audio/vo-final.mp3 05-voice/audio/stt-words.json 05-voice/voice.json" ;;
    06-pictures)  echo "06-pictures/scene_01.jpg" ;;
    07-assemble)  echo "07-assemble/out/main.mp4" ;;
    08-check)     echo "08-check/checks.json" ;;
    09-deliver)   echo "09-deliver/page-url.txt 09-deliver/caption.md 09-deliver/message.md 09-deliver/page/index.html"
                  [ "$media" = "1" ] && echo " 09-deliver/page/main.mp4" ;;
  esac
}

done_stage() {
  local run="$1" stage="$2" a
  grep -qE "^$stage \| done" "$run/RECEIPT.md" 2>/dev/null || return 1
  for a in $(required "$stage" "$(run_format "$run")"); do
    [ -e "$run/$a" ] || return 1
  done
  # the text check must actually say pass, not just exist
  if [ "$stage" = "04-text-check" ]; then
    grep -q '"script": *"pass"' "$run/04-text-check/verdict.json" 2>/dev/null || return 1
  fi
  return 0
}

usage() { echo "usage: guard.sh next <run-dir> | guard.sh check <run-dir> <stage>" >&2; exit 2; }

cmd="${1:-}"; run="${2:-}"; want="${3:-}"
[ -n "$cmd" ] && [ -n "$run" ] && [ -f "$run/RECEIPT.md" ] || usage

if [ "$cmd" = "next" ]; then
  for s in "${STAGES[@]}"; do done_stage "$run" "$s" || { echo "$s"; exit 0; }; done
  echo "all stages done"; exit 0
fi

if [ "$cmd" = "check" ]; then
  for s in "${STAGES[@]}"; do
    if [ "$s" = "$want" ]; then echo "RESULT: $want is open"; exit 0; fi
    if ! done_stage "$run" "$s"; then
      echo "RESULT: blocked — $s is unproven (receipt or required file missing): $(required "$s" "$(run_format "$run")")" >&2
      exit 1
    fi
  done
  echo "unknown stage: $want" >&2; exit 2
fi

usage
