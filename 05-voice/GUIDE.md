# 05-voice — narration and the word timings everything downstream needs

## READS
`runs/<id>/03-script/script-direct.txt` · `CONTEXT.md`

## DO
0. Video formats only (`short_video`). For a carousel, single card, X post or thread, write
   `05-voice | skipped | text format | <date>` into the receipt and go to `NEXT`.
1. One command does the whole stage — speech, mp3, and the word timings the captions and the
   scene cuts are built from:
   `python3 hooks/voice.py runs/<id>`  (add `--speed 1.05` only if the pace note asks for it)
   This spends two paid API calls (one TTS, one STT). That cost is **pre-approved for every run**
   by `CONTEXT.md`; do not stop to ask, do record it in `voice.json`.
2. Read the printed wpm. Between 170 and 200 is the standing target; the script prints the exact
   `--speed` to re-run with, so use that number rather than guessing.
3. Only if the voice changed, re-run it. Captions and cuts are rebuilt from the timings, never patched.
4. A different voice only when he asked for one.

## WRITES
`runs/<id>/05-voice/audio/vo-final.mp3` · `audio/stt-words.json` · `runs/<id>/05-voice/voice.json`
(shape from `voice.example.json`; the helper fills it)

## DONE WHEN
- [ ] duration within 15% of `length_target_seconds`
- [ ] `wpm` printed and between 170 and 200, or the suggested re-run was done
- [ ] `stt-words.json` covers every spoken word, first word starting near 0
- [ ] `voice.json` records `speed_factor`, and says the two paid calls were made
- [ ] the mp3 is real (>1 KB), the first word starts under 0.5 s and the last ends within 1 s of
  the voice duration

## NEXT
`06-pictures/GUIDE.md`

## Skills
`content-playbook` ticket 07 (the method; this repo carries the command).
