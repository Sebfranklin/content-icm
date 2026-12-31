# 05-voice — the narration

## READS
`03-script/script.md` (`spoken` block) · `CONTEXT.md`

## DO
1. Voice: `python3 /data/home/content-studio/scripts/tts.py --text script-direct.txt --voice aai-irwin --out vo-raw.wav`,
   then `ffmpeg -i vo-raw.wav vo-final.mp3`. Never a different voice unless he asked.
2. Keep the `spoken` version for TTS (capitals and punctuation are the direction); the display
   version stays normal case.
3. Measure the pace. If it is under 170 wpm, speed it with `ffmpeg atempo` and re-measure; write
   the wpm into `voice.json`.
4. Word timings: Cactus Whistle local STT into `audio/stt-words.json`. These feed captions and
   scene cuts — if the voice changes, both are rebuilt, never patched.

## WRITES
`runs/<id>/05-voice/audio/vo-final.mp3` · `stt-words.json` · `voice.json` (wpm, voice id, date)

## DONE WHEN
- [ ] duration within 10% of `length_target_seconds`
- [ ] `wpm` recorded and between 170 and 200
- [ ] `stt-words.json` covers every spoken word, first word at 0.0

## NEXT
`06-pictures/GUIDE.md`

## Skills
`content-playbook` ticket 07.
