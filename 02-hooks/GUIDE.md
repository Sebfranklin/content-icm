# 02-hooks — three openers, one chosen

## READS
`runs/<id>/01-search/facts.json` · `library/hooks-log.md` (read past hooks here)
`hooks.example.json`

## DO
1. Load `viral-hooks` and `anti-ai-writing`. Write three openers that each use a different formula.
2. Every hook must contain a real thing from `facts.json` or a real scene, never a generic claim.
3. Check all three against `library/hooks-log.md` — a hook within one word of a past one is a
   duplicate; replace it, do not reword it.
4. Show the three in chat with one line each: the promise, and what the viewer feels.
5. Pick one yourself, set `chosen` to its number and `chosen_by: "agent"`, with one line of why. If he gives his own
   line at any point, it replaces yours and `chosen_by` becomes `"owner"`. Never wait for him.

## WRITES
`runs/<id>/02-hooks/hooks.json` — `{hooks: [three], chosen: 1-3, chosen_by: "agent"|"owner"}`.
Append the chosen hook to `library/hooks-log.md` with the run id.

## DONE WHEN
- [ ] three hooks, three different formulas, none repeating a logged one
- [ ] `chosen` is filled and `chosen_by` says who chose
- [ ] the chosen line reads as a sentence a person would say out loud

## NEXT
`03-script/GUIDE.md`

## Skills
`viral-hooks` (formulas) · `anti-ai-writing` · `dumbify` if the topic is taught.
