# 06-pictures — Flow only, one reference, prompts detailed to the pixel

## READS
`runs/<id>/03-script/scenes.json` · `runs/<id>/00-brief/brief.json`
`platforms/<account>.md` (his look) · `CONTEXT.md` · the `google-flow` skill, in full

## DO
1. **Flow only.** No Cloudflare, no image API, ever. Load the `google-flow` skill and follow it:
   `flow_browser.sh start|check|lock --owner <run>` and the Agent-mode brief. Never headless.
2. **24 images, one film, in ONE Agent brief.** Not "about twenty", not sixteen: twenty-four
   numbered scenes, all submitted together — that is the count the film is built from, because
   fewer images is exactly the complaint the last films earned. Flow
   generates the series in one go, so one brief means one consistent shoot. A second submit only
   when the brief exceeds 4,000 characters (`wc -c`): scenes 1-12, then 13-24, and both batches
   attach the same reference. Every generated image then becomes **2-3 cuts**
   in the edit (a wide, a push, a detail crop), which is how a 75 s film reaches 40-60 cuts without
   asking Flow for 60 pictures.
3. **Attach his reference every batch**: `assets/personal/stickman-ref.png`, recorded per batch in
   `reference-record.json`, and check it with `scripts/ref_check.py`.
4. **Prompts are specific to the pixel.** Each one names, in this order: the subject and its
   position in the frame; what sits behind it, mid-ground and far; what sits beside it; the light
   source and its direction; the lens and distance; the palette with hex values; the exact empty
   space reserved for type (left third, right third, top band, lower band); "no text, no logos".
   A prompt that could describe two different pictures is not finished.
5. **One Style Lock line**, identical in every prompt: same world, same palette, same light, same
   camera height. The film must look like one shoot.
6. Save as `runs/<id>/06-pictures/scene_NN.jpg` (`.jpg` only), scene order.

## WRITES
`runs/<id>/06-pictures/prompts.md` · `scene_NN.jpg` · `reference-record.json` · `flow-project.json`

## DONE WHEN
- [ ] every image came from Flow, and the run's project URL is written down
- [ ] **24** images from **one** Agent brief (or two only for the 4,000-character split), each
  numbered scene carrying subject, layers, light, lens, palette and type space
- [ ] the reference was attached in every batch and `ref_check.py` passes
- [ ] no image carries text or a logo (checked from the prompts, never by opening a file)

## NEXT
`07-assemble/GUIDE.md`

## Skills
`google-flow` (required) · `content-playbook` ticket 06 for the shot-list method.
