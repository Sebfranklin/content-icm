# 07-assemble — captions, cuts, sound, render

## READS
`03-script/` · `05-voice/` · `06-pictures/` · `runs/<id>/04-text-check/verdict.json` · `CONTEXT.md`

## DO
1. Refuse to start if `runs/<id>/04-text-check/verdict.json` is missing or not `pass`. Say so and stop.
2. Captions from `stt-words.json`: karaoke word highlight, timings from the STT, never chunked by script.
3. Scene cuts on the spoken phrase timestamp, crossfade accounted for.
4. Sound: honour G-SOUND — a music/SFX file with a licence record in `audio/music` or `audio/sfx`,
   `LICENCE.txt` beside it, cues derived from the final timings. Voice-only only if he said so.
5. Render, then encode HEVC under 25 MB; H.264 fallback plus a 240p viewing copy.

## WRITES
`runs/<id>/07-assemble/out/main.mp4` · `index.html` · `audio/` (mix + licence records)

## DONE WHEN
- [ ] `ffprobe` confirms duration, ratio and both audio channels
- [ ] main file under 25 MB, fallback plays
- [ ] every sound file has its licence line
- [ ] 240p copy exists

## NEXT
`08-check/GUIDE.md`

## Skills
`content-playbook` tickets 08–10 · `cinetic` only if a motion piece, not a talking edit.
