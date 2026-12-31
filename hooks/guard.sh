#!/usr/bin/env bash
# guard.sh — refuse a stage until the one before it left real, checkable evidence
# usage: hooks/guard.sh next <run-dir>
#        hooks/guard.sh check <run-dir> <stage>     may I start this stage?
#        hooks/guard.sh verify <run-dir> [--no-net] is the whole run actually done?
# exits: 0 open / verified · 1 blocked · 2 bad usage, unknown stage or unknown format
#
# Nothing here is satisfied by a file's existence: names, sizes, shapes, values,
# hashes and links are all read, because a placeholder that passes is worse than
# no gate at all.
set -u
cd "$(dirname "$0")/.." || exit 2
STAGES=(00-brief 01-search 02-hooks 03-script 04-text-check 05-voice 06-pictures 07-assemble 08-check 09-deliver)

run_format() {
  local f
  f=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("format","short_video"))' \
      "$1/00-brief/brief.json" 2>/dev/null || echo short_video)
  case "$f" in short_video|carousel|single_card|x_post|x_thread) echo "$f" ;;
    *) echo "unknown-format" ;; esac
}
brief_get() { python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get(sys.argv[2],""))' \
                "$1/00-brief/brief.json" "$2" 2>/dev/null; }

needs_voice()  { [ "$1" = "short_video" ]; }
needs_frames() { case "$1" in short_video|carousel|single_card) return 0 ;; *) return 1 ;; esac; }
needs_video()  { [ "$1" = "short_video" ]; }
stills_only()  { needs_frames "$1" && ! needs_video "$1"; }

required() {
  local stage="$1" fmt="${2:-short_video}"
  case "$stage" in
    00-brief)      echo "00-brief/brief.json" ;;
    01-search)     echo "01-search/facts.json" ;;
    02-hooks)      echo "02-hooks/hooks.json" ;;
    03-script)     echo "03-script/script.md 03-script/script-direct.txt 03-script/scenes.json 03-script/claims.json" ;;
    04-text-check) echo "04-text-check/critic.md 04-text-check/factcheck.md 04-text-check/verdict.json" ;;
    05-voice)      needs_voice "$fmt" && echo "05-voice/audio/vo-final.mp3 05-voice/audio/stt-words.json 05-voice/voice.json" ;;
    06-pictures)   needs_frames "$fmt" && echo "06-pictures/scene_01.jpg 06-pictures/prompts.md 06-pictures/shots-check.md" ;;
    07-assemble)   needs_video "$fmt" && echo "07-assemble/out/main.mp4 07-assemble/out/main-240p.mp4" ;;
    77-never)      : ;;
    08-check)
      if needs_frames "$fmt"; then
        echo "08-check/checks.json 08-check/frames/frame-00.jpg 08-check/frames/frame-mid.jpg 08-check/frames/frame-end.jpg"
      else
        echo "08-check/checks.json"
      fi ;;
    09-deliver)    printf '09-deliver/page-url.txt 09-deliver/caption.md 09-deliver/message.md 09-deliver/page/index.html 09-deliver/page/pack.zip '
                   needs_video "$fmt" && printf '09-deliver/page/main.mp4 '
                   stills_only "$fmt" && printf '09-deliver/page/scene_01.jpg '
                   echo ;;
  esac
}

nonempty() { [ -s "$1" ]; }

duration_of() { ffprobe -v error -show_entries format=duration -of default=nk=1:nw=1 "$1" 2>/dev/null | head -1; }

# weighted character count: a URL costs 23, an emoji 2, everything else 1
weighted_len() {
  python3 - "$1" <<'PY'
import re, sys, unicodedata
t = open(sys.argv[1], encoding="utf-8").read().rstrip("\n")
t = re.sub(r'https?://\S+', "x" * 23, t)
n = 0
for ch in t:
    n += 2 if unicodedata.category(ch) in ("So", "Sk") else 1
print(n)
PY
}

done_stage() {
  local run="$1" stage="$2" fmt a req
  fmt=$(run_format "$run")
  req=$(required "$stage" "$fmt")
  if [ -z "$req" ]; then
    grep -qE "^$stage \| (done|skipped)" "$run/RECEIPT.md" 2>/dev/null
    return $?
  fi
  if ! grep -qE "^$stage \| done" "$run/RECEIPT.md" 2>/dev/null; then
    # only a stage whose guide says to skip it may record "skipped"
    case "$stage:$fmt" in
      05-voice:*|06-pictures:x_post|06-pictures:x_thread|07-assemble:*|08-check:x_post|08-check:x_thread)
        grep -qE "^$stage \| skipped" "$run/RECEIPT.md" 2>/dev/null || return 1 ;;
      *) return 1 ;;
    esac
  fi
  for a in $req; do nonempty "$run/$a" || return 1; done

  local total_p n_p
  case "$stage" in
    00-brief)
      local acct pil
      acct=$(brief_get "$run" account); pil=$(brief_get "$run" pillar)
      [ -f "platforms/$acct.md" ] || return 1
      python3 - "platforms/$acct.md" "$pil" <<'PY' || return 1
import re,sys
lines=open(sys.argv[1]).read().splitlines(); pil=sys.argv[2].strip()
block=[]
inside=False
for line in lines:
    if re.match(r"\s*-?\s*Pillars?", line, re.I):
        inside=True; block.append(line); continue
    if inside:
        if line.startswith("- ") or line.startswith("#") or not line.strip():
            break
        block.append(line)
lines = " ".join(block)
lines = re.sub(r"^\s*-?\s*Pillars?\s*:?\s*", "", lines, flags=re.I)
lines = re.sub(r"\([^)]*\)", " ", lines)             # the parenthetical explains, it is not a pillar
tokens = set(x.strip(" .`*-") for x in re.split(r"[,·]", lines) if x.strip(" .`*-"))
tokens.discard("Pillars")
tokens = set(t for t in tokens if re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*", t))
sys.exit(0 if pil in tokens else 1)
PY
      python3 - "$run/00-brief/brief.json" <<'PY' || return 1
import json,sys
b=json.load(open(sys.argv[1]))
sys.exit(0 if all(str(b.get(k,"")).strip() for k in ("pillar","promise","audience")) else 1)
PY
      ;;
    01-search)
      python3 - "$run/01-search/facts.json" <<'PY' || return 1
import json,sys
rows=json.load(open(sys.argv[1]))
sys.exit(0 if len([r for r in rows if r.get("url") and r.get("opened") is True])>=3 else 1)
PY
      ;;
    02-hooks)
      python3 - "$run/02-hooks/hooks.json" <<'PY' || return 1
import json,sys
d=json.load(open(sys.argv[1])); hs=d.get("hooks") or []; c=d.get("chosen")
sys.exit(0 if len(hs)>=3 and isinstance(c,int) and 1<=c<=len(hs) and d.get("chosen_by") else 1)
PY
      ;;
    03-script)
      python3 - "$run/03-script/claims.json" "$run/01-search/facts.json" <<'PY' || return 1
import json,sys
claims=json.load(open(sys.argv[1])); facts=json.load(open(sys.argv[2]))
urls={f.get("url") for f in facts}
sys.exit(0 if claims and all(c.get("url") in urls for c in claims) else 1)
PY
      ;;
    04-text-check)
      for a in script critic facts platform; do
        grep -q "\"$a\": *\"pass\"" "$run/04-text-check/verdict.json" 2>/dev/null || return 1
      done ;;
    05-voice)
      python3 - "$run/05-voice/voice.json" <<'PY' || return 1
import json,sys
v=json.load(open(sys.argv[1]))
sys.exit(0 if 0.8 <= float(v.get("speed_factor",0)) <= 1.5
         and v.get("paid_calls")
         and 120 <= float(v.get("wpm",0)) <= 240 else 1)
PY
      [ "$(stat -c%s "$run/05-voice/audio/vo-final.mp3" 2>/dev/null || echo 0)" -gt 1000 ] || return 1
      python3 - "$run/05-voice/audio/stt-words.json" "$run/05-voice/voice.json" <<'PY' || return 1
import json,sys
try: words=json.load(open(sys.argv[1]))
except Exception: sys.exit(1)
v=json.load(open(sys.argv[2])); dur=float(v.get("duration_s",0))
sys.exit(0 if (words and float(words[0].get("start",99)) < 0.5
               and dur>0 and abs(float(words[-1].get("end",0))-dur) <= 1.0) else 1)
PY
      python3 - "$run/05-voice/voice.json" "$(brief_get "$run" length_target_seconds)" <<'PY' || return 1
import json,sys
v=json.load(open(sys.argv[1])); d=float(v.get("duration_s",0)); w=float(v.get("wpm",0))
target=float(sys.argv[2] or 0)
ok = (170 <= w <= 200) and (abs(d-target) <= 0.15*target if target > 0 else d > 0)
sys.exit(0 if ok else 1)
PY
      ;;
    06-pictures)
      total_p=$(python3 -c 'import json,sys;print(len(json.load(open(sys.argv[1]))))' "$run/03-script/scenes.json" 2>/dev/null) || return 1
      [ "${total_p:-0}" -gt 0 ] || return 1
      python3 - "$run/06-pictures/prompts.md" "$total_p" <<'PY' || return 1
import re,sys
text=open(sys.argv[1]).read(); want=int(sys.argv[2])
lines=[l for l in text.splitlines() if re.match(r"^\s*\d+[.)]\s+\S", l)]
sys.exit(0 if len(lines)>=want else 1)
PY
      grep -qE "^RESULT: *pass$" "$run/06-pictures/shots-check.md" || return 1
      ! grep -qiE "^(FLAGGED|FAILED)\b" "$run/06-pictures/shots-check.md" || return 1
      for n_p in $(seq 1 "$total_p"); do
        [ -s "$run/06-pictures/scene_$(printf '%02d' "$n_p").jpg" ] \
          || [ -s "$run/06-pictures/scene_$(printf '%02d' "$n_p").png" ] || return 1
      done ;;
    07-assemble)
      local mp4="$run/07-assemble/out/main.mp4" wh br d target
      d=$(duration_of "$mp4"); [ -n "$d" ] || return 1
      ffprobe -v error -select_streams a -show_entries stream=codec_type -of csv=p=0 "$mp4" 2>/dev/null | grep -q audio || return 1
      [ "$(stat -c%s "$mp4")" -lt 25000000 ] || return 1
      python3 - "$mp4" "$run/07-assemble/out/main-240p.mp4" <<'PY' || return 1
import subprocess,sys
def probe(p, sel):
    return subprocess.run(["ffprobe","-v","error","-select_streams",sel,"-show_entries",
                           "stream=height:format=duration","-of","default=nw=1:nk=1",p],
                          capture_output=True,text=True).stdout.split()
try:
    main=probe(sys.argv[1],"v"); small=probe(sys.argv[2],"v")
    h_small=int(small[0]); d_main=float(main[-1]); d_small=float(small[-1])
except Exception:
    sys.exit(1)
sys.exit(0 if 240 <= h_small <= 480 and abs(d_small-d_main) <= 1.0 else 1)
PY
      wh=$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "$mp4" 2>/dev/null | head -1)
      br=$(brief_get "$run" ratio)
      python3 - "$wh" "${br:-9:16}" <<'PY' || return 1
import sys
w,h=[int(x) for x in sys.argv[1].split(",")[:2]]
frac={"9:16":9/16,"4:5":4/5,"3:4":3/4,"16:9":16/9,"1:1":1.0}.get(sys.argv[2])
sys.exit(0 if frac and abs(w/h-frac)<0.02 else 1)
PY
      target=$(brief_get "$run" length_target_seconds)
      [ "$(printf '%.0f' "${target:-0}")" -gt 0 ] || return 1
      if [ -n "$target" ] && [ "$(printf '%.0f' "${target:-0}")" -gt 0 ]; then
        python3 - "$d" "$target" <<'PY' || return 1
import sys
d,t=float(sys.argv[1]),float(sys.argv[2])
sys.exit(0 if abs(d-t) <= 0.15*t else 1)
PY
      fi ;;
    08-check)
      local film_ratio chk_ratio
      python3 - "$run/08-check/checks.json" "$run/08-check/frames" "$fmt" <<'PY' || return 1
import json,os,sys
d=json.load(open(sys.argv[1])); fdir=sys.argv[2]; fmt=sys.argv[3]
frames=d.get("frames_pulled") or []
if fmt == "short_video":
    if d.get("caption_matches_speech") is not True: sys.exit(1)
elif fmt in ("carousel", "single_card"):
    pass
else:                                  # a text run has no picture; it has a length
    n = d.get("caption_chars_weighted")
    if not isinstance(n, int) or n <= 0: sys.exit(1)
    if fmt == "x_post" and n > 280: sys.exit(1)
    sys.exit(0)
if d.get("frame0_stops_scroll") is not True: sys.exit(1)
if len(frames) < 3: sys.exit(1)
times=d.get("frame_times")
if not isinstance(times,list) or len(times)!=len(frames): sys.exit(1)
paths=[os.path.join(fdir,f) for f in frames]
if not all(os.path.exists(p) for p in paths): sys.exit(1)
import hashlib
if len({hashlib.sha256(open(p,"rb").read()).hexdigest() for p in paths}) < 3: sys.exit(1)
sys.exit(0 if all(isinstance(x,(int,float)) for x in times) else 1)
PY
      if stills_only "$fmt"; then
        python3 - "$run/08-check/checks.json" "$run/06-pictures" "$run/03-script/scenes.json" <<'PY' || return 1
import hashlib,json,os,re,sys
d=json.load(open(sys.argv[1])); base=sys.argv[2]
m=d.get("scene_sha256")
if not isinstance(m,dict) or not m: sys.exit(1)
pics={n for n in os.listdir(base) if re.fullmatch(r"scene_\d{2}\.jpg", n)}
if set(m)!=pics: sys.exit(1)                                  # every picture, no extras
if len(pics)!=len(json.load(open(sys.argv[3]))): sys.exit(1)  # one picture per scene
if len(set(m.values()))!=len(pics): sys.exit(1)                # and no picture used twice
for name,sha in m.items():
    p=os.path.join(base,name)
    if hashlib.sha256(open(p,"rb").read()).hexdigest()!=sha: sys.exit(1)
sys.exit(0)
PY
      fi
      film_ratio=$(brief_get "$run" ratio)
      chk_ratio=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("ratio",""))' "$run/08-check/checks.json" 2>/dev/null)
      [ -z "$film_ratio" ] || [ "$chk_ratio" = "$film_ratio" ] || return 1
      if needs_video "$fmt"; then
        python3 - "$run/08-check/checks.json" "$run/07-assemble/out/main.mp4" "$run/08-check/frames" <<'PY' || return 1
import json, os, subprocess, sys
d = json.load(open(sys.argv[1])); film = sys.argv[2]; fdir = sys.argv[3]
frames = d.get("frames_pulled") or []; times = d.get("frame_times") or []

def grid(path):
    return list(subprocess.run(["ffmpeg","-v","error","-i",path,"-vf","scale=8:8","-f","rawvideo",
                                "-pix_fmt","rgb24","-"], capture_output=True).stdout)

def duration(path):
    out = subprocess.run(["ffprobe","-v","error","-show_entries","format=duration",
                          "-of","default=nk=1:nw=1",path], capture_output=True, text=True).stdout
    return float(out.strip() or 0)

real = duration(film)
if real <= 0: sys.exit(1)
claimed = float(d.get("duration_s", 0))
if not (0 < claimed and abs(claimed-real) <= 1.0): sys.exit(1)
sha = subprocess.run(["sha256sum", film], capture_output=True, text=True).stdout.split()[0]
if d.get("film_sha256") != sha: sys.exit(1)
ts = sorted(float(x) for x in times)
if len(ts) < 3: sys.exit(1)
if not (0 <= ts[0] < 0.34*real): sys.exit(1)
if not (0.34*real <= ts[1] <= 0.66*real): sys.exit(1)
if not (0.66*real < ts[-1] <= real): sys.exit(1)
for name, at in zip(frames, times):
    want = grid(os.path.join(fdir, name))
    got = list(subprocess.run(["ffmpeg","-v","error","-ss",str(at),"-i",film,"-frames:v","1",
                               "-vf","scale=8:8","-f","rawvideo","-pix_fmt","rgb24","-"],
                              capture_output=True).stdout)
    if not want or len(want) != len(got): sys.exit(1)
    mse = sum((a-b)**2 for a, b in zip(want, got)) / len(want)
    if mse > 900: sys.exit(1)
sys.exit(0)
PY
      fi ;;
    09-deliver)
      grep -qE 'https?://' "$run/09-deliver/page-url.txt" 2>/dev/null || return 1
      local page="$run/09-deliver/page/index.html"
      python3 - "$page" "$run/09-deliver/page" <<'PY' || return 1
import glob, os, re, sys
html = open(sys.argv[1], encoding="utf-8", errors="replace").read()
html = re.sub(r"<!--.*?-->", "", html, flags=re.S)          # a link in a comment is not a link
files = [f for f in glob.glob(os.path.join(sys.argv[2], "*"))
         if f.endswith((".mp4", ".zip")) or "/scene_" in f]
for f in files:
    name = re.escape(os.path.basename(f))
    if not re.search(r"<a\b[^>]*href=[\"']" + name + r"[\"']", html):
        sys.exit(1)
PY
      if needs_video "$fmt"; then
        [ "$(sha256sum "$run/09-deliver/page/main.mp4" | cut -d' ' -f1)" = \
          "$(sha256sum "$run/07-assemble/out/main.mp4" | cut -d' ' -f1)" ] || return 1
      fi
      if stills_only "$fmt"; then
        total_p=$(python3 -c 'import json,sys;print(len(json.load(open(sys.argv[1]))))' "$run/03-script/scenes.json" 2>/dev/null) || return 1
        for n_p in $(seq 1 "${total_p:-0}"); do
          local nm a
          nm=$(printf '%02d' "$n_p")
          a=$(sha256sum "$run/09-deliver/page/scene_$nm.jpg" 2>/dev/null | cut -d' ' -f1)
          [ -n "$a" ] || return 1
          [ "$a" = "$(sha256sum "$run/06-pictures/scene_$nm.jpg" 2>/dev/null | cut -d' ' -f1)" ] || return 1
        done
      fi
      case "$fmt" in
        x_post)
          [ "$(weighted_len "$run/09-deliver/caption.md")" -le 280 ] || return 1 ;;
        x_thread)
          python3 - "$run/09-deliver/caption.md" <<'PY' || return 1
import re,sys,unicodedata
t=open(sys.argv[1],encoding="utf-8").read()
posts=[p for p in re.split(r"\n\s*\n", t.strip()) if p.strip()]
if not 3 <= len(posts) <= 15: sys.exit(1)   # a thread is 3+ posts, per platforms/x.md
for p in posts:
    p=re.sub(r'https?://\S+', "x"*23, p)
    n=sum(2 if unicodedata.category(c) in ("So","Sk") else 1 for c in p)
    if n>280: sys.exit(1)
PY
          ;;
      esac ;;
  esac
  return 0
}

usage() { echo "usage: guard.sh next|check|verify <run> [stage] [--no-net]" >&2; exit 2; }

cmd="${1:-}"; run="${2:-}"; want="${3:-}"
[ -n "$cmd" ] && [ -n "$run" ] && [ -f "$run/RECEIPT.md" ] || usage
[ "$(run_format "$run")" = "unknown-format" ] && {
  echo "RESULT: brief.json names a format outside the five documented ones" >&2; exit 2; }

if [ "$cmd" = "next" ]; then
  for s in "${STAGES[@]}"; do done_stage "$run" "$s" || { echo "$s"; exit 0; }; done
  echo "all stages done"; exit 0
fi

if [ "$cmd" = "verify" ]; then
  for s in "${STAGES[@]}"; do
    done_stage "$run" "$s" || { echo "RESULT: $s is not proven — $(required "$s" "$(run_format "$run")")" >&2; exit 1; }
  done
  url=$(grep -oE 'https?://[^ ]+' "$run/09-deliver/page-url.txt" | head -1 | sed 's:/*$::')
  grep -qF "$url" "$run/09-deliver/message.md" 2>/dev/null || {
    echo "RESULT: message.md does not carry $url" >&2; exit 1; }
  pack="$run/09-deliver/page/pack.zip"
  entries=$(unzip -Z1 "$pack" 2>/dev/null)
  for want_in in page/index.html caption.md; do
    printf '%s\n' "$entries" | grep -qx "$want_in" || {
      echo "RESULT: pack.zip does not contain $want_in" >&2; exit 1; }
    packed=$(unzip -p "$pack" "$want_in" 2>/dev/null | sha256sum | cut -d' ' -f1)
    disk=$(sha256sum "$run/09-deliver/$want_in" 2>/dev/null | cut -d' ' -f1)
    [ "$packed" = "$disk" ] || {
      echo "RESULT: $want_in in pack.zip is not the delivered file" >&2; exit 1; }
  done
  if needs_video "$(run_format "$run")"; then
    printf '%s\n' "$entries" | grep -qx "page/main.mp4" || {
      echo "RESULT: pack.zip does not contain page/main.mp4" >&2; exit 1; }
    packed_sha=$(unzip -p "$pack" page/main.mp4 2>/dev/null | sha256sum | cut -d' ' -f1)
    [ "$packed_sha" = "$(sha256sum "$run/07-assemble/out/main.mp4" | cut -d' ' -f1)" ] || {
      echo "RESULT: the film inside pack.zip is not the rendered film" >&2; exit 1; }
  fi
  if stills_only "$(run_format "$run")"; then
    printf '%s\n' "$entries" | grep -qx "page/scene_01.jpg" || {
      echo "RESULT: pack.zip does not contain page/scene_01.jpg" >&2; exit 1; }
    for f in "$run/09-deliver/page"/scene_*.jpg; do
      [ -e "$f" ] || continue
      printf '%s\n' "$entries" | grep -qx "page/$(basename "$f")" || {
        echo "RESULT: pack.zip is missing page/$(basename "$f")" >&2; exit 1; }
    done
    for f in $(printf '%s\n' "$entries" | grep -E "^page/scene_[0-9]+\.jpg$"); do
      packed=$(unzip -p "$pack" "$f" 2>/dev/null | sha256sum | cut -d' ' -f1)
      disk=$(sha256sum "$run/09-deliver/$f" 2>/dev/null | cut -d' ' -f1)
      [ "$packed" = "$disk" ] || { echo "RESULT: $f in pack.zip is not the delivered file" >&2; exit 1; }
    done
  fi
  if [ "${3:-}" != "--no-net" ]; then
    urls="$url $url/pack.zip"
    needs_video "$(run_format "$run")" && urls="$urls $url/main.mp4"
    stills_only "$(run_format "$run")" && urls="$urls $url/scene_01.jpg"
    for u in $urls; do
      code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$u" 2>/dev/null)
      [ "$code" = "200" ] || { echo "RESULT: $u returned $code, not 200" >&2; exit 1; }
    done
    echo "RESULT: run verified — every stage proven, page and files return 200"
  else
    echo "RESULT: run verified — every stage proven (network checks skipped with --no-net)"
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
