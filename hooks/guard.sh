#!/usr/bin/env bash
# guard.sh — refuse a stage until the one before it left a real, non-empty artefact
# usage: hooks/guard.sh next <run-dir>
#        hooks/guard.sh check <run-dir> <stage>
# exits: 0 open · 1 blocked · 2 bad usage or unknown stage
#
# The artefact is looked for only under the run directory, must exist, and must not be empty.
# A page URL must carry a URL, and a video must survive ffprobe: a receipt proves nothing.
set -u
cd "$(dirname "$0")/.." || exit 2
STAGES=(00-brief 01-search 02-hooks 03-script 04-text-check 05-voice 06-pictures 07-assemble 08-check 09-deliver)

run_format() {   # only the five documented formats count; anything else is a broken run
  local f
  f=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("format","short_video"))' \
      "$1/00-brief/brief.json" 2>/dev/null || echo short_video)
  case "$f" in short_video|carousel|single_card|x_post|x_thread) echo "$f" ;;
    *) echo "unknown-format" ;; esac
}

# which media stages the format actually needs
needs_voice()  { [ "$1" = "short_video" ]; }
needs_frames() { case "$1" in short_video|carousel|single_card) return 0 ;; *) return 1 ;; esac; }
needs_video()  { [ "$1" = "short_video" ]; }

required() {   # echoes the space-separated artefacts a stage must leave behind
  local stage="$1" fmt="${2:-short_video}"
  case "$stage" in
    00-brief)      echo "00-brief/brief.json" ;;
    01-search)     echo "01-search/facts.json" ;;
    02-hooks)      echo "02-hooks/hooks.json" ;;
    03-script)     echo "03-script/script.md 03-script/script-direct.txt 03-script/scenes.json 03-script/claims.json" ;;
    04-text-check) echo "04-text-check/critic.md 04-text-check/factcheck.md 04-text-check/verdict.json" ;;
    05-voice)      needs_voice  "$fmt" && echo "05-voice/audio/vo-final.mp3 05-voice/audio/stt-words.json 05-voice/voice.json" ;;
    06-pictures)   needs_frames "$fmt" && echo "06-pictures/scene_01.jpg" ;;
    07-assemble)   needs_video  "$fmt" && echo "07-assemble/out/main.mp4" ;;
    08-check)      needs_frames "$fmt" && echo "08-check/checks.json 08-check/frames/frame-00.jpg" ;;
    09-deliver)    printf '09-deliver/page-url.txt 09-deliver/caption.md 09-deliver/message.md 09-deliver/page/index.html 09-deliver/page/pack.zip '
                   needs_video "$fmt" && printf '09-deliver/page/main.mp4 '
                   { needs_frames "$fmt" && ! needs_video "$fmt"; } && printf '09-deliver/page/scene_01.jpg '
                   echo ;;
  esac
}

nonempty() { [ -s "$1" ]; }

done_stage() {
  local run="$1" stage="$2" fmt a
  fmt=$(run_format "$run")
  local req
  req=$(required "$stage" "$fmt")
  # a stage this format does not need is satisfied by a "skipped" receipt line
  if [ -z "$req" ]; then
    grep -qE "^$stage \| (done|skipped)" "$run/RECEIPT.md" 2>/dev/null
    return $?
  fi
  grep -qE "^$stage \| done" "$run/RECEIPT.md" 2>/dev/null || return 1
  for a in $req; do
    nonempty "$run/$a" || return 1
  done
  case "$stage" in
    00-brief)
      python3 - "$run/00-brief/brief.json" <<'PYCHK' || return 1
import json,sys
b=json.load(open(sys.argv[1]))
sys.exit(0 if all(str(b.get(k,"")).strip() for k in ("pillar","promise","audience")) else 1)
PYCHK
      ;;
    01-search)
      python3 - "$run/01-search/facts.json" <<'PYCHK' || return 1
import json,sys
rows=json.load(open(sys.argv[1]))
ok=[r for r in rows if r.get("url") and r.get("opened") is True]
sys.exit(0 if len(ok)>=3 else 1)
PYCHK
      ;;
    02-hooks)
      python3 - "$run/02-hooks/hooks.json" <<'PYCHK' || return 1
import json,sys
d=json.load(open(sys.argv[1]))
hs=d.get("hooks") or []
c=d.get("chosen")
sys.exit(0 if len(hs)>=3 and isinstance(c,int) and 1<=c<=len(hs) and d.get("chosen_by") else 1)
PYCHK
      ;;
  esac
  case "$stage" in
    03-script)
      python3 - "$run/03-script/claims.json" <<'PYCHK' || return 1
import json,sys
try: rows=json.load(open(sys.argv[1]))
except Exception: sys.exit(1)
sys.exit(0 if rows and all(r.get("url") for r in rows) else 1)
PYCHK
      ;;
    05-voice)
      python3 - "$run/05-voice/voice.json" <<'PYCHK' || return 1
import json,sys
try: v=json.load(open(sys.argv[1]))
except Exception: sys.exit(1)
sys.exit(0 if v.get("speed_factor") and v.get("paid_calls") and float(v.get("wpm",0))>0 else 1)
PYCHK
      [ "$(stat -c%s "$run/05-voice/audio/vo-final.mp3" 2>/dev/null || echo 0)" -gt 1000 ] || return 1
      ;;
    06-pictures)
      if needs_frames "$fmt"; then
        local total_p n_p
        total_p=$(python3 -c 'import json,sys;print(len(json.load(open(sys.argv[1]))))' "$run/03-script/scenes.json" 2>/dev/null) || return 1
        [ "$(grep -c '^[0-9]' "$run/06-pictures/prompts.md" 2>/dev/null)" -ge "$total_p" ] || return 1
        nonempty "$run/06-pictures/shots-check.md" || return 1
        for n_p in $(seq 1 "$total_p"); do
          [ -s "$run/06-pictures/scene_$(printf '%02d' "$n_p").jpg" ] \
            || [ -s "$run/06-pictures/scene_$(printf '%02d' "$n_p").png" ] || return 1
        done
      fi ;;
    08-check)
      [ "$(ls -1 "$run/08-check/frames" 2>/dev/null | wc -l)" -ge 3 ] || return 1
      python3 - "$run/08-check/checks.json" <<'PYCHK' || return 1
import json,sys
try: d=json.load(open(sys.argv[1]))
except Exception: sys.exit(1)
need=("duration_s","ratio","frames_pulled")
ok=(all(k in d for k in need) and float(d.get("duration_s",0))>0
    and d.get("caption_matches_speech") is True and d.get("frame0_stops_scroll") is True
    and len(d.get("frames_pulled") or [])>=3)
sys.exit(0 if ok else 1)
PYCHK
      ;;
    09-deliver)
      # a stills page must carry every frame the deck has
      if needs_frames "$fmt" && ! needs_video "$fmt"; then
        local n total=0
        total=$(python3 -c 'import json,sys;print(len(json.load(open(sys.argv[1]))))' "$run/03-script/scenes.json" 2>/dev/null) || return 1
        [ "${total:-0}" -gt 0 ] || return 1
        for n in $(seq 1 "$total"); do
          [ -s "$run/09-deliver/page/scene_$(printf '%02d' "$n").jpg" ] \
            || [ -s "$run/09-deliver/page/scene_$(printf '%02d' "$n").png" ] || return 1
        done
      fi ;;
  esac
  case "$stage" in
    04-text-check)
        for k in script critic facts platform; do
          grep -q "\"$k\": *\"pass\"" "$run/04-text-check/verdict.json" 2>/dev/null || return 1
        done ;;
    07-assemble)
        local mp4="$run/07-assemble/out/main.mp4"
        ffprobe -v error -show_entries format=duration "$mp4" >/dev/null 2>&1 || return 1
        ffprobe -v error -select_streams a -show_entries stream=codec_type -of csv=p=0 "$mp4" 2>/dev/null | grep -q audio || return 1
        nonempty "$run/07-assemble/out/main-240p.mp4" || return 1
        [ "$(stat -c%s "$mp4")" -lt 25000000 ] || return 1
        local wh brief_ratio
        wh=$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "$mp4" 2>/dev/null | head -1)
        brief_ratio=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("ratio","9:16"))' "$run/00-brief/brief.json" 2>/dev/null)
        python3 - "$wh" "$brief_ratio" <<'PYCHK'
import sys
try: w,h=[int(x) for x in sys.argv[1].split(",")[:2]]
except Exception: sys.exit(1)
r=sys.argv[2]
frac={"9:16":9/16,"4:5":4/5,"3:4":3/4,"16:9":16/9,"1:1":1.0}.get(r)
sys.exit(0 if frac and abs(w/h-frac)<0.02 else 1)
PYCHK
        [ $? -eq 0 ] || return 1 ;;
    09-deliver)
        grep -qE 'https?://' "$run/09-deliver/page-url.txt" 2>/dev/null || return 1
        local page="$run/09-deliver/page/index.html" f
        for f in "$run/09-deliver/page/"*.mp4 "$run/09-deliver/page/"*.zip "$run/09-deliver/page"/scene_0*.jpg; do
          [ -e "$f" ] || continue
          grep -qE "href=\"$(basename "$f")\"" "$page" || return 1
        done
        local fmt2 chars
        fmt2=$(run_format "$run")
        if [ "$fmt2" = "x_post" ]; then
          chars=$(wc -m < "$run/09-deliver/caption.md")
          [ "$chars" -le 300 ] || return 1
        fi ;;
  esac
  return 0
}

usage() { echo "usage: guard.sh next <run-dir> | guard.sh check <run-dir> <stage>" >&2; exit 2; }

cmd="${1:-}"; run="${2:-}"; want="${3:-}"
[ -n "$cmd" ] && [ -n "$run" ] && [ -f "$run/RECEIPT.md" ] || usage

if [ "$(run_format "$run")" = "unknown-format" ]; then
  echo "RESULT: brief.json names a format outside the five documented ones" >&2
  exit 2
fi

if [ "$cmd" = "next" ]; then
  for s in "${STAGES[@]}"; do done_stage "$run" "$s" || { echo "$s"; exit 0; }; done
  echo "all stages done"; exit 0
fi

if [ "$cmd" = "verify" ]; then
  # every stage, last included: this is the only command that can say "done"
  for s in "${STAGES[@]}"; do
    if ! done_stage "$run" "$s"; then
      echo "RESULT: $s is not proven — $(required "$s" "$(run_format "$run")")" >&2
      exit 1
    fi
  done
  url=$(grep -oE 'https?://[^ ]+' "$run/09-deliver/page-url.txt" 2>/dev/null | head -1)
  if [ -n "$url" ]; then
    grep -qF "$url" "$run/09-deliver/message.md" 2>/dev/null || {
      echo "RESULT: message.md does not carry $url" >&2; exit 1; }
  fi
  pack="$run/09-deliver/page/pack.zip"
  if [ -s "$pack" ]; then
    for want in page/index.html caption.md page/pack.zip; do
      unzip -l "$pack" 2>/dev/null | grep -q "$want" || {
        echo "RESULT: pack.zip does not contain $want" >&2; exit 1; }
    done
    needs_video "$(run_format "$run")" && { unzip -l "$pack" | grep -q "page/main.mp4" || {
      echo "RESULT: pack.zip does not contain page/main.mp4" >&2; exit 1; }; }
    needs_frames "$(run_format "$run")" && ! needs_video "$(run_format "$run")" && {
      unzip -l "$pack" | grep -q "page/scene_01.jpg" || {
        echo "RESULT: pack.zip does not contain page/scene_01.jpg" >&2; exit 1; }; }
  fi
  if [ "${3:-}" != "--no-net" ] && [ -n "$url" ]; then
    urls="$url $url/pack.zip"
    needs_video "$(run_format "$run")" && urls="$urls $url/main.mp4"
    { needs_frames "$(run_format "$run")" && ! needs_video "$(run_format "$run")"; } && urls="$urls $url/scene_01.jpg"
    for u in $urls; do
      code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$u" 2>/dev/null)
      if [ "$code" != "200" ]; then echo "RESULT: $u returned $code, not 200" >&2; exit 1; fi
    done
  fi
  if [ "${3:-}" = "--no-net" ]; then
    echo "RESULT: run verified — every stage proven (network checks skipped with --no-net)"
  else
    echo "RESULT: run verified — every stage proven, page and files return 200"
  fi
  exit 0
fi

if [ "$cmd" = "check" ]; then
  for s in "${STAGES[@]}"; do
    if [ "$s" = "$want" ]; then echo "RESULT: $want is open — every earlier stage proven"; exit 0; fi
    if ! done_stage "$run" "$s"; then
      echo "RESULT: blocked — $s is unproven (receipt, artefact, emptiness or content): $(required "$s" "$(run_format "$run")")" >&2
      exit 1
    fi
  done
  echo "unknown stage: $want" >&2; exit 2
fi

usage
