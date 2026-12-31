#!/usr/bin/env bash
# lint.sh — does the folder structure still hold together?
# usage: hooks/lint.sh      exits 1 on any missing guide, heading, example or broken NEXT
cd "$(dirname "$0")/.." || exit 4
fail=0
for d in 0*/; do
  s=${d%/}; g="$s/GUIDE.md"
  [ -f "$g" ] || { echo "missing $g"; fail=1; continue; }
  for h in "## READS" "## DO" "## WRITES" "## DONE WHEN" "## NEXT"; do
    grep -q "^$h" "$g" || { echo "$g: missing $h"; fail=1; }
  done
  nx=$(grep -A1 "^## NEXT" "$g" | grep -oE '[0-9]{2}-[a-z-]+/GUIDE\.md' | head -1)
  if [ -n "$nx" ] && [ ! -f "$nx" ]; then echo "$g: NEXT points at missing $nx"; fail=1; fi
  grep -q '\.\./' "$g" && { echo "$g: uses ../ instead of repo-root paths"; fail=1; }
done
grep -q "hooks/guard.sh" AGENT.md || { echo "AGENT.md never tells the agent to run the gate"; fail=1; }
for h in $(grep -ohE "hooks/[a-z]+\.(sh|py)" */GUIDE.md AGENT.md | sort -u); do
  [ -f "$h" ] || { echo "a guide names $h, which does not exist"; fail=1; }
done
for x in $(ls */*.example.json 2>/dev/null); do
  [ -e "$x" ] || continue
  python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$x" 2>/dev/null || { echo "$x is not valid JSON"; fail=1; }
done
[ -f 04-text-check/verdict.json ] && { echo "a passed verdict is shipped; the door starts open"; fail=1; }
echo "RESULT: lint fail=$fail"
exit $((fail > 0))
