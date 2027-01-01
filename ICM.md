# content-icm — the whole thing in one file

Everything about the folder-driven content studio: the workflow, the ten stages, the exact files,
the JSON shapes, the commands, the skills each stage leans on, the gates that intercept the work,
the owner's standing rules, the child-agent prompts, and the faults that are still open.

Repo: `/data/home/content-icm` (GitHub `Sebfranklin/content-icm`). Read time: 20 minutes.
This file is a map of the repo, not a second set of rules. Where this file and a `GUIDE.md` disagree,
the guide wins; where the guide and `CONTEXT.md` disagree, `CONTEXT.md` wins.

---

## 1. What it is

Content making as a **folder structure**, not a program. One numbered folder per stage, each with a
short `GUIDE.md`, a JSON shape to copy, a receipt line to write, and a `NEXT` line pointing at the
stage after it. The thinking is done by an agent. The scripts only stop steps being skipped.

It replaces the script-driven `content-studio` pipeline (`scripts/studio.py`), deliberately:

| | content-studio | content-icm |
|---|---|---|
| shape | one program, many flags | ten folders, read in order |
| rules live in | the program and its skill | the folder's `GUIDE.md` |
| a skipped step | not noticed until the render breaks | refused by `hooks/guard.sh` |
| who can follow it | whoever understands the CLI | a fresh agent, or a human |

**The test that says it works** (`TEST.md`): a child agent with no history, given only the repo path
and one idea, reaches a delivered page. If it stalls, the stage that confused it gets its guide
fixed, not a new script.

---

## 2. The seven rules an agent follows (`AGENT.md`)

1. Open only the `GUIDE.md` of the folder you are standing in. Read its `NEXT` line and go there.
   **Every path in every guide is written from the repo root**, never from the stage folder.
2. When the guide names a `.example`, open it before writing that file and copy its shape. A wrong
   shape fails the stage; a right one is accepted without discussion.
3. The gate stops skipping, nothing more:
   `hooks/guard.sh next runs/<id>` · `check runs/<id> <stage>` · `verify runs/<id>`.
   **It does not judge quality.** Quality lives in each guide's `DONE WHEN` and is judged by a
   reviewer. When the stage passes, append one line to `runs/<id>/RECEIPT.md`:
   `07-assemble | done | out/main.mp4 | 2027-01-01`. A stage with no receipt did not happen.
4. **Time yourself every stage:** `python3 hooks/bench.py start|finish runs/<id> <stage>`,
   `block ... "why the gate stopped you"`. The benchmark is a by-product of the work.
5. **The owner's edits are data.** The moment he rewrites a word or rejects a picture, add a row to
   `learning/corrections.md` in that same turn.
6. **Never open, view or describe an image or a video frame.** Assurance comes from prompt
   specificity plus code checks: sizes, durations, hashes, word counts.
7. Money, messaging a new person, deleting an original: ask first. Everything else, decide and
   continue.

**Where you start:** `./run.sh "the idea in his words"` creates `runs/<date>-<slug>/` and prints the
first folder. Then open `00-brief/GUIDE.md`.

---

## 3. The repo map

```
content-icm/
├── AGENT.md                  the seven rules, read once, whole
├── CONTEXT.md                who it is for, standing rules, approved spends, hard nos
├── README.md                 the eight-line loop, the reading order, the test
├── SKILL.md                  the thin skill wrapper: repo holds the instructions, not the skill
├── TEST.md                   the fresh-agent test, and its results log
├── HANDOFF.md                honest state of the last session, including what failed
├── ICM.md                    this file
├── run.sh                    starts a run: id, folders, brief skeleton, started receipt
├── 00-brief/   GUIDE.md · brief.example.json
├── 01-search/  GUIDE.md · facts.example.json
├── 02-hooks/   GUIDE.md · hooks.example.json
├── 03-script/  GUIDE.md · script.example.md · scenes.example.json · claims.example.json
├── 04-text-check/ GUIDE.md · verdict.example.json
├── 05-voice/   GUIDE.md · voice.example.json
├── 06-pictures/ GUIDE.md
├── 07-assemble/ GUIDE.md
├── 08-check/   GUIDE.md · checks.example.json
├── 09-deliver/ GUIDE.md
├── assets/personal/stickman-ref.png     the only face in the studio
├── bench/      baselines.json (stage budgets) · README.md
├── hooks/      guard.sh · lint.sh · bench.py · voice.py · render.py
├── learning/   rules.md (rules learned from runs) · corrections.md (his edits) · voice.md
├── library/    hooks-log.md · topics-log.md · keywords-log.md · stories.md
├── on-demand/  adapt/ · music/ · real-story/   (used only when the brief asks)
├── platforms/  personal.md · trixel.md · instagram.md · tiktok.md · x.md
├── public/     symlinked public copies served by a tunnel
└── runs/<id>/  one run: ten stage folders, RECEIPT.md, bench.jsonl
```

`runs/` is **git-ignored by design**: the run is work, the repo is the method.

---

## 4. A run, folder by folder

```
runs/20270101-114734-5-reasons-…/
├── 00-brief/brief.json
├── 01-search/facts.json
├── 02-hooks/hooks.json
├── 03-script/script.md · script-direct.txt · scenes.json · claims.json
├── 04-text-check/critic.md · factcheck.md · verdict.json
├── 05-voice/audio/vo-final.mp3 · stt-words.json · ../voice.json
├── 06-pictures/scene_01.jpg … scene_NN.jpg · prompts.md · reference-record.json · flow-project.json
├── 07-assemble/out/main.mp4 · main-240p.mp4 · captions.ass · sfx-cues.json
├── 08-check/checks.json
├── 09-deliver/caption.md · message.md · page/index.html · page/main.mp4 · page/pack.zip · page-url.txt
├── RECEIPT.md
└── bench.jsonl
```

---

## 5. The ten stages

| # | stage | one line | required file |
|---|---|---|---|
| 00 | brief | what this piece must do, in a fixed shape | `00-brief/brief.json` |
| 01 | search | four searches before a line is written | `01-search/facts.json` |
| 02 | hooks | three openers, one chosen | `02-hooks/hooks.json` |
| 03 | script | the spoken script and the scenes | `03-script/script.md` |
| 04 | text-check | the gate before any pixel exists | `04-text-check/verdict.json` |
| 05 | voice | narration plus the word timings everything uses | `05-voice/audio/vo-final.mp3` |
| 06 | pictures | Flow only, one reference, prompts to the pixel | `06-pictures/scene_01.jpg` |
| 07 | assemble | captions, cuts, motion, render | `07-assemble/out/main.mp4` |
| 08 | check | the proof, before he sees it | `08-check/checks.json` |
| 09 | deliver | one page, one button, one message | `09-deliver/page-url.txt` |

Text-only formats (`single_card`, `carousel`, `x_post`, `x_thread`) skip 05 and 07 and write
`05-voice | skipped | text format` and `07-assemble | skipped | stills format` into the receipt.

### 00-brief — what this piece must do

- **Reads** `CONTEXT.md`, `platforms/<account>.md`, `learning/rules.md`, `brief.example.json`.
- **Does** uses the fields `run.sh` already wrote (account, format, ratio, platform, idea); writes
  the idea **in his words**, never improved; names the promise as one sentence a viewer would
  repeat to a friend; takes ratio and platform from `platforms/`; picks the pillar from
  `platforms/<account>.md` and says in one line which and why. If the idea itself is missing,
  propose three angles and stop for his pick.
- **Writes** `00-brief/brief.json`.
- **Done when** every field is filled (no `TODO`, no empty string), the promise is one sentence with
  no product in it, and the pillar is one the platform file lists.
- **Receipt** `00-brief | done | runs/<id>/00-brief/brief.json | <date>`.

### 01-search — four searches before a single line

- **Does** duplicate check first, against `library/topics-log.md` and `library/hooks-log.md` (a hit
  means say so and stop, he decides); finds real query phrasing; finds what already worked in the
  niche (last three months, sorted by likes, the promise each made); collects facts with numbers,
  preferring a stat, a named study, a before/after; logs the queries used.
- **Rule** a snippet is a lead, not a source. Open the page before quoting it.
- **Writes** `01-search/facts.json`, 3-8 rows, every row `"opened": true`.
- **Done when** the duplicate check is written down, at least three sources were actually fetched,
  at least one number exists, and every claim is quoted rather than paraphrased into something
  stronger.
- **Skills** `monid` for the searches, `find-existing` only if the topic is "does this exist".

### 02-hooks — three openers, one chosen

- **Does** writes three openers on three different formulas, each carrying a real thing from
  `facts.json` or a real scene; checks them against `library/hooks-log.md` (within one word of a
  past hook is a duplicate: replace, do not reword); shows the three with one line each (the
  promise, what the viewer feels); picks one itself and sets `chosen_by`.
- **Writes** `02-hooks/hooks.json` `{hooks: [three], chosen: 1-3, chosen_by}` and appends the chosen
  line to `library/hooks-log.md` with the run id.
- **Done when** three formulas, none repeating a logged hook, `chosen` filled, and the line reads as
  something a person would say out loud.
- **Skills** `viral-hooks`, `anti-ai-writing`, `dumbify` when the topic is taught.

### 03-script — the spoken script and the scenes

- **Does** writes one connected flow (hook, turn, proof, close) at 170-200 wpm against
  `brief.length_target_seconds`; every number and every historical or biblical claim comes from
  `facts.json` and is cited in `claims[]` (a claim with no source is cut, not softened); writes
  `scenes.json` itself with one short spoken idea per picture and **two or three cuts per picture**
  (wide, push, detail) so a 75 s film lands 40-60 cuts; gives roughly one cut in three an overlay,
  with size following emotion (`small` whisper to `hero` verdict), colour following feeling (`cold`
  dread, `ember` conviction, `blood` the hard line) and place following the picture (never on a face);
  opens `on-demand/real-story/GUIDE.md` only when `brief.must_say` asks for a real person.
- **Writes** `script.md`, `script-direct.txt` (spoken words only, no headings, because TTS reads it),
  `scenes.json`, `claims.json`.
- **Done when** it reads aloud within 15% of the target, every claim row has a URL that exists in
  `facts.json`, scenes cover every line in order with no line twice and no picture twice, and
  `script-direct.txt` holds spoken words only.
- **Skills** `storytelling`, `anti-ai-writing`, `ig-human`, the platform skill for length.

### 04-text-check — the gate before any pixel

- **Does** three passes, then fixes and re-runs all three:
  1. **Critic** — read as a stranger with a short attention span; write the three weakest lines and
     the fix for each.
  2. **Fact** — for every row in `claims.json`, open the source and confirm the script says what the
     source says, not more; overclaims are rewritten to the source's own words.
  3. **Platform** — run the platform's own checker and paste its verdict, not a summary.
- **Writes** `critic.md`, `factcheck.md`, `verdict.json`.
- **Done when** `verdict.json` says `"script": "pass"` and names each pass, every claim has a
  `matches` or `cut` row, and no line changed after the last check.
- **Blocked here:** nothing downstream runs. `07-assemble` refuses without `verdict.json`, and the
  repo ships only `verdict.example.json`, so the door starts shut.

### 05-voice — narration and the timings

- **Does** one command: `python3 hooks/voice.py runs/<id>` (add `--speed 1.05` only if the pace note
  asks). It spends two paid calls, one TTS and one STT, **pre-approved for every run** by
  `CONTEXT.md`; record them in `voice.json`. Read the printed wpm: 170-200 is the target, and the
  script prints the exact `--speed` to re-run with. Re-run only if the voice changed; captions and
  cuts are rebuilt from timings, never patched.
- **Writes** `audio/vo-final.mp3`, `audio/stt-words.json`, `05-voice/voice.json`.
- **Done when** duration is within 15% of the target, wpm is printed and in range, `stt-words.json`
  covers every spoken word with the first starting near 0, `voice.json` records `speed_factor` and
  the two paid calls, the mp3 is over 1 KB, and the last word ends within 1 s of the duration.
- **Skills** `content-playbook` ticket 07; this repo carries the command.

### 06-pictures — Flow only, detailed to the pixel

- **Does** loads the `google-flow` skill and follows it (`flow_browser.sh start|check|lock --owner
  <run>`, Agent mode, never headless). Counts images from the script at **one picture per 1-2
  seconds** (40-60 for an 80 s film). **Flow generates at most 24 per submit**, so a 40-60 image film
  is two or three batches (1-24, 25-48, rest), each carrying the same reference, project and Style
  Lock. Model is **Nano Banana 2.1**, never Banana 3, MiniMax or Flux. Attaches
  `assets/personal/stickman-ref.png` every batch and records it. Prompts name, in this order: the
  subject and its position; what sits behind it, mid and far; what sits beside it; light source and
  direction; lens and distance; palette in hex; the exact empty space reserved for type; "no text,
  no logos". One identical Style Lock line in every prompt.
- **Writes** `prompts.md`, `scene_NN.jpg` (.jpg only, scene order), `reference-record.json`,
  `flow-project.json`.
- **Done when** every image came from Flow and the project URL is written down, 24 per brief, the
  reference was attached every batch and `scripts/ref_check.py` passes, and no image carries text or
  a logo (judged from the prompts, never by opening a file).
  **Known fault:** `06-pictures/GUIDE.md` names `scripts/ref_check.py` and there is no `scripts/`
  folder in the repo, and `flow_browser.sh` belongs to the `google-flow` skill rather than this repo.
  Both references are broken as written; the reference check is currently done by reading
  `reference-record.json` by hand.
- **Skills** `google-flow` (required).

### 07-assemble — captions, cuts, render

- **Does** refuses to start without `guard.sh check runs/<id> 07-assemble`. Motion and transitions
  are not optional: every scene gets a slow push or pull, cuts are 0.45 s crossfades, and the voice
  sits over a licensed bed.
  `python3 hooks/render.py runs/<id> --music runs/<id>/05-voice/audio/music/bed.mp3`
  (`sfx-cues.json` is read if the run recorded cues; `--hevc` when the file must ship under 25 MB).
  A real camera move or a second layer is a `cinetic` job, not this one.
- **Writes** `out/main.mp4`, `main-240p.mp4`, `captions.ass`.
- **Done when** ffprobe shows the ratio from `brief.json` plus a video and an audio stream, three
  frames a second apart have different md5s, `LICENCE.txt` names the bed and any SFX with mean
  volume near -16 dB, the main file is under 25 MB with a 240p copy, and captions are burned from
  `stt-words.json`.

### 08-check — the proof

- **Does** code checks only, never eyes: ffprobe the film for duration, ratio, audio stream, size;
  `sha256sum` the film and every picture; count the words in `stt-words.json` against the script.
  If a number is outside its budget, fix the stage that produced it and re-run this one.
- **Writes** `checks.json` with measured numbers, not adjectives.
- **Done when** every row is a number or a hash with the command named, and `film_sha256` matches the
  file on disk.
- **Says plainly** nothing here is judged by eye. If a check could only be made by looking, say so in
  `not_checked` and let the owner decide.

### 09-deliver — one page, one button, one message

- **Does** caption first (the line that survives the fold, body, ask; hashtag count from
  `platforms/<platform>.md`); builds the page with the media inside it and a real
  `<a href="main.mp4" download>` for every file; packs `page/` and `caption.md` into `pack.zip`;
  publishes with `node /data/home/your-setup/scripts/deploy/here-now.mjs runs/<id>/09-deliver/page
  --name "<title>" | tee page-url.txt`; **then** writes the message, because the message carries the
  URL; verifies with `guard.sh verify` plus `curl -sI` on the page, the mp4 and the zip, and
  `unzip -l`. A new visible revision gets a new folder and a new link, never an overwritten page.
- **Writes** `caption.md`, `message.md`, `page/index.html`, `page/main.mp4`, `page/pack.zip`,
  `page-url.txt`.
- **Done when** `guard.sh verify` passes, the media sits inside `page/`, the message carries the URL
  ready to send unchanged, every file in `page/` has a real anchor, and the copy of the mp4 is
  byte-identical to the one 08-check hashed.
- **Skills** `content-playbook` ticket 11, `ig-caption` or the platform caption skill.

---

## 6. The data shapes, verbatim

### `00-brief/brief.json`

```json
{
  "run": "20261231-001",
  "account": "personal",
  "pillar": "faith_and_tech",
  "format": "short_video",
  "ratio": "9:16",
  "platform": ["tiktok", "instagram"],
  "idea": "the exact words he used",
  "promise": "one sentence a viewer would repeat",
  "audience": "who this is for, one line",
  "must_say": ["a fact or feeling that cannot be cut"],
  "must_not": ["anything he refused this time"],
  "length_target_seconds": 75
}
```

### `01-search/facts.json`

```json
[{ "title": "the page title as it appears", "url": "https://example.com/page",
   "snippet": "the exact sentence carrying the number", "date": "2026-11-04", "opened": true }]
```

### `02-hooks/hooks.json`

```json
{ "hooks": [ { "n": 1, "line": "…", "promise": "what the viewer feels" } ],
  "chosen": 1, "chosen_by": "agent" }
```

### `03-script/script.md`

Spoken (TTS text with CAPITALS on stressed words), display (same words, normal case, what captions
show), beats (a timestamp per turn).

### `03-script/script-direct.txt`

The spoken words only, no headings, because `05-voice` reads it aloud.

### `03-script/scenes.json`

```json
[{ "n": 1, "line": "the spoken line this picture covers, verbatim",
   "picture": "one sentence: subject, its position, what is behind and beside it",
   "seconds": 3.2,
   "cuts": [ { "framing": "wide", "hold": 1.4 }, { "framing": "push in on the hands", "hold": 1.8 } ],
   "overlay": { "text": "two or three words", "emotion": "fear | grief | hope | awe | resolve",
                "size": "small | medium | large | hero",
                "color": "white | warm | cold | ember | blood",
                "place": "left third | right third | lower band | top band",
                "anim": "pop | slide-in | word-by-word | typewriter" } }]
```

### `03-script/claims.json`

```json
[{ "claim": "the exact sentence as it is spoken", "url": "https://example.com/source",
   "quoted": "the source's own words that support it" }]
```

### `04-text-check/verdict.json`

```json
{ "script": "pass", "critic": "pass", "facts": "pass", "platform": "pass",
  "notes": "one line on what changed" }
```

### `05-voice/voice.json`

```json
{ "voice_id": "aai-irwin", "speed_factor": 1.2, "wpm": 185, "duration_s": 0,
  "stt_words": "audio/stt-words.json", "paid_calls": ["tts", "stt"], "generated": "2026-12-31" }
```

### `08-check/checks.json`

```json
{ "film_sha256": "sha256sum runs/<id>/07-assemble/out/main.mp4",
  "scene_sha256": { "scene_01.jpg": "sha256sum …" },
  "duration_s": 0, "ratio": "9:16", "wpm": 0, "words": 0, "main_mb": 0, "audio_stream": true,
  "measured_with": "ffprobe -show_entries format=duration:stream=width,height,codec_name" }
```

### `06-pictures/prompts.example.md`

A header line for the ratio, one sentence pinning the world for the whole deck, the style named rather
than "cinematic", then one numbered line per scene: what the frame shows, where the caption space sits,
and "no text, no logos".

### `RECEIPT.md`

```
stage | state | artefact | date
00-brief | done | runs/<id>/00-brief/brief.json | 2027-01-01
05-voice | skipped | text format | 2027-01-01
```

---

## 7. The commands

| command | what it does | exits |
|---|---|---|
| `./run.sh "<idea>" [account] [format]` | makes `runs/<date>-<slug>-<hash>/`, the ten folders, a `started` receipt and a brief skeleton; refuses a near-identical idea inside 120 days | 0 · 2 no idea · 3 duplicate |
| `hooks/guard.sh next <run>` | which folder may I work in | 0 · 1 blocked |
| `hooks/guard.sh check <run> <stage>` | may I start this stage (does the earlier one have its file) | 0 · 1 |
| `hooks/guard.sh verify <run>` | has every stage left its file | 0 · 1 |
| `hooks/lint.sh` | is the folder structure still sound: guide, heading, example, `NEXT`, root-relative paths | 0 · 1 |
| `python3 hooks/bench.py start\|finish\|block\|report` | stage timing, blocks, file counts, video seconds, wpm | 0 |
| `python3 hooks/voice.py runs/<id> [--speed] [--voice]` | TTS plus word timings plus `voice.json` (two paid calls) | 0 · 2 · 4 |
| `python3 hooks/render.py runs/<id> [--music FILE] [--no-captions] [--no-overlays] [--hevc]` | scenes, motion, 0.45 s crossfades, burned captions, overlay cards, music and SFX, loudnorm -16 LUFS. `--no-captions` keeps only the key-phrase cards; `--no-overlays` keeps only the captions and is **the current default per Franklin (2026-12-31)**: the cards are not good enough yet | 0 · 2 missing input · 4 ffmpeg failed |

`run.sh` prints the id; every later command takes that id. `bench/baselines.json` holds the stage
budgets the timings are compared against.

### 7a. What each helper checks, so you know what it cannot catch

- **`run.sh`** makes the id from `date +%Y%m%d-%H%M%S`, a 40-character slug of the idea and the first
  six characters of its sha256; creates the ten folders; writes a `started` receipt and a brief whose
  shape is copied but whose **pillar is left blank on purpose** for the agent to pick. It sets ratio and
  platform from the format (`short_video` 9:16, `carousel`/`single_card` 4:5, `x_post`/`x_thread` 16:9
  and `x`), and the default `length_target_seconds` (75 for a film, 0 for text formats where words are
  the target: carousel 120-300, x_post 280 characters, x_thread 6-10 posts). It refuses the same idea
  within 120 days (exit 3) and a missing idea (exit 2).
- **`guard.sh needed()`** is the whole gate, one file per stage: `brief.json`, `facts.json`,
  `hooks.json`, `script.md`, `verdict.json`, `vo-final.mp3`, `scene_01.jpg`, `out/main.mp4`,
  `checks.json`, `page-url.txt`. Note what that means: it checks **one** file, not the stage's whole
  DONE WHEN. 05 and 07 only apply to `short_video`; 06 applies to `short_video`, `carousel` and
  `single_card`.
- **`lint.sh`** checks the *structure*, not a run: every stage folder has a `GUIDE.md`; every guide has
  `## READS`, `## DO`, `## WRITES`, `## DONE WHEN`, `## NEXT`; every `NEXT` path exists; no guide uses
  `../` instead of repo-root paths; every path a guide names is written from the run folder; every
  `hooks/*.sh|py` a guide names exists; every `*.example.*` a guide names exists. **That is how the two
  broken references in `06-pictures` should have been caught** — `ref_check.py` is not matched by its
  patterns because the guide writes it as `scripts/ref_check.py`.
- **`voice.py`** reads the key from `ASSEMBLYAI_API_KEY` (or the local credentials form), voice default
  `aai-irwin`, and writes `vo-raw.wav`, `vo-final.wav`, `vo-final.mp3`, `stt-words.json` and
  `voice.json`; it prints the wpm and the `--speed` to re-run with. It cannot tell you the read sounds
  wrong, only how fast it is.
- **`render.py`** reads the brief, the scenes, the pictures, the mp3 and the word timings and writes the
  film, the 240p copy, `captions.ass` and `LICENCE.txt`. It cannot tell you a picture is wrong; it only
  puts it on screen.

### 7b. What git keeps, and what it throws away

`.gitignore` holds `__pycache__/`, `*.pyc`, `runs/*` (with `!runs/.gitkeep`) and `public/`. So a run's
script, scenes, pictures, film and delivery page are **never committed**. What survives in history is
the method (`GUIDE.md`, `hooks/`, examples) and the memory rows in `library/` and `learning/`. If a run
must be kept, copy its `script.md`, `scenes.json` and `claims.json` somewhere tracked, by hand.

---

## 8. The skills each stage leans on

No writing rule is re-invented in this repo. `AGENT.md` and the guides name the skill:

| stage | skills |
|---|---|
| 00 brief | `content-playbook` (the method) |
| 01 search | `monid` (queries, platform search), `find-existing` when the topic is "does this exist" |
| 02 hooks | `viral-hooks`, `anti-ai-writing`, `dumbify` when teaching |
| 03 script | `storytelling`, `anti-ai-writing`, `ig-human`, `ig-carousel`/`flyer-carousel` for decks, `tiktok-post-writer`/`x-post-writer` per platform |
| 04 text-check | the platform's own checker (`tiktok-post-writer`, `x-post-writer`), one text-only critic |
| 05 voice | `content-playbook` ticket 07 |
| 06 pictures | `google-flow` (required), `content-playbook` ticket 06 |
| 07 assemble | `content-playbook` tickets 08-10, `cinetic` only for a real motion piece |
| 08 check | none: code checks only |
| 09 deliver | `content-playbook` ticket 11, `ig-caption` or the platform caption skill |

The skill wrapper `SKILL.md` deliberately holds almost nothing: the instructions are in the repo so a
fresh agent and a human follow the same path.

---

## 8a. The platform files (`platforms/`)

Every run takes its ratio, length, caption shape and hashtag count from these, never from memory.

| file | account | what it fixes |
|---|---|---|
| `personal.md` | Franklin Sebastian | pillars `faith`, `faith_and_tech`, `ai_and_christianity`, `motion_graphics`, `open_source`, `how_to_ai_builder`; first person, plain, no sales, no price; single card, carousel 4:5, short video 9:16, X post or thread; he is the face on talking pieces, stickman when it is drawn |
| `trixel.md` | TrixelTech | pillars `service_scope_clarity`, `engineer_tip_stat_comparison`, `showcase_or_workday_log`; a studio talking about its own craft; proof beats claims; caption = what changed for the client, then the method, then one ask |
| `instagram.md` | platform | feed 4:5 (1080x1350), reel 9:16 (1080x1920), carousel 3-10 slides; the hook must survive the ~100-character fold; **three hashtags, on their own line at the end**, never inside the first 100 characters; reels get burned captions, a first frame that stops the scroll and **no title card** |
| `tiktok.md` | platform | 9:16; hook inside 1.5 s; no title card; burned captions inside safe zones; **three hashtags maximum, second line**; run `tiktok-post-writer`'s checker |
| `x.md` | platform | under 280 weighted characters (URL counts 23, emoji 2); a thread is 3-15 posts, one claim each; no hashtags unless the topic is a live event; link in the body only when the link is the point |

---

## 8b. The on-demand guides (`on-demand/`)

Never default. Each is opened only when the brief or the owner asks.

- **`real-story/GUIDE.md`** — the human spine. A **named** person who did or lived the thing, with a
  source you opened; one line of who they are, one of what happened, one of what it cost or changed;
  placed as the proof beat, never as the introduction. If no name with a source exists, say so and
  build without it — never a composite. Writes `03-script/story.md` and a row in `library/stories.md`.
- **`adapt/GUIDE.md`** — one piece, another platform. Same fact set, new shape: X gets a thread or a
  post rather than a trimmed script, TikTok gets 9:16 and a spoken open, Instagram gets 4:5 stills or a
  reel cut. Shorten by deleting the setup, never the proof. Writes `on-demand/adapt/<platform>.md` and
  logs against the original run id.
- **`music/GUIDE.md`** — a licensed bed chosen per project, saved beside `LICENCE.txt` naming source
  URL, licence and date; cue times derived from the final word timings; mixed under the voice with
  `ffmpeg -filter_complex amix`; **levels measured, never judged by ear** (and say so if it was not
  auditioned). Writes the track, `LICENCE.txt`, `mix-report.json`.

---

## 8c. The memory files (`library/`, `learning/`)

These are the only files that survive a run, because `runs/` is ignored by git.

| file | shape | who writes it, when |
|---|---|---|
| `library/topics-log.md` | `\| date \| run id \| topic \| angle \| account \|` | 09-deliver, and `adapt` |
| `library/hooks-log.md` | `\| date \| run id \| hook line \| account \|` | 02-hooks (the chosen line only) |
| `library/keywords-log.md` | real query strings, newest first | 01-search |
| `library/stories.md` | `\| person \| what they did \| source url \| date opened \| used in run \|` | `on-demand/real-story` |
| `learning/corrections.md` | one row per change he made: run, stage, what I wrote, what he wanted, his words | the moment he edits anything (AGENT.md rule 5) |
| `learning/rules.md` | a rule that arrived after the **same correction happened twice**, with the two runs as evidence | when the pair exists |
| `learning/voice.md` | before/after sentence pairs: what I wrote, what he wanted, why | whenever he rewrites a line |

---

## 8d. The benchmark (`bench/`)

`bench/baselines.json` sets a budget in minutes per stage, and the smoke-run priors behind them:

| stage | 00 | 01 | 02 | 03 | 04 | 05 | 06 | 07 | 08 | 09 |
|---|---|---|---|---|---|---|---|---|---|---|
| minutes | 4 | 12 | 5 | 12 | 6 | 3 | **25** | 6 | 4 | 6 |

Plus three run-level limits: `first_pass_min` 0.8 (80% of stages must pass first time),
`gate_blocks_per_run_max` 2, and `agent_minutes_per_video_minute_max` 45 — a 90-second film may not
cost more than about 68 agent-minutes.

`bench.py report` prints real medians across runs and is meant to replace the priors once five runs
exist. What is measured: wall-clock minutes per stage, first-pass versus redone, gate blocks, files and
megabytes each stage leaves, finished video seconds, narration wpm. What is **not** measured: tokens
and money — those are the harness's numbers, not the repo's, and faking them here is forbidden.

The `public/` folder holds symlinks served by a tunnel for a quick look; a tunnel URL dies with the
machine and is never a delivery.

---

## 9. The gates that intercept this work

From `~/.dsh/hook-config/` (live in dsh and in T3 Code through `t3-adapter.js`):

| gate | fires on | what it refuses |
|---|---|---|
| G-SKILL | `edit`/`write` | writing before a skill was loaded or `find.sh --none` recorded |
| G-PIPE | second distinct file | implementation work before `pipeline.py start` |
| G-PRIOR | new `.js/.py/.sh/.ts` file outside `/tmp` | a new script with no `prior-art.log` row |
| G-FILM | html/tsx/css in a video task | a hand-built film with no `film.json` (use `cinetic`) |
| G-SOUND | a render in a film project | a render with no licence record in `audio/music` or `audio/sfx` |
| G-PREF | any prompt stating a preference | continuing before it is a row in `PREFERENCES.md` |
| G-KEYS | a question asking for a key | asking instead of using the tunnel or the UI card |
| G-LOG | an instruction with no log/tracker change | continuing without writing the instruction down |
| deny/P-27 | kill or relaunch of `dsh web` | the agent restarting the harness (Franklin's cost) |

---

## 10. The owner's standing rules that bind content

`CONTEXT.md` is the file he edits; these are the ones that change how a run is built.

- **Two accounts.** `personal` (Franklin Sebastian: faith, AI, engineering, how-to; first person,
  plain, never sales or price) and `trixel` (TrixelTech: service clarity, engineer tips, proof;
  a studio talking about its own craft, never "we are passionate about").
- **Voice in six lines.** Complete connected sentences, never clipped fragments. Plain English a
  ten-year-old follows. One idea per post. Numbers beat adjectives. No em dashes, no "in today's
  fast-paced world", no three-item rhythm padding. He decides what the piece is; the picture serves
  the line.
- **Approved spends.** One AssemblyAI TTS call and one STT call per run, and Flow pictures when the
  browser is available. Anything else is his decision.
- **Hard nos.** Never describe or open an image he supplied unless he asks. Never re-use a rejected
  hook, download or blueprint. Never render before `04-text-check` passed. Never hand over a bare
  URL. Never invent a keyword, a source or a statistic.

Numbers that came from him, written as preferences in `~/workflow/PREFERENCES.md`:

| # | rule |
|---|---|
| P-52 | video pictures come from Google Flow only, through the `google-flow` skill; no image API |
| P-53 | image count comes from cadence (1-2 s per picture, 40-60 for 80 s); 24 per Flow submit, two or three batches on Nano Banana 2.1 |
| P-54 | every prompt is detailed to the pixel: subject, position, what is behind and beside, light, lens, hex palette, type space |
| P-55 | roughly one cut in three carries an overlay, size and colour varying with emotion, never on a face |
| P-56 | SFX chosen to match what happens on screen, licence recorded, mixed under the voice |
| P-57 | agents never read the images |
| P-58 | at most two children in flight; Flow has one tenant, so a child takes the lock and queues |
| P-59 | no silent long commands: timeouts, logs, progress the parent can read |
| P-60 | one critic, text only |
| P-61 | a film has a 15-minute budget, and the orchestrator checks every 2-3 minutes |
| P-62 | faith content is built for the outsider first: no insider vocabulary, Scripture explained in the same breath |
| P-63 | every number, study, quote or story carries a fetched source or a visible `[VERIFY SOURCE: ...]` marker |

---

## 11. The child-agent prompts

Two briefs are reused. Both are copied into the ledger and into `research/<date>-TRACK.md` when used.

### 11a. Independent author (research plus draft, text only)

> You are an independent content creator with full access to this machine. You have not seen any
> other version of this piece and must not go looking for one. Do your own research, then write your
> own draft. Do not ask questions. Do not spawn children.
>
> [the owner's task, word for word, including the runtime, the audience, the required facts, the
> banned list and the check list]
>
> **How to work here:** create `runs/<date>-<slug>/` and write `notes.md` first; then fetch with
> `curl` or python `urllib` (working today: `bls.gov` tables, Wikipedia `api/rest_v1/page/summary` and
> `w/api.php?action=query&prop=extracts`, `r.jina.ai/` in front of any article that refuses, Bible
> Gateway; DuckDuckGo, Bing and Brave serve bot challenges and Semantic Scholar rate-limits, so do not
> fight them); write `research.md` with one row per fact, the URL then the exact quoted sentence;
> mark anything you could not open `[VERIFY SOURCE: detail needed]`; then write `draft.md` with the
> spoken script, the on-screen beats and the scene plan in stickman ink-cartoon, 9:16, bottom 22%
> calm, referencing `assets/personal/stickman-ref.png` without opening it.
>
> Never invent a statistic, date, count, quote or story. Text only: no images, no render, no paid API.
> Reply with the script in full, its word count, the runtime at 200 wpm, and what you verified against
> what you could not.

### 11b. Production child (stages 05 to 09, staying inside the pipeline)

> The run folder is `runs/<id>`. Stages 00 to 04 are already filled. Do NOT touch
> `/data/home/content-studio`, and do not write a new script: the words stay as written.
>
> For each stage in order, open its `GUIDE.md` first, run `bench.py start` when you open it and
> `finish` when its DONE WHEN ticks, run `guard.sh check` before starting, and append the receipt
> line.
>
> Hard rules: Flow only, Nano Banana 2.1, one project, the stickman reference every batch; at most 24
> per submit; never open, screenshot or describe an image or frame (assurance comes from prompts and
> from ffprobe, hashes and counts); AssemblyAI `aai-irwin`, one TTS call and one STT call, then
> 1.15-1.2x if the read is slow; sound is licensed with the URL and licence recorded and `LICENCE.txt`
> written, loudnorm -16 LUFS; one child only, never spawn; 15-minute budget, then stop and write state
> to `08-check/state.md`; you may fix `scenes.json`, never the spoken script.
>
> Report at each stage: stage, artefact path, and anything you could not verify.

### 11c. What a brief must never do

- Never name a model without its provider route (`jarvislabs/gemma-4-31b-it`, not "Gemma").
- Never let a child start without "write the file first" as step 1.
- Never re-brief a running task as a new child: a second segment is a message to the same child.
- Never accept a claim a child says it verified: open the file it fetched and read the quoted row.

---

## 12. The workflow, end to end

1. `./run.sh "the idea in his words"` prints `runs/<id>` and the first folder.
2. `00-brief` — fill `brief.json`; receipt.
3. `01-search` — duplicate check, real queries, 3-8 opened facts; receipt.
4. `02-hooks` — three openers, one chosen, logged; receipt.
5. `03-script` — script, spoken-only text, scenes with cuts and overlays, claims; receipt.
6. `04-text-check` — critic, fact, platform, all three re-run after fixes; `verdict.json`; receipt.
7. `05-voice` — one command, wpm in range, timings; receipt.
8. `06-pictures` — Flow, 24 per batch, reference each batch, prompts to the pixel; receipt.
9. `07-assemble` — guard check, re-time scenes from `stt-words.json`, render with bed and cues,
   ffprobe; receipt.
10. `08-check` — hashes and numbers into `checks.json`; receipt.
11. `09-deliver` — caption, page with real download links, pack, publish, message with the URL,
    `curl -sI` proof, `guard.sh verify`; receipt.
12. Append the topic to `library/topics-log.md`; if he changed anything, a row in
    `learning/corrections.md`; a ledger row if a child did it.

A worked example from 2027-01-01: run `20270101-114734-5-reasons-why-2027-will-be-like-2026-for-320da2`
reached 04 with 379 words at 115 s target, 26 scenes and 73 cuts, then was rewritten twice for
plainness and length and stopped at 04 while two child models were compared on the same brief.

---

## 13. What is still open (be honest with this section)

- **`runs/` is git-ignored.** A run is not in history; only `library/` rows and `learning/` rows are.
  If a run must survive, its script and scene plan need copying into `bench/` or a repo file by hand.
- **Scene timings drift from the voice.** `scenes.json` is written before the audio exists, so a run
  must re-time from `stt-words.json` in `07-assemble`. One run shipped a plan totalling 121.6 s with a
  134.3 s voice, which would have ended 13 s short. The guide says do it; the gate cannot see it.
- **`hooks/guard.sh` checks order, not quality.** A wrong-but-present file passes. Quality is the
  guides plus the critic, and P-60 allows only one text critic, so pictures and films have no critic
  at all.
- **Flow is the bottleneck and it is fragile.** Batches abort mid-submit; a child must confirm the
  folder count before moving on, and the tenant lock (P-58) means one child at a time.
- **Provider routes fail loudly**: a model may be configured and still be unusable (400 parameters,
  402 allowance, 429 at 5/min). A brief that names a model must name its provider route, and a failed
  child is a provider question before it is a prompt question.
- **No finished film yet meets the owner's bar.** The three films in `runs/` were rated 1/10
  (`HANDOFF.md`); they are evidence, not a standard.
- **`TEST.md` has no results yet.** The fresh-agent test is the only real proof the folders teach the
  work, and it has not been run to a pass.
- **Two broken references in `06-pictures/GUIDE.md`:** `scripts/ref_check.py` does not exist (there is
  no `scripts/` folder) and `flow_browser.sh` lives in the `google-flow` skill, not here. A child that
  follows the guide literally will fail to find either.
- **The overlay pass is switched off by default** since 2026-12-31 (`--no-overlays`), so the
  `overlay` block in `scenes.json`, the P-55 rule about one card in three, and the emotion/size/colour
  vocabulary are all currently unused in a render. The data is collected, the film does not show it.
- **`bench/baselines.json` priors are beaten by reality.** The 2027-01-01 report over 12 runs and 4
  delivered videos shows every stage inside budget (slowest median 06-pictures at 3.4 min against
  25), first-pass 1.0 everywhere, gate blocks 0.0, and 15.6 agent-minutes per video-minute against
  the 45 limit. The priors in the file can be replaced with these medians now.
