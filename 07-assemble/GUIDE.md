# 07-assemble — captions, cuts, render

## READS
`runs/<id>/03-script/scenes.json` · `runs/<id>/05-voice/` · `runs/<id>/06-pictures/`
`runs/<id>/04-text-check/verdict.json` · `CONTEXT.md`

## DO
0. Video formats only (`short_video`). For a stills deck, write `07-assemble | skipped | stills format`
   into the receipt and go to `NEXT`; the slides are the deliverable.
1. Refuse to start with `hooks/guard.sh check runs/<id> 07-assemble`; exit 1 means an earlier
   stage is unproven. Say which one and stop.
2. **Motion and transitions are not optional.** Every scene gets a slow push or pull, cuts are
   0.45 s crossfades, and the voice sits over a licensed bed: no bed means the stage is unfinished.
   `python3 hooks/render.py runs/<id> --music runs/<id>/05-voice/audio/music/bed.mp3`
   (SFX cues, if the run recorded any, are read from `runs/<id>/07-assemble/sfx-cues.json`.)
2b. The old command, for reference: stills cut to their own measured time, captions burned from
   `stt-words.json` as a rolling karaoke line, voice laid under:
   `python3 hooks/render.py runs/<id>`  (add `--hevc` when the file must ship under 25 MB)
3. It writes the slow push-in itself, so a still frame never reads as a dead slide. If a scene
   needs a real camera move or a second layer, that is a `cinetic` job, not this one.
4. Sound beyond the voice is on demand: `on-demand/music/GUIDE.md` mixes a licensed bed in after
   the render. The renderer ships voice-only, and says so.
5. Check the file: `ffprobe -v error -show_entries format=duration:stream=width,height,codec_name runs/<id>/07-assemble/out/main.mp4`

## WRITES
`runs/<id>/07-assemble/out/main.mp4` · `main-240p.mp4` · `captions.ass`

## DONE WHEN
- [ ] `ffprobe` shows the ratio from `brief.json`, a video stream and an audio stream
- [ ] three frames a second apart have different md5s (motion or transitions really happened)
- [ ] `LICENCE.txt` names the bed and any SFX, and mean volume sits near -16 dB
- [ ] main file under 25 MB, 240p copy exists
- [ ] captions are burned from `stt-words.json` (code check: the .ass file has one
  dialogue line per spoken chunk)
- [ ] the film carries an audio stream, its ratio matches `brief.json`, and `main-240p.mp4` is
  240-480 px tall and the same length as the film

## NEXT
`08-check/GUIDE.md`

## Skills
`content-playbook` tickets 08–10 · `cinetic` only for a real motion piece.
