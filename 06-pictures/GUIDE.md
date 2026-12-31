# 06-pictures — one frame per scene

## READS
`runs/<id>/03-script/scenes.json` (its `seconds` field sets each frame's time; for a video the
`runs/<id>/05-voice/audio/stt-words.json` refines it)
`prompts.example.md` · `platforms/<account>.md` (the stickman and look rules) · `CONTEXT.md`

## DO
0. Frames are needed for `short_video`, `carousel` and `single_card`. Only `x_post` and
   `x_thread` skip this stage: write `06-pictures | skipped | text format` and go to `NEXT`.
1. Write every prompt first, all of them, before generating anything; show them as one code block.
   Then have the prompt list read as text (line 6) — every prompt states ratio, one world, style,
negative space and "no text, no logos". Prompt detail is the assurance; nothing is opened to look at.
2. Each prompt carries: ratio from `runs/<id>/00-brief/brief.json`, one visual world across the
   deck, the style, "no text, no logos", and where the empty space sits for the caption.
3. **Count the cuts the way he asked: 40-60 for a 75 s film, 1-2 s each.** A film with 20
   pictures reads as a slideshow. Every picture is a paid call on Route B, so say how many calls
   that is in the receipt.
3b. **Use his reference and his look.** `assets/personal/stickman-ref.png` is uploaded first on
   Route A and every prompt carries the same Style Lock line (world, palette, light, camera).
   A run that invents its own visual world is a rerun, not a delivery. Route A — owner present: `google-flow` skill (headed Chromium, CDP `:9222`, profile
   `/data/home/.config/chromium-aistudio`, Nano Banana 2.1, same project, previous picture as
   reference). This is the default and the only route that matches his look.
4. Route B — no owner, no browser, or Flow refused: Cloudflare Workers AI, one call per scene,
   then move the file into the run (the helper always writes under the studio's own runs folder):
   `python3 /data/home/content-studio/scripts/cloudflare_image.py --run-id <id> --prompt "<prompt>" --out scene_01.jpg`
   It returns 1024x1024 only and rejects width/height, so a 9:16 film takes a central crop of a
   square frame. Say that in the receipt rather than pretending the ratio was honoured.
   `mv /data/home/content-studio/runs/<id>/input/scene_01.jpg runs/<id>/06-pictures/scene_01.jpg`
   It is a real file only when the JSON says `"ok": true`. Verified 2026-12-31: 133 KB, flux-1-schnell.
   Say plainly in the receipt which route was used and that Route B is a placeholder, not his look.
5. Save as `runs/<id>/06-pictures/scene_NN.jpg`, in scene order — `.jpg` only, since 08 and 09
compare those exact names.
6. The read happens on the prompt list, before a single picture exists. After generation there is
   no visual review: the prompts are checked against the lines, and the files are checked by size
   and count. Do not open a picture.

## WRITES
`runs/<id>/06-pictures/prompts.md` · `runs/<id>/06-pictures/scene_NN.jpg` ·
`runs/<id>/06-pictures/shots-check.md`, written like this (plain lines, no indent):

```text
scene_01 — shows "the spoken line it covers"
scene_02 — shows "…"
RESULT: pass
```

When a picture is wrong, add a line `FLAGGED: <scene> <reason>` instead of passing it.
A `FLAGGED:` line means the picture must be regenerated; remove the line when it is fixed. The
file ends with `RESULT: pass` only when no `FLAGGED:` line remains. Any `FLAGGED:` or `FAILED:`
line left in the file blocks the stage.

## DONE WHEN
- [ ] prompt count equals scene count, no extras
- [ ] every prompt names its ratio, world, style, negative space and "no text, no logos"
- [ ] no picture carries text or a logo
- [ ] `shots-check.md` ends with `RESULT: pass` and has no `FLAGGED:` line left
- [ ] one prompt per scene, and no two pictures are the same file
- [ ] the route used (A Flow / B Cloudflare) is written in the receipt, with the reason if B

## NEXT
`07-assemble/GUIDE.md`

## Skills
`google-flow` (Route A) · `content-playbook` ticket 06.
