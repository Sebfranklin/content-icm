# 01-search — four searches before a single line is written

## READS
`runs/<id>/00-brief/brief.json` · `library/hooks-log.md` · `library/topics-log.md`
`library/keywords-log.md` · `facts.example.json`

## DO
1. **Duplicate check first.** Search `library/topics-log.md` and `library/hooks-log.md` for this
   idea. A hit means say so and stop — he decides whether it is a repeat.
2. **What people search.** Real query phrasing, not invented keywords. `monid run -p tinyfish -e /free/search -i '{"queryParams":{"query":"<the queries>"}}'` for the web; `-p sft -e /free/tiktok/search` and `/free/x/search` for social.
3. **What already worked.** Top posts in this niche, last 3 months, sorted by likes; note the
   promise each one made. This is evidence, not inspiration.
4. **Facts with numbers.** Prefer a stat, a named study, a before/after. Snippet is a lead —
   open the page before quoting it.
5. Log the query strings you used in `library/keywords-log.md`, newest first.

## WRITES
`runs/<id>/01-search/facts.json` — the shape of `facts.example.json`, `opened: true` included, 3 to 8 rows, every URL fetched.

## DONE WHEN
- [ ] duplicate check written down (hit or clean)
- [ ] at least 3 sources, each with a URL that was actually fetched
- [ ] at least one number, named study or concrete time/cost change
- [ ] every row has `"opened": true` and you did open it
- [ ] every claim in `facts.json` is quoted, not paraphrased into something stronger

## NEXT
`02-hooks/GUIDE.md`

## Skills
`content-playbook` tickets 01 · `monid` for the searches · `find-existing` only if the topic
itself is "does this exist".
