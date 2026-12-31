#!/usr/bin/env bash
# lint.sh — does the folder structure still hold together?
# usage: hooks/lint.sh      exits 1 on a missing guide, heading, example, broken NEXT or a
#                           stage path that is not written from the run folder
cd "$(dirname "$0")/.." || exit 4
fail=0

STAGES="00-brief 01-search 02-hooks 03-script 04-text-check 05-voice 06-pictures 07-assemble 08-check 09-deliver"
for s in $STAGES; do
  [ -f "$s/GUIDE.md" ] || { echo "$s/GUIDE.md is missing from a stage folder"; fail=1; }
done
GUIDES=$(ls */GUIDE.md on-demand/*/GUIDE.md 2>/dev/null)
for g in $GUIDES; do
  for h in "## READS" "## DO" "## WRITES" "## DONE WHEN" "## NEXT"; do
    grep -q "^$h" "$g" || { echo "$g: missing $h"; fail=1; }
  done
  # NEXT must name a guide that exists (or say none / back to a stage)
  nx=$(grep -A1 "^## NEXT" "$g" | grep -oE '[0-9]{2}-[a-z-]+/GUIDE\.md' | head -1)
  if [ -n "$nx" ] && [ ! -f "$nx" ]; then echo "$g: NEXT points at missing $nx"; fail=1; fi
  # no ../ paths anywhere
  grep -q '\.\./' "$g" && { echo "$g: uses ../ instead of repo-root paths"; fail=1; }
  # a stage path inside READS must be written from the run folder
  for p in $(cat "$g" \
             | grep -oE '(runs/<id>/)?[0-9]{2}-[a-z-]+/[A-Za-z0-9_.<>-]+' \
             | grep -vE '^(runs/<id>/)?[0-9]{2}-[a-z-]+/GUIDE\.md$' \
             | grep -v '^runs/' | sort -u); do
    echo "$g: names $p without the runs/<id>/ prefix"; fail=1
  done
done

# the guides a stage sends the agent into must exist
for h in $(grep -ohE 'hooks/[a-z]+\.(sh|py)' */GUIDE.md on-demand/*/GUIDE.md AGENT.md | sort -u); do
  [ -f "$h" ] || { echo "a guide names $h, which does not exist"; fail=1; }
done

# every example file a guide names must exist
for e in $(grep -ohE '[a-z0-9-]+\.example\.[a-z]+' */GUIDE.md on-demand/*/GUIDE.md | sort -u); do
  ls */"$e" >/dev/null 2>&1 || { echo "a guide names $e, which does not exist"; fail=1; }
done

# every shipped example must be valid JSON
for x in */*.example.json; do
  [ -e "$x" ] || continue
  python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$x" 2>/dev/null || { echo "$x is not valid JSON"; fail=1; }
done

grep -q "hooks/guard.sh" AGENT.md || { echo "AGENT.md never tells the agent to run the gate"; fail=1; }
[ -f 04-text-check/verdict.json ] && { echo "a passed verdict is shipped; the door starts open"; fail=1; }

echo "RESULT: lint fail=$fail"
exit $((fail > 0))
