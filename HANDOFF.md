# HANDOFF — where the critic loop stands

Written so a compacted or restarted session loses nothing. Updated after every round.

## What this repo is

`/data/home/content-icm`: content work as numbered folders. Each stage has a one-page `GUIDE.md`
(READS / DO / WRITES / DONE WHEN / NEXT) and a JSON example. `hooks/guard.sh` proves stage order;
`hooks/verify` proves a finished run; `hooks/lint.sh` proves the structure; `hooks/bench.py` times
each stage. `AGENT.md` is the only file a fresh agent must read whole.

Repo: https://github.com/Sebfranklin/content-icm (branch `main`, pushed after every round).

## The loop Franklin asked for

A critic agent (same model, `openhands/deepseek-v4.1-flash`, thought_level high) reviews the repo
cold, returns findings plus a literal `PASS` / `NOT PASS` line. Every finding is fixed and probed,
then the next round runs. The video is built only after `PASS`.

Delegation pattern: `ELECTRON_RUN_AS_NODE=1 "$T3_ACP_MCP_NODE" acp-mcp-call delegate_task <json>`
with `mode: async`; the brief lives in `/tmp/delegate<n>.json`.

## Rounds

| round | verdict | headline |
|---|---|---|
| 1–2 | NOT PASS | ownerless stalls, wrong relative paths, files written where nothing reads |
| 3–5 | NOT PASS | stages named no runnable command; gate checked existence only |
| 6–8 | NOT PASS | verify only knew video; placeholders passed as proof |
| 9–12 | NOT PASS | the film checked was not the film delivered |
| 13–16 | NOT PASS | stills had no identity checks; pillar and thread rules wrong |
| 17 | NOT PASS → fixed in 49b7e1a | pack held a different page; stills checks unbound; dedupe too literal |
| 18 | NOT PASS → fixed in 99079c5 | partial scene hash map, fuzzy shots-check, frames from anywhere, dedupe punctuation |
| 19 | NOT PASS → fixed in bfcdd30 | shots-check undefined, frames taken on trust, duplicate slides |
| 20 | running | shots-check shape, FLAGGED rule, frame re-extraction, distinct slides |

## Standing probes (all must hold after any change)

- a complete `short_video` run built only from the guides verifies clean (`--no-net`)
- each break blocks at its own stage: zeroed checks (08), linkless page (09), landscape film (07),
  empty claims (03), swapped page MP4 (09), comment-only link (09), 9 s film against a 75 s
  brief (05)
- same idea twice → exit 3; different tail → starts; two same-prefix ideas → two runs
- `pricing` blocks, the five real pillars pass
- honest carousel verifies; pack missing a slide blocks; 64×64 240p blocks; `stt-words.json` `[]`
  blocks at 05
- `hooks/lint.sh` → `RESULT: lint fail=0`

## After PASS

1. Hand `/tmp/video-brief.md` (the raw porn-addiction concept, verbatim) to a fresh child with the
   repo path only — no hints, no old runs. It must build the video from the prompt alone.
2. `TEST.md` records where it stalls; fix the guide, not the child.
3. Telegram Franklin when the video is delivered:
   `python3 -c "import sys;sys.path.insert(0,'/data/home/content-studio/scripts');import bot_lib;bot_lib.send_msg('...')"`

## One critic, text only

There is exactly one critic, and it reads **text**: scripts, captions, posts, guides, plans. It does
not review code, films, images or renders, and no second critic is ever spawned for those. The
twenty repo rounds this file used to describe were that mistake; the repo is checked by `lint.sh`
and by the builder, not by a critic.

## Fifteen minutes, watched

A film run gets **15 minutes hard**. The orchestrator checks the child every 2-3 minutes
(`task_status` plus the run folder: new files, receipt growth, bench lines) and at 15 minutes stops
it to report state. A child that is quiet for 4 minutes while holding no lock is a stall, not work.

## One child at a time

Franklin, 2026-12-31: "fewer per time is better". Three concurrent children hit
provider auth failures (`Failed to resolve API key for provider openhands`) and
none of them finished. Run content builds **serially**: one child, wait for its
wake, verify, then launch the next. Two only if the work is genuinely independent
and cheap (a read-only critic).

## Context discipline

- `~/.pi/agent/settings.json` has `compaction.enabled: true`, reserve 24000, keepRecent 24000; the
  cost notice is on, so a compaction is visible rather than silent.
- This file, `TEST.md` and `learning/corrections.md` are the durable state. The conversation is
  disposable; nothing needed to continue lives only in it.
