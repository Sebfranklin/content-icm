# 08-check — the proof, before he sees it

## READS
`runs/<id>/07-assemble/out/` for a video, `runs/<id>/06-pictures/` for a carousel or single card ·
`09-deliver/GUIDE.md` (what will be promised) · `checks.example.json`

## DO
0. Text formats (`x_post`, `x_thread`): write `08-check | skipped | <format>` into the receipt, note
   the weighted character count in `checks.json`, and go to `NEXT`.
1. **Code checks only. Do not open a picture or watch the film.**
   `ffprobe` the film for duration, ratio, audio stream and size; `sha256sum` the film and every
   picture; count the words in `stt-words.json` against the script.
2. Write `checks.json` with those measured numbers, not adjectives: seconds, pixels, bytes,
   hashes, counts.
3. If a number is outside its budget, fix the stage that produced it and re-run this one. A file
   is never judged by looking at it.

## WRITES
`runs/<id>/08-check/checks.json` (shape: `checks.example.json`), with `film_sha256`,
`scene_sha256`, `duration_s`, `ratio`, `wpm`, `words`, `main_mb`.

## DONE WHEN
- [ ] every row in `checks.json` is a number or a hash, and the command that produced it is named
- [ ] duration, ratio, audio stream and size all measured with ffprobe
- [ ] `film_sha256` matches the film on disk, and `scene_sha256` covers every picture
- [ ] `08-check | skipped` only for `x_post` / `x_thread`

## NEXT
`09-deliver/GUIDE.md`

## Says plainly
Nothing here is judged by eye. If a check could only be made by looking, say so in `not_checked`
and let the owner decide — never imply you looked.
