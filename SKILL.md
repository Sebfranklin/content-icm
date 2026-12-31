---
name: content-icm
description: Use when making social content through the folder-driven studio at /data/home/content-icm — one folder per stage with its own short guide and JSON shape, instead of the script-driven content-studio pipeline.
---

# content-icm

The instructions are **in the repo**, not in this skill. That is the point: a fresh agent reads
`AGENT.md` and follows `NEXT`, and the same path works for a human.

## Do this

1. `cd /data/home/content-icm` and read `AGENT.md` whole. Nothing else yet.
2. `./run.sh "<the idea>"` to open a run.
3. Open the first folder's `GUIDE.md`; work only that stage; write its receipt.
4. Follow `NEXT` until `09-deliver`, then hand over the page and the message.

## Do not

- Do not re-derive the rules here. If a rule is missing, it is missing from the repo — add it
  there, in the folder it applies to, and log it in `learning/corrections.md`.
- Do not fall back to `scripts/studio.py`. That pipeline is the thing this replaces.
