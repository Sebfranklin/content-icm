# 06-pictures — Flow only, one reference, prompts detailed to the pixel

## READS
`runs/<id>/03-script/scenes.json` · `runs/<id>/00-brief/brief.json`
`platforms/<account>.md` (his look) · `CONTEXT.md` · the `google-flow` skill, in full

## DO
1. **Flow only.** No Cloudflare, no image API, ever. Load the `google-flow` skill and follow it:
   `flow_browser.sh start|check|lock --owner <run>` and the Agent-mode brief. Never headless.
2. **How many images: one per 1-2 seconds of speech, so 40-60 for an 80 s film** — the cadence
   already written in `content-playbook` and `content-studio/skill/SKILL.md` ("one picture per
   short spoken idea, 40-60 shots/cuts per 80 seconds"). Count from the script, never a round number.
2b. **Flow generates at most 24 images per submit, and that is per generation, not per film.**
   So a 40-60 image film is two or three Agent submissions: scenes 1-24, then 25-48, then the rest,
   each carrying the same reference, the same project and the same Style Lock.
2c. **Model is Nano Banana 2.1**, always (switch in-chat the moment Flow offers it; never Nano
   Banana 3, never MiniMax, never Flux). One project across every batch keeps the shoot consistent.
   **24 images per batch is the only limit**: a 40-60 image film is two or three batches of 24
   (1-24, 25-48, rest). A batch is never cut smaller for prompt length, and a five-per-batch split or
   a five-batch plan is wrong.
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
