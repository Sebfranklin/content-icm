# 06-pictures — one frame per scene

## READS
`runs/<id>/03-script/scenes.json` (its `seconds` field sets each frame's time; for a video the
`runs/<id>/05-voice/audio/stt-words.json` refines it)
`prompts.example.md` · `CONTEXT.md` (stickman rule) · `platforms/<account>.md`

## DO
0. Stills formats only (`carousel`, `single_card`). For `x_post` or `x_thread`, write
   `06-pictures | skipped | text format` into the receipt and go to `NEXT`.
1. Write every prompt first, all of them, before generating anything; show them as one code block.
2. Each prompt carries: ratio from `runs/<id>/00-brief/brief.json`, one visual world across the
   deck, the style, "no text, no logos", and where the empty space sits for the caption.
3. Route A — owner present: `google-flow` skill (headed Chromium, CDP `:9222`, profile
   `/data/home/.config/chromium-aistudio`, Nano Banana 2.1, same project, previous picture as
   reference). This is the default and the only route that matches his look.
4. Route B — no owner, no browser, or Flow refused: Cloudflare Workers AI, one call per scene,
   then move the file into the run (the helper always writes under the studio's own runs folder):
   `python3 /data/home/content-studio/scripts/cloudflare_image.py --run-id <id> --prompt "<prompt>" --out scene_01.jpg`
   `mv /data/home/content-studio/runs/<id>/input/scene_01.jpg runs/<id>/06-pictures/scene_01.jpg`
   It is a real file only when the JSON says `"ok": true`. Verified 2026-12-31: 133 KB, flux-1-schnell.
   Say plainly in the receipt which route was used and that Route B is a placeholder, not his look.
5. Save as `runs/<id>/06-pictures/scene_NN.jpg`, in scene order.
6. One critic read of the shot list (spoken line ↔ picture) before generating; regenerate only
   the frames it flags.

## WRITES
`runs/<id>/06-pictures/prompts.md` · `runs/<id>/06-pictures/scene_NN.jpg` · `shots-check.md`

## DONE WHEN
- [ ] prompt count equals scene count, no extras
- [ ] every picture matches its line, per `shots-check.md`
- [ ] no picture carries text or a logo
- [ ] the route used (A Flow / B Cloudflare) is written in the receipt, with the reason if B

## NEXT
`07-assemble/GUIDE.md`

## Skills
`google-flow` (Route A) · `content-playbook` ticket 06.
