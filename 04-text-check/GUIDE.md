# 04-text-check — the gate before any pixel exists

## READS
`runs/<id>/03-script/script.md` · `runs/<id>/03-script/claims.json` · `runs/<id>/01-search/facts.json`
`platforms/<platform>.md` (has the platform's own checker)

## DO
1. **Critic pass.** Read the script as a stranger with a short attention span: where would you
   leave? Write the three weakest lines and the fix for each.
2. **Fact pass.** For every row in `claims.json`, open the source and confirm the script says
   what the source says — not more. Overclaims get rewritten to the source's own words.
3. **Platform pass.** Run the platform's own checker skill; paste its verdict, not a summary.
4. Fix, then re-run the three passes. A pass that was never re-run after a fix did not happen.

## WRITES
`runs/<id>/04-text-check/critic.md` · `factcheck.md` · `verdict.json` (shape: `verdict.example.json`)

## DONE WHEN
- [ ] `verdict.json` says `"script": "pass"` and names each pass
- [ ] every claim has a verdict row: `matches` or `cut`
- [ ] no line in the script was changed after the last check

## NEXT
`05-voice/GUIDE.md`

## Blocked here?
Nothing downstream runs. `07-assemble` refuses without `runs/<id>/04-text-check/verdict.json`;
the repo ships only `verdict.example.json`, so the door starts shut.
