# 00-brief — what this piece must do

## READS
`CONTEXT.md` · `platforms/<account>.md` · `learning/rules.md`
`brief.example.json` (the shape)

## DO
1. `run.sh` already wrote account, format, ratio, platform and the idea into `brief.json`, and
   left `pillar` blank on purpose. Use what is there; do not re-ask.
2. Write the idea **in his words** into `idea`. Never improve it at this stage.
3. Name the promise: one sentence a viewer would repeat to a friend.
4. Name the format, ratio and platform from `platforms/`; do not invent a ratio.
5. Pick the pillar from `platforms/<account>.md` and say which one you picked and why, in one line.
   If the idea itself is missing, propose three angles and stop for his pick.

## WRITES
`runs/<id>/00-brief/brief.json` — shape from `brief.example.json`.

## DONE WHEN
- [ ] every field filled (no `TODO`, no empty string)
- [ ] `promise` is one sentence and mentions no product
- [ ] `pillar` is one of the pillars listed in `platforms/<account>.md`

## RECEIPT
`00-brief | done | runs/<id>/00-brief/brief.json | <date>` — the gate refuses every later stage until this
line exists, and `run.sh` only writes the `started` line.

## NEXT
`01-search/GUIDE.md`

## Skills
`content-playbook` (workbook) · the platform skill for the target (`tiktok-post-writer`,
`x-post-writer`, `ig-carousel`) — load it now, not at render time.
