# AGENT — read this whole file, once, before anything else

You are making **one** piece of social content. The work lives in numbered folders.
You follow them in order. You never skip one, and you never invent a stage.

## Seven rules

1. Open only the `GUIDE.md` of the folder you are standing in. Read its `NEXT` line and go there.
   **Every path in every guide is written from the repo root**, never from the stage folder.
2. When the guide names a `.example`, open it before writing that file and copy its shape. Shape is
   not a suggestion: a wrong shape fails the stage, a right one is accepted without discussion.
3. The gate stops skipping, nothing more:

       hooks/guard.sh next runs/<id>            # the only folder you may work in
       hooks/guard.sh check runs/<id> <stage>   # exit 1 means an earlier stage left no file
       hooks/guard.sh verify runs/<id>          # every stage left its file

   **It does not judge quality.** Whether a script is good, a picture right, a caption in budget
   or a pack identical is written in each guide's `DONE WHEN` and judged by a reviewer. If a
   quality rule matters, it goes in the guide — never in a new script.

   When the stage passes its `DONE WHEN`, append one line to `runs/<id>/RECEIPT.md`:
   `07-assemble | done | out/main.mp4 | 2026-12-31`
   A stage with no receipt is a stage that did not happen.
4. **Time yourself, every stage.** `python3 hooks/bench.py start runs/<id> <stage>` when you open
   a guide, `finish` when its `DONE WHEN` ticks, and
   `python3 hooks/bench.py block runs/<id> <stage> "why the gate stopped you"` when it does. The benchmark is
   a by-product of the work, never a separate exercise.
5. **The owner's edits are data.** The moment he rewrites a word, changes a hook or rejects a
   picture, add a row to `learning/corrections.md` in that same turn. Never later, never batched,
   never summarised into "he wanted it softer".
6. **Never open, view or describe an image or a video frame.** Assurance comes from how specific
   the prompt was and from text and code checks (sizes, durations, hashes, word counts). A run
   that is checked by reading pixels is a run that burns the day.
7. Money, messaging a new person, or deleting an original: ask first. Everything else, decide and
   continue.

## The helpers that already exist

Do not build a pipeline. These four are the whole tool floor:

    hooks/guard.sh   the stage gate          hooks/lint.sh    the structure check
    hooks/bench.py   stage timing + report
    hooks/voice.py   speech + word timings   hooks/render.py  scenes + voice -> MP4

## Where you start

    ./run.sh "the idea in his words"

That creates `runs/<date>-<slug>/` and prints the first folder. Then open `00-brief/GUIDE.md`.

## When two files disagree

`CONTEXT.md` (his standing rules) beats `learning/rules.md` (rules learned from runs) beats a
stage guide beats your instinct. Say which one you followed when it matters.

## When you are unsure

Ask **one** short question, then continue. Do not ask a second time, do not ask what a file
contains — open it.
