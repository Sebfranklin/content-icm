# bench — how fast this workflow is, and how often it gets it right first time

Two questions, two numbers: **minutes per stage**, and **did the stage pass without being redone**.
Everything below is measured by `hooks/bench.py`, which writes `runs/<id>/bench.jsonl` as the work
happens, so a benchmark is a by-product of real work, not a separate test harness.

## The five things it measures

| what | how it is measured | why it matters |
|---|---|---|
| stage time | wall clock from `bench.py start` to `bench.py finish` | where the minutes actually go |
| first-pass rate | a stage finished twice counts as redone | reliability: does the guide teach it right the first time |
| gate blocks | `bench.py block` when the guard refuses | where the structure stops an agent, and whether it stops too much |
| artefact weight | bytes each stage leaves in the run | efficiency: is a step producing things twice the size it needs |
| finished video | ffprobe on `07-assemble/out/main.mp4` | the only denominator worth dividing by |

`agent_minutes_per_video_minute` is the headline: how much agent time buys one minute of finished
video. Lower is better; it says nothing about quality, so read it beside first-pass rate.

## What it cannot measure, and why that is stated rather than faked

Tokens and money are the harness's numbers, not the repo's. Put them in this file by hand after a
run if you want them beside the table, with the date and the run id. A benchmark that invents a
token count is worse than one that admits it has none.

## The baseline

`bench/baselines.json` holds a budget in median minutes per stage, a minimum first-pass rate
(0.8) and a maximum of gate blocks per run (2). It was set on 2026-12-31 from the first measured
run plus the old pipeline's behaviour — so it is provisional. After five real runs, replace each
budget with the observed median and say so in the same commit.

## Run it

    python3 hooks/bench.py start  runs/<id> 03-script
    python3 hooks/bench.py block  runs/<id> 07-assemble "verdict.json missing"
    python3 hooks/bench.py finish runs/<id> 03-script
    python3 hooks/bench.py report          # or --json for a machine

The report prints each stage's median, its budget, p90 (the slow tail), first-pass rate, and
`ok` / `OVER` / `redone`. A stage with no data prints `no data` — never an assumed number.
