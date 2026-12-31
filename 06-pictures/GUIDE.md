# 06-pictures — one frame per scene, no picture API

## READS
`03-script/scenes.json` · `05-voice/audio/stt-words.json` · `prompts.example.md`
`CONTEXT.md` (stickman rule) · `platforms/`

## DO
1. Write every prompt first, all of them, before generating anything. Show them in chat as one
   code block so he can generate in parallel if he wants.
2. Each prompt carries: ratio from `brief.ratio`, one visual world used across the deck, the
   style, "no text, no logos", and where the empty space sits for the caption.
3. Generate with the `google-flow` skill (headed Chromium/CDP on `:2`, profile
   `/data/home/.config/chromium-aistudio`) — Nano Banana 2.1, same project, previous picture as reference,
   never a picture API for a normal post.
4. Name files `scene_01.jpg`… in scene order and drop them into `06-pictures/`.
5. Critic reads the shot list once (line ↔ picture) and flags mismatches. Regenerate only those.

## WRITES
`runs/<id>/06-pictures/prompts.md` · `scene_NN.jpg` · `shots-check.md`

## DONE WHEN
- [ ] prompt count equals scene count, no extras
- [ ] every picture matches its line, per `shots-check.md`
- [ ] no picture carries text or a logo

## NEXT
`07-assemble/GUIDE.md`

## Skills
`google-flow` · `content-playbook` ticket 06.
