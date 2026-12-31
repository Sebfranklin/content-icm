# 03-script — the spoken script and the scenes

## READS
`runs/<id>/02-hooks/hooks.json` (`chosen`) · `runs/<id>/01-search/facts.json` · `learning/rules.md`
`learning/voice.md` · `script.example.md` · `scenes.example.json`

## DO
1. Load `storytelling`. Write the script as one connected flow: hook, turn, proof, close.
   Video: target from `brief.length_target_seconds`, read aloud at 170–200 wpm to check.
   Text formats: length from `platforms/<platform>.md` (280 characters for a post, 6–10 posts for a thread).
2. Every number and every historical or biblical claim comes from `facts.json`, cited in
   `claims[]`. A claim with no source is cut, not softened.
3. Write `scenes.json` yourself: one short spoken idea per picture, and **two or three cuts per
   picture** (wide, push, detail) so a 75 s film lands 40-60 cuts. Cut on meaning; never equal
   timers.
3b. **Give every cut an overlay where the beat earns one.** On-screen type is part of the direction,
   not a caption: size follows emotion (a whisper is `small`, a verdict is `hero`), colour follows
   feeling (`cold` for dread, `ember` for conviction, `blood` for the hard line), and the place
   follows the picture — type never sits on a face or in the middle of the subject. Not every cut:
   roughly one in three, on the words that carry the turn.
4. On demand only — if `brief.must_say` asks for it, open `on-demand/real-story/GUIDE.md` and
   add the named person and their source as the spine.
5. Show the script in chat, plain, with the beat sheet under it.

If one spoken sentence rests on two sources, write one `claims.json` row per source and keep the
same `claim` text in both; never invent a single URL for a claim two pages support.

## WRITES
`runs/<id>/03-script/script.md` · `runs/<id>/03-script/script-direct.txt` (spoken text only, no
headings — 05-voice reads it) · `runs/<id>/03-script/scenes.json` · `runs/<id>/03-script/claims.json`
(shape from `claims.example.json`)

## DONE WHEN
- [ ] video formats: reads aloud within 15% of `length_target_seconds`; text formats: length per
  `platforms/<platform>.md` (280 characters for a post, 6-10 posts for a thread)
- [ ] every claim row has a URL that exists in `runs/<id>/01-search/facts.json`
- [ ] scenes cover every spoken line, in order, no line with two pictures and no picture twice
- [ ] `script-direct.txt` holds the spoken words only, so TTS never reads a heading aloud
- [ ] complete sentences; nothing that sounds like an ad

## NEXT
`04-text-check/GUIDE.md`

## Skills
`storytelling` · `anti-ai-writing` · `ig-human` · platform skill for length rules.
