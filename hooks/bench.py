#!/usr/bin/env python3
"""bench.py — time each stage of a run, then say how fast and how reliable it was.

usage:
  python3 hooks/bench.py start  runs/<id> <stage>     before you open that stage's GUIDE.md
  python3 hooks/bench.py finish runs/<id> <stage>     after its DONE WHEN ticks
  python3 hooks/bench.py block  runs/<id> <stage> "reason"   when the gate stopped you
  python3 hooks/bench.py report [--json]              across every run in runs/

What is measured, and what is not:
  measured   wall-clock minutes per stage, first-pass vs redone, gate blocks, files and
             megabytes each stage leaves, finished video seconds, narration words per minute
  not        tokens and money. Those are the harness's numbers, not the repo's; do not fake
             them here. Put them in bench/README.md beside the report if you have them.

exit: 0 ok · 2 bad usage
"""
import argparse, json, os, statistics, sys, time
from datetime import datetime, timezone

STAGES = ["00-brief", "01-search", "02-hooks", "03-script", "04-text-check",
          "05-voice", "06-pictures", "07-assemble", "08-check", "09-deliver"]


def log_path(run: str) -> str:
    os.makedirs(run, exist_ok=True)
    return os.path.join(run, "bench.jsonl")


def emit(run: str, row: dict) -> None:
    row["t"] = datetime.now(timezone.utc).isoformat(timespec="seconds")
    with open(log_path(run), "a", encoding="utf-8") as f:
        f.write(json.dumps(row) + "\n")


def stage_dir_size(run: str, stage: str) -> int:
    total = 0
    for root, _, files in os.walk(os.path.join(run, stage)):
        for fn in files:
            p = os.path.join(root, fn)
            if os.path.exists(p):
                total += os.path.getsize(p)
    return total


def read_run(run: str) -> list[dict]:
    p = log_path(run)
    if not os.path.exists(p):
        return []
    out = []
    for line in open(p, encoding="utf-8"):
        line = line.strip()
        if line:
            out.append(json.loads(line))
    return out


def cmd_start(run, stage):
    emit(run, {"event": "start", "stage": stage, "epoch": time.time()})
    print(f"RESULT: {stage} started")
    return 0


def cmd_finish(run, stage):
    rows = read_run(run)
    starts = [r for r in rows if r.get("stage") == stage and r["event"] == "start"]
    if not starts:
        print(f"RESULT: no start recorded for {stage} — run `bench.py start` first", file=sys.stderr)
        return 2
    secs = time.time() - starts[-1]["epoch"]
    size = stage_dir_size(run, stage)
    emit(run, {"event": "finish", "stage": stage, "seconds": round(secs, 1),
               "files_bytes": size, "epoch": time.time()})
    print(f"RESULT: {stage} finished in {secs/60:.1f} min, {size/1e6:.1f} MB of artefacts")
    return 0


def cmd_block(run, stage, reason):
    emit(run, {"event": "block", "stage": stage, "reason": reason, "epoch": time.time()})
    print(f"RESULT: {stage} blocked — {reason}")
    return 0


def video_seconds(run: str) -> float:
    p = os.path.join(run, "07-assemble", "out", "main.mp4")
    if not os.path.exists(p):
        return 0.0
    import subprocess
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                        "-of", "default=nk=1:nw=1", p], capture_output=True, text=True)
    try:
        return float(r.stdout.strip())
    except ValueError:
        return 0.0


def cmd_report(as_json: bool) -> int:
    runs = sorted(d for d in os.listdir("runs") if os.path.isdir(os.path.join("runs", d))) if os.path.isdir("runs") else []
    per_stage: dict[str, list[float]] = {s: [] for s in STAGES}
    redone: dict[str, int] = {s: 0 for s in STAGES}
    blocks = 0
    finished_runs, total_seconds, total_video = 0, 0.0, 0.0
    size_bytes = 0

    for r in runs:
        run = os.path.join("runs", r)
        rows = read_run(run)
        if not rows:
            continue
        seen = {}
        for row in rows:
            s = row.get("stage")
            if row["event"] == "finish" and s in per_stage:
                per_stage[s].append(row["seconds"] / 60)
                seen[s] = seen.get(s, 0) + 1
                if seen[s] > 1:
                    redone[s] += 1
                size_bytes += row.get("files_bytes", 0)
                total_seconds += row["seconds"] / 60
            elif row["event"] == "block":
                blocks += 1
        v = video_seconds(run)
        if v:
            finished_runs += 1
            total_video += v

    base = {}
    bp = os.path.join("bench", "baselines.json")
    if os.path.exists(bp):
        base = json.load(open(bp, encoding="utf-8"))
    budget = base.get("stage_budget_min", {})

    rows_out = []
    for s in STAGES:
        xs = per_stage[s]
        if not xs:
            rows_out.append({"stage": s, "runs": 0, "median_min": None, "p90_min": None,
                             "first_pass": None, "budget_min": budget.get(s),
                             "over_budget": False})
            continue
        xs_sorted = sorted(xs)
        p90 = xs_sorted[min(len(xs_sorted) - 1, int(round(0.9 * (len(xs_sorted) - 1))))]
        first_pass = 1 - (redone[s] / len(xs))
        rows_out.append({"stage": s, "runs": len(xs), "median_min": round(statistics.median(xs), 1),
                         "p90_min": round(p90, 1), "first_pass": round(first_pass, 2),
                         "budget_min": budget.get(s),
                         "over_budget": bool(budget.get(s)) and statistics.median(xs) > budget[s]})

    runs_seen = max(1, len([r for r in runs if read_run(os.path.join("runs", r))]))
    blocks_per_run = round(blocks / runs_seen, 1)

    summary = {
        "runs_with_bench": len([r for r in runs if read_run(os.path.join("runs", r))]),
        "delivered_videos": finished_runs,
        "agent_minutes_total": round(total_seconds, 1),
        "video_seconds_total": round(total_video, 1),
        "agent_minutes_per_video_minute": round(total_seconds / (total_video / 60), 1) if total_video else None,
        "artefact_mb_total": round(size_bytes / 1e6, 1),
        "gate_blocks": blocks,
        "gate_blocks_max": base.get("gate_blocks_per_run_max"),
        "gate_blocks_per_run": blocks_per_run,
        "gate_blocks_over": bool(base.get("gate_blocks_per_run_max")) and blocks_per_run > base["gate_blocks_per_run_max"],
        "minutes_per_video_over": (
            bool(base.get("agent_minutes_per_video_minute_max") and total_video)
            and (total_seconds / (total_video / 60)) > base["agent_minutes_per_video_minute_max"]),
        "stages": rows_out,
    }
    if as_json:
        print(json.dumps(summary, indent=2))
        return 0

    print(f"benchmark over {summary['runs_with_bench']} run(s), {summary['delivered_videos']} delivered video(s)\n")
    print(f"{'stage':<14}{'runs':>5}{'median':>9}{'budget':>8}{'p90':>8}{'first-pass':>12}  verdict")
    for row in rows_out:
        if row["runs"] == 0:
            print(f"{row['stage']:<14}{'-':>5}{'-':>9}{row['budget_min'] or '-':>8}{'-':>8}{'-':>12}  no data")
        else:
            verdict = "OVER" if row["over_budget"] else "ok"
            if row["first_pass"] is not None and row["first_pass"] < base.get("first_pass_min", 0.8):
                verdict += " / redone"
            print(f"{row['stage']:<14}{row['runs']:>5}{row['median_min']:>9}{row['budget_min']:>8}"
                  f"{row['p90_min']:>8}{row['first_pass']:>12}  {verdict}")
    print(f"\nagent minutes total      {summary['agent_minutes_total']}")
    print(f"finished video seconds   {summary['video_seconds_total']}")
    print(f"minutes per video minute {summary['agent_minutes_per_video_minute']}")
    print(f"artefacts                {summary['artefact_mb_total']} MB")
    print(f"gate blocks per run      {summary['gate_blocks_per_run']}"
          + (f"  (max {summary['gate_blocks_max']})" if summary['gate_blocks_max'] else ""))
    over = []
    if summary["gate_blocks_over"]:
        over.append("too many gate blocks")
    if summary["minutes_per_video_over"]:
        over.append("agent minutes per video minute over budget")
    for row in rows_out:
        if row["over_budget"]:
            over.append(f"{row['stage']} over its time budget")
    print("VERDICT: " + ("; ".join(over) if over else "within budget"))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    for name in ("start", "finish"):
        s = sub.add_parser(name); s.add_argument("run"); s.add_argument("stage")
    b = sub.add_parser("block"); b.add_argument("run"); b.add_argument("stage"); b.add_argument("reason")
    r = sub.add_parser("report"); r.add_argument("--json", action="store_true")
    a = ap.parse_args()

    if a.cmd == "start":
        return cmd_start(a.run, a.stage)
    if a.cmd == "finish":
        return cmd_finish(a.run, a.stage)
    if a.cmd == "block":
        return cmd_block(a.run, a.stage, a.reason)
    return cmd_report(a.json)


if __name__ == "__main__":
    sys.exit(main())
