# on-demand · music — a licensed bed, chosen per project

## READS
`runs/<id>/07-assemble/out/main.mp4` · `runs/<id>/05-voice/audio/stt-words.json`

## DO
1. Pick a track from a free library that grants the use, per project — never one fixed track.
2. Save it into `runs/<id>/07-assemble/audio/music/` with `LICENCE.txt` naming source URL, licence
   and date.
3. Derive cue times from the final word timings; mix with `ffmpeg -filter_complex` amix at a level
   well under the voice, then re-encode the same filename.
4. Listen-check nothing; measure the levels, and say the mix was not auditioned by ear if it wasn't.

## WRITES
`runs/<id>/07-assemble/audio/music/<track>` · `LICENCE.txt` · `mix-report.json`

## DONE WHEN
- [ ] licence record beside the file
- [ ] mix measured, voice dominant, duration unchanged
- [ ] no sound redistributed on its own

## NEXT
back to `08-check`.
