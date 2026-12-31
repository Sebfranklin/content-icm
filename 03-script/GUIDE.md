# 03-script — the spoken script and the scenes

## READS
`02-hooks/hooks.json` (`chosen`) · `01-search/facts.json` · `learning/rules.md`
`learning/voice.md` · `script.example.md` · `scenes.example.json`

## DO
1. Load `storytelling`. Write the script as one connected flow: hook, turn, proof, close.
   Target from `brief.length_target_seconds`; read it aloud at 170–200 wpm to check.
2. Every number and every historical or biblical claim comes from `facts.json`, cited in
   `claims[]`. A claim with no source is cut, not softened.
3. Write `scenes.json` yourself: one short spoken idea per picture, about 1.5 s per cut.
   Cut on meaning; never equal timers.
4. On demand only — if `brief.must_say` asks for it, open `on-demand/real-story/GUIDE.md` and
   add the named person and their source as the spine.
5. Show the script in chat, plain, with the beat sheet under it.

## WRITES
`runs/<id>/03-script/script.md` · `script-direct.txt` (the spoken text only, no headings —
05-voice reads it) · `scenes.json` · `claims.json`

## DONE WHEN
- [ ] reads aloud in the target time at a natural pace
- [ ] every claim row has a URL that exists in `01-search/facts.json`
- [ ] scenes cover every spoken line, in order, no line with two pictures and no picture twice
- [ ] `script-direct.txt` holds the spoken words only, so TTS never reads a heading aloud
- [ ] complete sentences; nothing that sounds like an ad

## NEXT
`04-text-check/GUIDE.md`

## Skills
`storytelling` · `anti-ai-writing` · `ig-human` · platform skill for length rules.
