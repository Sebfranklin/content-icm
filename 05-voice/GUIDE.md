# 05-voice — narration and the word timings everything downstream needs

## READS
`runs/<id>/03-script/script-direct.txt` · `CONTEXT.md`

## DO
1. One command does the whole stage — speech, mp3, and the word timings the captions and
   the scene cuts are built from:
   `python3 hooks/voice.py runs/<id>`  (add `--speed 1.05` only if the pace note asks for it)
2. Read the printed wpm. Between 170 and 200 is the standing target; the script prints the exact
   `--speed` to re-run with, so use that number rather than guessing.
3. Only if the voice changed, re-run it. Captions and cuts are rebuilt from the timings, never patched.
4. A different voice only when he asked for one.

## WRITES
`runs/<id>/05-voice/audio/vo-final.mp3` · `audio/stt-words.json` · `voice.json`
(from `voice.example.json`; the helper fills it)

## DONE WHEN
- [ ] duration within 10% of `length_target_seconds`
- [ ] `wpm` printed and between 170 and 200, or the suggested re-run was done
- [ ] `stt-words.json` covers every spoken word, first word starting near 0

## NEXT
`06-pictures/GUIDE.md`

## Skills
`content-playbook` ticket 07 (the method; this repo carries the command).
