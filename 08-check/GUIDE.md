# 08-check — the proof, before he sees it

## READS
`runs/<id>/07-assemble/out/` for a video, `runs/<id>/06-pictures/` for a carousel or single card ·
`09-deliver/GUIDE.md` (what will be promised) · `checks.example.json`

## DO
0. Text formats (`x_post`, `x_thread`) and any format with no rendered picture: write
   `08-check | skipped | <format>` into the receipt, note the caption/character count in
   `checks.json`, and go to `NEXT`.
1. Pull frames from `runs/<id>/07-assemble/out/` for a video, or `runs/<id>/06-pictures/` for a
   stills deck. (start, one mid scene, end) and confirm the caption is not clipped by a safe
   zone and the picture is not black or stretched.
2. Confirm the first 1.5 s would stop a scroll, and that frame 0 is not a title card.
3. Confirm the caption text matches the spoken words; a mismatch is a re-cut, not a note.
4. Write `checks.json` with the measured numbers, not adjectives: sizes, seconds, wpm, ratio.

## WRITES
`runs/<id>/08-check/frames/frame-00.jpg`, `frame-mid.jpg`, `frame-end.jpg` · `checks.json`
(the three names the gate looks for). A text format writes `checks.json` with its weighted
character count and no frames.

## DONE WHEN
- [ ] every row in `checks.json` is a number or a yes/no with the file it came from
- [ ] `film_sha256` is the film you actually looked at, so a re-render invalidates this stage
- [ ] `frame_times` records when each frame was pulled: one from the start third, one from the
  middle, one from the end third
- [ ] the three frames are three different images, and each one is really what the film shows at
  its recorded second
- [ ] `scene_sha256` covers every `runs/<id>/06-pictures/scene_NN.jpg` and no two hashes are equal
- [ ] no check was written from assumption
- [ ] if anything failed, the stage that produced it is fixed and `08-check` re-run

## NEXT
`09-deliver/GUIDE.md`

## Says plainly
If you did not look at the frames, write "not visually checked" — never imply you did.
