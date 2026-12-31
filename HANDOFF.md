# HANDOFF — 2026-12-31, end of session

Read this first. It is the honest state, not the plan I wished for. Franklin is dissatisfied and has
merged none of the PRs below; treat everything here as unfinished work, not delivered work.

## What he asked for

Content making as a **folder structure**, not a program: numbered stage folders, one short guide
each, JSON shapes, an agent doing the thinking, scripts only stopping steps being skipped. The test
is a child with fresh context and one idea reaching a delivered film.

## What exists

- **`/data/home/content-icm`** (GitHub `Sebfranklin/content-icm`, `main`, pushed): 10 stage folders
  with `GUIDE.md` + examples, `AGENT.md`, `CONTEXT.md`, `learning/`, `library/`, `platforms/`,
  `on-demand/`, `bench/`, `TEST.md`, `HANDOFF.md` (this file).
- **Tools that work**: `hooks/guard.sh` (67 lines, order only), `hooks/lint.sh` (structure),
  `hooks/voice.py` (AssemblyAI TTS + word timings), `hooks/render.py` (one-pass film: motion,
  0.45 s crossfades, burned captions, overlays from `scenes.json`, music bed + SFX cues,
  loudnorm −16 LUFS), `hooks/bench.py` (per-stage timing).
- **Three films** in `runs/20261231-075450-…` (porn concept, 1:59), `…075523-…` (Solomon, 1:21),
  `…083147-…` (press vs AI, 1:22). **Franklin rates them 1/10.** They are evidence, not a standard.
  Served by a temporary cloudflared tunnel (`public/v1..v3` symlinks, port 8781) — that tunnel dies
  with the machine.

## Unmerged PRs

- `workflow` **#54** — preferences P-52…P-59 (Flow only, cadence, prompts, overlays, SFX, no image
  reading, two children, no silent commands). **P-53 has since been corrected on the branch.**
- `workflow` **#55** — P-60 (one critic, text only) and P-61 (15-minute film budget + supervision).
- `your-setup` — uncommitted edit to `scripts/deploy/here-now.mjs` adding `.mp4/.webm/.mp3/.zip`
  types (without it the publisher uploads only HTML and every media URL 404s).

## Rules now in force (and the corrections behind them)

1. **Images: Google Flow only.** Never Cloudflare, never an image API. Model **Nano Banana 2.1**.
2. **24 is Flow's batch size, not the film's image count.** The count comes from the cadence already
   in `content-playbook` and `content-studio/skill/SKILL.md`: **one picture per 1–2 seconds, 40–60
   for an 80 s film**. A film is therefore two or three batches (1–24, 25–48, rest), same project,
   same reference, same Style Lock.
3. **Prompts detailed to the pixel**: subject and its position, what is behind and beside it, light
   and its direction, lens and distance, palette in hex, the exact empty space for type, "no text,
   no logos".
4. **On-screen type is direction**: ~one cut in three, 2–4 words, size small→hero, colour cold→blood,
   placed off the face, varied with the emotion.
5. **SFX are the builder's choice**, with source and licence recorded; no bed and no cues means the
   film is unfinished.
6. **No agent opens, views or describes an image or a frame.** Assurance = prompt specificity plus
   code checks (sizes, durations, hashes, counts).
7. **One critic, text only** — scripts, captions, posts, guides, plans. Never code, films or images.
8. **15 minutes hard per film**; the orchestrator checks the child every 2–3 minutes and stops it at
   the budget to report state. Two children at most; Flow has one tenant, so runs queue.

## What is still broken, in the order it hurts

1. **No good film exists.** Nothing built today meets his standard. Videen has never been used; the
   renders are ffmpeg with fades, not the motion library he expects.
2. **The 1–2 second cadence has never actually run.** Every film so far used 16–23 images.
3. **Delivery is fragile.** here.now returns 410 on create and 404s its own files; the tunnel is a
   stopgap and needs `HERENOW_API_KEY` for anything permanent.
4. **The 15-minute budget and the supervision loop are written, not exercised.**
5. **Benchmark has holes**: several stages were never timed, so wall clock and `bench.jsonl` do not
   reconcile.
6. **Overlays have never been rendered in a real film** — the code path exists, no run has used it.

## What not to repeat

- Twenty critic rounds against a repo. That is the mistake P-60 forbids and it cost hours.
- Leaving children unwatched and reading their state only when he asks.
- Fixing speed by deleting what made the film good (motion, transitions, sound).
- Telling a child "about 20 images" when his cadence says 40–60.
- Writing his rules into the project repo instead of `PREFERENCES.md`.

## First three actions next session

1. Build **one** film, watched on a 15-minute timer: 40–60 images through Flow in 24-image batches on
   Nano Banana 2.1, his stickman reference attached, overlays from `scenes.json`, SFX chosen and
   licensed, then `hooks/render.py`.
2. Judge it against his six complaints (few images, transitions, reference/style, sound, videen,
   worse than his own) **before** touching any guide.
3. Only then update the guides to describe what that film did.
