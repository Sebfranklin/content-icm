# learning — how this repo gets better every run

Nothing here is written at the end of a task. It is written the moment he changes something,
because that moment is the only time the reason is still visible.

## Three files, three jobs

| file | holds | grows |
|---|---|---|
| `corrections.md` | what he changed, in his words, with the draft beside it | every run |
| `voice.md` | before/after pairs: the sentence I wrote, the sentence he wanted | every edit of wording |
| `rules.md` | corrections that happened **twice**, turned into a line the agent obeys | slowly, on purpose |

## The promotion rule

1. He changes something → one row in `corrections.md`: run id, stage, my line, his line, his reason.
2. The same kind of change appears a second time → it moves to `rules.md` as one imperative line
   with `source:` naming the two runs. Delete nothing from `corrections.md`.
3. A rule in `rules.md` that names a stage gets **one** line in that stage's `GUIDE.md`
   saying "see rules.md #n". The guide never restates the rule, so there is only one copy to fix.
4. `CONTEXT.md` is only for what he says out loud as a standing preference. Logged habits stay
   in `rules.md`.

## Why not a database

A rule that cannot be read in the folder it applies to is a rule nobody applies. Plain markdown
in the repo means a fresh agent with no history reads it in one open.
