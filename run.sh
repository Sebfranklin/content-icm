#!/usr/bin/env bash
# run.sh — start one content run and say which folder to open first
# usage: ./run.sh "the idea in his words" [account] [format]
# exits: 0 started · 2 no idea given · 3 a near-identical run already exists
set -u
cd "$(dirname "$0")" || exit 4

idea="${1:-}"
account="${2:-personal}"
format="${3:-short_video}"

case "$format" in short_video|carousel|single_card|x_post|x_thread) ;; *)
  echo "unknown format: $format (short_video|carousel|single_card|x_post|x_thread)" >&2; exit 2 ;; esac

if [ -z "$idea" ]; then
  echo "usage: ./run.sh \"the idea\" [personal|trixel] [single_card|carousel|short_video|x_post|x_thread]" >&2
  exit 2
fi

slug=$(printf '%s' "$idea" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | cut -c1-40 | sed 's/-$//')
stamp=$(date +%Y%m%d-%H%M%S)
tag=$(printf '%s' "$idea" | sha256sum | cut -c1-6)
id="$stamp-$slug-$tag"
if [ -e "runs/$id" ]; then
  echo "RESULT: run not started — $id already exists" >&2
  exit 3
fi

# duplicate guard: the same idea text (not the slug) inside 120 days is a refusal
cutoff=$(date -d '120 days ago' +%Y%m%d)
hits=""
for b in runs/*/00-brief/brief.json; do
  [ -f "$b" ] || continue
  d=$(dirname "$(dirname "$b")")
  rd=$(basename "$d" | cut -c1-8)
  case "$rd" in
    [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) [ "$rd" -ge "$cutoff" ] || continue ;;
    *) : ;;   # not a dated folder: treat it as a candidate rather than skipping it
  esac
  same=$(python3 -c 'import json,re,sys;t=json.load(open(sys.argv[1])).get("idea","");import string;print(re.sub(r"\s+"," ",t).strip().rstrip(string.punctuation+" ").casefold())' "$b" 2>/dev/null)
  want=$(printf '%s' "$idea" | tr -s '[:space:]' ' ' | sed 's/^[[:space:]]*//;s/[[:space:][:punct:]]*$//' | tr '[:upper:]' '[:lower:]')
  [ "$same" = "$want" ] && hits="$hits$d"$'\n'
done
if [ -n "$hits" ]; then
  echo "RESULT: run not started — an earlier run has the same idea:" >&2
  printf '%s' "$hits" | sed 's/^/  /' >&2
  exit 3
fi

mkdir -p "runs/$id/"{00-brief,01-search,02-hooks,03-script,04-text-check,05-voice,06-pictures,07-assemble,08-check,09-deliver}
cp 00-brief/brief.example.json "runs/$id/00-brief/brief.json"

python3 - "$id" "$account" "$format" "$idea" <<'PY'
import json, sys, pathlib
rid, account, fmt, idea = sys.argv[1:5]
p = pathlib.Path("runs")/rid/"00-brief"/"brief.json"
b = json.loads(p.read_text())
# nothing is inherited from the template except shape: pillar, ratio and platform
# follow this run's account and format, and the pillar stays blank for the agent to pick.
ratio = {"short_video": "9:16", "carousel": "4:5", "single_card": "4:5",
         "x_post": "16:9", "x_thread": "16:9"}.get(fmt, "9:16")
plat = {"x_post": ["x"], "x_thread": ["x"]}.get(fmt, ["tiktok", "instagram"])
b.update(run=rid, account=account, format=fmt, idea=idea, pillar="", ratio=ratio,
         platform=plat, promise="", audience="", must_say=[], must_not=[],
         length_target_seconds={"short_video": 75, "carousel": 0, "single_card": 0,
                                "x_post": 0, "x_thread": 0}.get(fmt, 75))
# words, not seconds, are the real target for text formats: carousel 120-300,
# x_post 280 characters, x_thread 6-10 posts. short_video keeps its seconds.
p.write_text(json.dumps(b, indent=2) + "\n")
PY

printf '%s | started | %s | %s\n' "$id" "$account" "$format" > "runs/$id/RECEIPT.md"
printf '# receipt — %s\n\nstage | state | artefact | date\n---|---|---|---\n' "$id" >> "runs/$id/RECEIPT.md"
echo "RESULT: run $id created"
echo "next: open 00-brief/GUIDE.md and fill runs/$id/00-brief/brief.json"
