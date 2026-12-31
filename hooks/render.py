"""render.py — scenes + voice + captions to one MP4, in one ffmpeg call.

usage: python3 hooks/render.py runs/<id>
reads : 00-brief/brief.json, 03-script/scenes.json, 06-pictures/scene_NN.jpg,
        05-voice/audio/vo-final.mp3, 05-voice/audio/stt-words.json
writes: 07-assemble/out/main.mp4, main-240p.mp4, captions.ass, list.txt
exit  : 0 done · 2 missing input · 4 ffmpeg failed

Why one pass: the first version encoded every scene separately, so a 80-second
film meant 24 encodes of 4K stills — twenty minutes on a 4-core box with the
swap in use. A concat list plus one encode does the same film in about twenty
seconds, and a static still needs no camera move to hold attention.
"""
import json, os, subprocess, sys

R = sys.argv[1]
brief = json.load(open(f"{R}/00-brief/brief.json"))
scenes = json.load(open(f"{R}/03-script/scenes.json"))
words = json.load(open(f"{R}/05-voice/audio/stt-words.json"))
audio = f"{R}/05-voice/audio/vo-final.mp3"
out = f"{R}/07-assemble/out"; os.makedirs(out, exist_ok=True)
W, H = {"9:16": (1080, 1920), "4:5": (1080, 1350), "3:4": (1080, 1440),
        "16:9": (1920, 1080), "1:1": (1080, 1080)}.get(brief.get("ratio", "9:16"), (1080, 1920))
dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                            "-of", "default=nk=1:nw=1", audio], capture_output=True, text=True).stdout)
total = sum(float(s.get("seconds") or 0) for s in scenes) or 1
scale = dur / total
lines = []
for s in scenes:
    n = int(s["n"]); hold = max(0.4, float(s.get("seconds") or 1) * scale)
    for ext in ("jpg", "png"):
        p = os.path.abspath(f"{R}/06-pictures/scene_{n:02d}.{ext}")
        if os.path.exists(p): break
    else:
        sys.exit(f"missing scene_{n:02d}")
    lines.append(f"file '{p}'\nduration {hold:.3f}")
lines.append(lines[-1].split("\n")[0])          # concat quirk: repeat last
open(f"{out}/list.txt", "w").write("\n".join(lines) + "\n")

# captions
def ts(t):
    h=int(t//3600); m=int(t%3600//60); s=t%60
    return f"{h}:{m:02d}:{s:05.2f}"
chunks, cur = [], []
for w in words:
    cur.append(w)
    if len(cur) >= 4 or w["word"][-1] in ".!?" or (w["end"] - cur[0]["start"]) > 2.4:
        chunks.append(cur); cur = []
if cur: chunks.append(cur)
ass = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {W}
PlayResY: {H}
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,DejaVu Sans,{int(H*0.048)},&H0000E6FF,&H00FFFFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,4,2,2,{int(W*0.06)},{int(W*0.06)},{int(H*0.10)},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
for i, ch in enumerate(chunks):
    start = ch[0]["start"]
    nxt = chunks[i+1][0]["start"] if i+1 < len(chunks) else ch[-1]["end"] + 0.4
    end = min(max(ch[-1]["end"], nxt), ch[-1]["end"] + 0.6)
    body = "".join("{\\k%d}%s " % (max(1, int((w["end"]-w["start"])*100)), w["word"]) for w in ch)
    ass += f"Dialogue: 0,{ts(start)},{ts(end)},Cap,,0,0,0,,{body.strip()}\n"
open(f"{out}/captions.ass", "w").write(ass)

cmd = ["ffmpeg", "-y", "-threads", "2", "-f", "concat", "-safe", "0", "-i", f"{out}/list.txt",
       "-i", audio, "-vf",
       f"scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},fps=25,ass={os.path.abspath(out+'/captions.ass')}",
       "-c:v", "libx264", "-preset", "ultrafast", "-crf", "23", "-threads", "2", "-pix_fmt", "yuv420p",
       "-c:a", "aac", "-b:a", "160k", "-shortest", "-movflags", "+faststart", f"{out}/main.mp4"]
r = subprocess.run(cmd, capture_output=True, text=True)
if r.returncode: sys.exit(r.stderr[-800:])
subprocess.run(["ffmpeg", "-y", "-threads", "2", "-i", f"{out}/main.mp4", "-vf", "scale=-2:240",
                "-c:v", "libx264", "-preset", "ultrafast", "-crf", "30", "-c:a", "aac", "-b:a", "64k",
                f"{out}/main-240p.mp4"], capture_output=True)
print("RESULT:", f"{out}/main.mp4", round(os.path.getsize(f"{out}/main.mp4")/1e6, 1), "MB",
      "duration", subprocess.run(["ffprobe","-v","error","-show_entries","format=duration",
      "-of","default=nk=1:nw=1",f"{out}/main.mp4"],capture_output=True,text=True).stdout.strip())
