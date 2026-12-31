#!/usr/bin/env bash
# guard.sh — stops a stage being skipped. It does not judge quality.
# usage: hooks/guard.sh next <run>      which folder may I work in?
#        hooks/guard.sh check <run> <stage>   may I start this stage?
#        hooks/guard.sh verify <run>     has every stage left its file?
# exits: 0 ok · 1 blocked · 2 bad usage
#
# Why this is short: a gate is for ORDER, not for taste. Whether a script is
# good, a picture is right, or a caption fits is written in each GUIDE.md's
# DONE WHEN and judged by a reviewer — not by a shell script pretending to be
# one. Every line here answers "did the previous folder happen", nothing else.
set -u
cd "$(dirname "$0")/.." || exit 2

STAGES="00-brief 01-search 02-hooks 03-script 04-text-check 05-voice 06-pictures 07-assemble 08-check 09-deliver"

run_format() {
  python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("format","short_video"))' \
    "$1/00-brief/brief.json" 2>/dev/null || echo short_video
}

# the one file a stage must leave behind; empty means "not required for this format"
needed() {
  case "$1:$2" in
    00-brief:*)      echo "00-brief/brief.json" ;;
    01-search:*)     echo "01-search/facts.json" ;;
    02-hooks:*)      echo "02-hooks/hooks.json" ;;
    03-script:*)     echo "03-script/script.md" ;;
    04-text-check:*) echo "04-text-check/verdict.json" ;;
    05-voice:*)      [ "$2" = "short_video" ] && echo "05-voice/audio/vo-final.mp3" ;;
    06-pictures:*)   case "$2" in short_video|carousel|single_card) echo "06-pictures/scene_01.jpg" ;; esac ;;
    07-assemble:*)   [ "$2" = "short_video" ] && echo "07-assemble/out/main.mp4" ;;
    08-check:*)      echo "08-check/checks.json" ;;
    09-deliver:*)    echo "09-deliver/page-url.txt" ;;
  esac
}

done_stage() {
  run="$1"; stage="$2"; fmt=$(run_format "$1")
  want=$(needed "$stage" "$fmt")
  if [ -z "$want" ]; then
    grep -qE "^$stage \| (done|skipped)" "$run/RECEIPT.md" 2>/dev/null
    return $?
  fi
  grep -qE "^$stage \| done" "$run/RECEIPT.md" 2>/dev/null || return 1
  [ -s "$run/$want" ]
}

case "${1:-}" in
  next)
    for s in $STAGES; do done_stage "${2:-}" "$s" || { echo "$s"; exit 0; }; done
    echo "all stages done"; exit 0 ;;
  check)
    for s in $STAGES; do
      [ "$s" = "${3:-}" ] && { echo "RESULT: ${3} is open"; exit 0; }
      done_stage "${2:-}" "$s" || { echo "RESULT: blocked — $s has no receipt or file yet" >&2; exit 1; }
    done
    echo "unknown stage: ${3:-}" >&2; exit 2 ;;
  verify)
    for s in $STAGES; do
      done_stage "${2:-}" "$s" || { echo "RESULT: $s is not proven" >&2; exit 1; }
    done
    echo "RESULT: every stage left its file"; exit 0 ;;
  *) echo "usage: guard.sh next|check|verify <run> [stage]" >&2; exit 2 ;;
esac
