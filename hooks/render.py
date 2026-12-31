#!/usr/bin/env python3
"""render.py — turn a content-icm run's scenes, voice and timings into an MP4.

usage: python3 hooks/render.py runs/<id> [--hevc] [--crf 23]
reads : runs/<id>/03-script/scenes.json      [{n,line,picture,seconds}]
        runs/<id>/06-pictures/scene_NN.jpg
        runs/<id>/05-voice/audio/vo-final.mp3
        runs/<id>/05-voice/audio/stt-words.json
        runs/<id>/00-brief/brief.json          (ratio -> frame size)
writes: runs/<id>/07-assemble/out/main.mp4, main-240p.mp4, captions.ass
exit  : 0 done · 2 missing input · 4 ffmpeg failed

Why: the stage used to name no renderer at all, so a fresh agent could not
finish it. This is the smallest thing that cuts on meaning: one still per
scene, each held for its own measured time, captions burned from the STT words.
"""
import argparse, json, os, subprocess, sys, tempfile

RATIO = {"9:16": (1080, 1920), "4:5": (1080, 1350), "3:4": (1080, 1440),
         "16:9": (1920, 1080), "1:1": (1080, 1080)}


def sh(cmd, quiet=True):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print((r.stderr or r.stdout)[-1200:], file=sys.stderr)
        sys.exit(4)
    return r


def load(path, default=None):
    if not os.path.exists(path):
        return default
    try:
        return json.load(open(path, encoding="utf-8"))
    except json.JSONDecodeError:
        return default


def ass_time(t: float) -> str:
    h = int(t // 3600); m = int(t % 3600 // 60); s = t % 60
    return f"{h}:{m:02d}:{s:05.2f}"


def build_ass(words, out_path, width, height):
    """Rolling karaoke: chunks of at most 4 words; the word being spoken is the
    highlight colour, words already spoken are white (ASS \\k semantics).

    Four words, not five, and WrapStyle 0 rather than 2: at a 92 px face a
    five-word chunk on a 1080 wide frame ran past both edges and the caption was
    cut off in the burn-in. Wrapping inside the margins keeps every word on
    screen."""
    chunks, cur = [], []
    for w in words:
        cur.append(w)
        if len(cur) >= 4 or w["word"][-1] in ".!?" or (w["end"] - cur[0]["start"]) > 2.4:
            chunks.append(cur); cur = []
    if cur:
        chunks.append(cur)

    head = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {width}
PlayResY: {height}
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,DejaVu Sans,{int(height * 0.048)},&H0000E6FF,&H00FFFFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,4,2,2,{int(width * 0.06)},{int(width * 0.06)},{int(height * 0.10)},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
    lines = [head]
    for i, ch in enumerate(chunks):
        start = ch[0]["start"]
        nxt = chunks[i + 1][0]["start"] if i + 1 < len(chunks) else ch[-1]["end"] + 0.4
        end = min(max(ch[-1]["end"], nxt), ch[-1]["end"] + 0.6)
        body = "".join("{\\k%d}%s " % (max(1, int((w["end"] - w["start"]) * 100)), w["word"]) for w in ch)
        lines.append(f"Dialogue: 0,{ass_time(start)},{ass_time(end)},Cap,,0,0,0,,{body.strip()}")
    open(out_path, "w", encoding="utf-8").write("\n".join(lines) + "\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("run")
    ap.add_argument("--hevc", action="store_true")
    ap.add_argument("--crf", default="23")
    a = ap.parse_args()
    run = a.run

    brief = load(os.path.join(run, "00-brief", "brief.json"), {}) or {}
    scenes = load(os.path.join(run, "03-script", "scenes.json"))
    words = load(os.path.join(run, "05-voice", "audio", "stt-words.json"))
    audio = os.path.join(run, "05-voice", "audio", "vo-final.mp3")
    if not scenes or not words or not os.path.exists(audio):
        print("RESULT: missing scenes.json, stt-words.json or vo-final.mp3 — run 05-voice first", file=sys.stderr)
        return 2

    width, height = RATIO.get(brief.get("ratio", "9:16"), RATIO["9:16"])
    outdir = os.path.join(run, "07-assemble", "out")
    os.makedirs(outdir, exist_ok=True)

    dur_audio = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                      "-of", "default=nk=1:nw=1", audio],
                                     capture_output=True, text=True).stdout.strip() or 0)
    total = sum(float(s.get("seconds") or 0) for s in scenes) or 1.0
    scale = dur_audio / total if dur_audio else 1.0
    times = [max(0.4, float(s.get("seconds") or 1.0) * scale) for s in scenes]

    pics = []
    for s in scenes:
        n = int(s["n"])
        for ext in ("jpg", "jpeg", "png", "webp"):
            p = os.path.join(run, "06-pictures", f"scene_{n:02d}.{ext}")
            if os.path.exists(p):
                pics.append(p); break
        else:
            print(f"RESULT: no picture for scene {n} (06-pictures/scene_{n:02d}.jpg)", file=sys.stderr)
            return 2

    tmp = tempfile.mkdtemp(prefix="icm-render-")
    clips = []
    for i, (p, d) in enumerate(zip(pics, times)):
        clip = os.path.join(tmp, f"{i:03d}.mp4")
        # slow push-in so a still frame does not read as a dead slide
        # d=1: one output frame per input frame. The loop above supplies the frames,
        # so the clip lasts -t seconds instead of d*seconds (the 225 s bug).
        vf = (f"scale={width*2}:-2,zoompan=z='min(1.08,1+0.0009*in)':d=1:"
              f"x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s={width}x{height}:fps=25,setsar=1")
        sh(["ffmpeg", "-y", "-loop", "1", "-t", f"{d:.2f}", "-i", p, "-vf", vf,
            "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-pix_fmt", "yuv420p", clip])
        clips.append(clip)

    listfile = os.path.join(tmp, "list.txt")
    open(listfile, "w").write("\n".join(f"file '{c}'" for c in clips))

    ass = os.path.join(outdir, "captions.ass")
    build_ass(words, ass, width, height)

    silent = os.path.join(tmp, "silent.mp4")
    sh(["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", listfile, "-c", "copy", silent])

    codec = ["-c:v", "libx265", "-x265-params", "log-level=error", "-tag:v", "hvc1"] if a.hevc else ["-c:v", "libx264", "-preset", "medium"]
    main_mp4 = os.path.join(outdir, "main.mp4")
    sh(["ffmpeg", "-y", "-i", silent, "-i", audio,
        "-vf", f"ass={ass}", *codec, "-crf", str(a.crf), "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "160k", "-shortest", "-movflags", "+faststart", main_mp4])

    sh(["ffmpeg", "-y", "-i", main_mp4, "-vf", f"scale=-2:{240 if height>width else 240}",
        "-c:v", "libx264", "-crf", "30", "-preset", "veryfast", "-c:a", "aac", "-b:a", "64k",
        os.path.join(outdir, "main-240p.mp4")])

    mb = os.path.getsize(main_mp4) / 1e6
    print(f"RESULT: {main_mp4} {dur_audio:.1f}s {width}x{height} {mb:.1f} MB, {len(scenes)} scenes, {len(words)} words")
    return 0


if __name__ == "__main__":
    sys.exit(main())
