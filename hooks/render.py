#!/usr/bin/env python3
"""render.py — scenes, motion, transitions, captions and sound into one film.

usage: python3 hooks/render.py runs/<id> [--music runs/<id>/05-voice/audio/music/bed.mp3]
reads : 00-brief/brief.json, 03-script/scenes.json, 06-pictures/scene_NN.jpg,
        05-voice/audio/vo-final.mp3, 05-voice/audio/stt-words.json, optional music/SFX
writes: 07-assemble/out/main.mp4, captions.ass, LICENCE.txt  (--hevc default ship; --p720 / --p360 delivery sizes; no 240p copy)
exit  : 0 done · 2 missing input · 4 ffmpeg failed

A still that sits motionless reads as a dead slide, and a hard cut between two
still frames reads as a slideshow. So every scene gets a slow push or pull, the
cuts are short crossfades, captions are burned from the word timings, and the
voice sits over a licensed bed with the few SFX the run recorded. Nothing here
decides taste: the numbers come from brief.json and scenes.json.
"""
import json, os, subprocess, sys

RATIO = {"9:16": (1080, 1920), "4:5": (1080, 1350), "3:4": (1080, 1440),
         "16:9": (1920, 1080), "1:1": (1080, 1080)}


def sh(*cmd, quiet=True):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        print((r.stderr or r.stdout)[-1200:], file=sys.stderr)
        sys.exit(4)
    return r


def jload(p, default=None):
    try:
        return json.load(open(p, encoding="utf-8"))
    except Exception:
        return default


def dur_of(p):
    return float(sh("ffprobe", "-v", "error", "-show_entries", "format=duration",
                    "-of", "default=nk=1:nw=1", p).stdout.strip() or 0)


def ts(t):
    h = int(t // 3600); m = int(t % 3600 // 60); s = t % 60
    return f"{h}:{m:02d}:{s:05.2f}"


COLORS = {"charcoal": "&H00181B1E", "white": "&H00181B1E", "warm": "&H003CD2FF", "cold": "&H00C86E00",
          "ember": "&H001860E8", "blood": "&H002020E8"}
# white text on bone-white gouache paper is invisible (Franklin: "captions are hidden") —
# every light request is remapped to charcoal ink #1E1B18, the same ink as the line work
SIZES = {"small": 0.035, "medium": 0.055, "large": 0.075, "hero": 0.098}
# place -> (alignment, x fraction, y fraction) of the text's own anchor box.
# \pos is used for every overlay, so a tag can never drift: the animation moves from
# an offset of its OWN anchor back to it, instead of jumping to a hard-coded point
# (the old \move(86,960) put a right-aligned card's right edge at x=86, i.e. off the
# left of the frame, and dropped an "upper left band" card at mid-height over the subject).
PLACE = {"left third": ("4", 0.07, 0.50), "right third": ("6", 0.93, 0.50),
         "lower band": ("2", 0.50, 0.86), "bottom band": ("2", 0.50, 0.90),
         "top band": ("8", 0.50, 0.12), "upper left band": ("7", 0.07, 0.14),
         "upper right band": ("9", 0.93, 0.14), "lower left band": ("1", 0.07, 0.80),
         "lower right band": ("3", 0.93, 0.80)}

def fit_size(txt, base, W):
    """shrink until the line fits inside 86% of the frame width (0.58 is DejaVu Sans Bold at caps)"""
    size = base
    while size > 24 and len(txt) * 0.58 * size > 0.86 * W:
        size = max(24, int(size * 0.9))
    return size


def overlay_events(scenes, holds, W, H):
    """one Dialogue per overlay, timed to its own cut inside the scene

    A card that is on screen for 1.5s reads as a flash — Franklin's "they don't even show".
    So each card is opened on its own cut and held for MIN_HOLD seconds, sliding into the
    tail of its scene and never into the next card's start.
    """
    MIN_HOLD = 2.4
    rows = []                                    # (start, requested end, alignment, x, y, size, colour, anim, text)
    ev, busy, t0, = [], [], 0.0
    for s, hold in zip(scenes, holds):
        ov = s.get("overlay")
        cuts = s.get("cuts") or [{"framing": "wide", "hold": hold}]
        cut_len = hold / len(cuts)
        if ov and str(ov.get("text", "")).strip():
            start = t0 + cut_len * 0.15
            end = t0 + hold - cut_len * 0.1
            size = fit_size(str(ov["text"]), int(H * SIZES.get(ov.get("size", "medium"), 0.055)), W)
            col = COLORS.get(ov.get("color", "white"), COLORS["white"])
            al, xf, yf = PLACE.get(ov.get("place", "lower band"), PLACE["lower band"])
            px, py = int(W * xf), int(H * yf)
            # slide-in travels from 26px right of its anchor, so a right-third card still
            # starts inside the frame (0.93W + 26 < W) and settles on its own edge; \move sets
            # the position itself, so it replaces \pos rather than following it (later tag wins)
            slide = ov.get("anim") == "slide-in"
            place = (f"\\move({px + 26},{py},{px},{py})" if slide else f"\\pos({px},{py})")
            anim = {"pop": "\\fad(120,0)\\fscx80\\fscy80\\t(0,160,\\fscx100\\fscy100)",
                    "slide-in": "\\fad(80,0)",
                    "word-by-word": "\\fad(60,0)",
                    "typewriter": "\\fad(30,0)"}.get(ov.get("anim", "pop"), "\\fad(120,0)")
            txt = str(ov["text"]).replace("\n", " ")
            # every override tag must live inside ONE { } block, otherwise libass prints the
            # bare tags as literal text — the "scrambled" scribble Franklin saw
            rows.append((start, end, al, place, size, col, anim, txt))
        t0 += hold
    film_end = sum(holds)
    for i, (start, end, al, place, size, col, anim, txt) in enumerate(rows):
        end = max(end, start + MIN_HOLD)
        if i + 1 < len(rows):                    # never overrun the next card
            end = min(end, rows[i + 1][0] - 0.15)
        end = min(end, film_end - 0.05)
        ev.append(f"Dialogue: 1,{ts(start)},{ts(end)},Overlay,,0,0,0,,{{{anim}\\an{al}{place}\\fs{size}\\c{col}&}}{txt}")
        busy.append((start, end))              # B-52: caption chunks under a card are skipped
    return ev, busy


def captions(words, out, W, H, extra=(), busy=()):
    chunks, cur, dropped = [], [], 0
    for w in words:
        cur.append(w)
        if len(cur) >= 5 or w["word"][-1] in ".!?" or (w["end"] - cur[0]["start"]) > 2.4:
            chunks.append(cur); cur = []
    if cur:
        chunks.append(cur)
    # B-52: one text at a time — a caption chunk under an overlay is skipped,
    # not stacked top-and-bottom; the spoken words stay in the voice anyway
    def _overlapped(a, b):
        return any(a < e and s < b for s, e in busy)
    kept = []
    for ch in chunks:
        if _overlapped(ch[0]["start"], ch[-1]["end"]):
            dropped += 1
            continue
        kept.append(ch)
    chunks = kept
    # fit each caption chunk: shrink the style font per line if the chunk is wide
    fit = [fit_size("".join(w["word"] + " " for w in ch).strip(), int(H * 0.048), W) for ch in chunks]
    body = [f"""[Script Info]
ScriptType: v4.00+
PlayResX: {W}
PlayResY: {H}
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,DejaVu Sans,{int(H*0.048)},&H0000E6FF,&H00FFFFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,4,2,2,{int(W*0.06)},{int(W*0.06)},{int(H*0.10)},1
Style: Overlay,DejaVu Sans,{int(H*0.055)},&H00FFFFFF,&H00FFFFFF,&H10000000,&H80000000,-1,0,0,0,100,100,0,0,1,5,3,7,{int(W*0.06)},{int(W*0.06)},{int(H*0.10)},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""]
    for i, ch in enumerate(chunks):
        start = ch[0]["start"]
        nxt = chunks[i + 1][0]["start"] if i + 1 < len(chunks) else ch[-1]["end"] + 0.4
        end = min(max(ch[-1]["end"], nxt), ch[-1]["end"] + 0.6)
        line = " ".join(w["word"] for w in ch)   # plain words: the karaoke \k highlight read as scribble
        body.append(f"Dialogue: 0,{ts(start)},{ts(end)},Cap,,0,0,0,,{{\\fs{fit[i]}}}{line.strip()}")   # tag inside braces or it prints literally
    body.extend(extra)
    open(out, "w", encoding="utf-8").write("\n".join(body) + "\n")
    return dropped


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: render.py runs/<id> [--music file] [--hevc] [--p720] [--p360]", file=sys.stderr); return 2
    R = sys.argv[1].rstrip("/")
    music = sys.argv[sys.argv.index("--music") + 1] if "--music" in sys.argv else None
    no_captions = "--no-captions" in sys.argv   # key-phrase cards only, no captions
    no_overlays = "--no-overlays" in sys.argv   # captions only — Franklin 2026-12-31: the cards are not good enough yet, keep the bottom captions
    hevc = "--hevc" in sys.argv               # ships under 25 MB (workflow rule 07-assemble)
    p720 = "--p720" in sys.argv               # Franklin: deliver this film at 720p, not 1080p
    p360 = "--p360" in sys.argv               # Telegram review preview; full 1080p only after he agrees

    brief = jload(f"{R}/00-brief/brief.json", {}) or {}
    scenes = jload(f"{R}/03-script/scenes.json")
    words = jload(f"{R}/05-voice/audio/stt-words.json")
    voice = f"{R}/05-voice/audio/vo-final.mp3"
    if not scenes or not words or not os.path.exists(voice):
        print("RESULT: need scenes.json, stt-words.json and vo-final.mp3 first", file=sys.stderr); return 2

    W, H = RATIO.get(brief.get("ratio", "9:16"), RATIO["9:16"])
    if p720 or p360:
        h = 720 if p720 else 360
        W, H = (W * h // H, h) if H > W else (h, H * h // W)
        W, H = W - W % 2, H - H % 2            # libx264/libx265 refuse odd dimensions
    out = f"{R}/07-assemble/out"
    os.makedirs(out, exist_ok=True)
    gap = 0.45                                   # crossfade length
    total = sum(float(s.get("seconds") or 0) for s in scenes) or 1
    audio_len = dur_of(voice)
    k = audio_len / total                        # stretch to the voice
    holds = [max(0.8, float(s.get("seconds") or 1) * k) for s in scenes]
    holds[-1] += 0.4

    clips, clip_holds = [], []
    for i, (s, hold) in enumerate(zip(scenes, holds)):
        n = int(s["n"])
        src = next((f"{R}/06-pictures/scene_{n:02d}.{e}" for e in ("jpg", "png")
                    if os.path.exists(f"{R}/06-pictures/scene_{n:02d}.{e}")), None)
        if not src:
            print(f"RESULT: missing scene_{n:02d}", file=sys.stderr); return 2
        cuts = s.get("cuts") or [{"framing": "wide", "hold": hold}]
        cut_len = hold / max(1, len(cuts))
        for j, cut in enumerate(cuts):
            clip = f"{out}/clip-{i:03d}-{j}.mp4"
            frame = str(cut.get("framing", "")).lower()
            if "detail" in frame or "close" in frame:      # tighter crop, slow drift
                z = "min(1.18+0.0018*in,1.30)"
            elif "push" in frame:
                z = "min(1.0+0.0016*in,1.10)"
            elif "pull" in frame:
                z = "max(1.10-0.0016*in,1.0)"
            else:                                          # wide: almost still
                z = "min(1.0+0.0007*in,1.05)"
            vf = (f"scale={int(W*1.35)}:{int(H*1.35)}:force_original_aspect_ratio=increase,"
                  f"crop={int(W*1.35)}:{int(H*1.35)},zoompan=z='{z}':d=1:x='iw/2-(iw/zoom/2)':"
                  f"y='ih/2-(ih/zoom/2)':s={W}x{H}:fps=25,setsar=1")
            sh("ffmpeg", "-y", "-threads", "2", "-loop", "1", "-t", f"{cut_len + gap:.3f}", "-i", src,
               "-vf", vf, "-c:v", "libx264", "-preset", "ultrafast", "-crf", "21",
               "-pix_fmt", "yuv420p", clip)
            clips.append(clip)
            clip_holds.append(cut_len)

    # chain the crossfades
    argv = ["ffmpeg", "-y", "-threads", "2"]
    for c in clips:
        argv += ["-i", c]
    filt, prev, acc = [], "[0:v]", clip_holds[0]
    for i in range(1, len(clips)):
        off = acc - gap
        filt.append(f"{prev}[{i}:v]xfade=transition=fade:duration={gap}:offset={off:.3f}[v{i}]")
        prev = f"[v{i}]"
        acc += clip_holds[i]   # the fade overlaps into each clip's own tail: subtracting gap here per clip stole 0.45s x every cut and cut the film to 45.6s against a 73s voice
    ass = f"{out}/captions.ass"
    # captions burn by default again: plain words (no karaoke), charcoal on bone-white — visible in 9:16.
    # --no-captions keeps only the key-phrase cards; --no-overlays keeps only the captions (current default per Franklin).
    extras, busy = ((), ()) if no_overlays else overlay_events(scenes, holds, W, H)
    dropped = captions([] if no_captions else words, ass, W, H, extras, busy)
    filt.append(f"{prev}ass={os.path.abspath(ass)}[vout]")
    silent = f"{out}/silent.mp4"
    sh(*argv, "-filter_complex", ";".join(filt), "-map", "[vout]",
       "-c:v", "libx265" if hevc else "libx264", "-tag:v", "hvc1" if hevc else "avc1",
       "-preset", "veryfast", "-threads", "2", "-crf", "28" if hevc else "22",
       "-pix_fmt", "yuv420p", silent)

    # sound: voice, optional licensed bed, optional SFX cues
    mix_in = ["-i", voice]
    parts = ["[0:a]anull[voice]"]
    idx = 1
    licence = []
    if music and os.path.exists(music):
        mix_in += ["-stream_loop", "-1", "-i", music]
        parts.append(f"[{idx}:a]volume=0.14,atrim=0:{audio_len:.2f}[bed]")
        idx += 1
        licence.append(f"music: {os.path.basename(music)}")
    cues = jload(f"{R}/07-assemble/sfx-cues.json", []) or []
    for i, cue in enumerate(cues):
        p = cue.get("file")
        if not p or not os.path.exists(p):
            continue
        mix_in += ["-i", p]
        parts.append(f"[{idx}:a]adelay={int(float(cue.get('at', 0)) * 1000)}|{int(float(cue.get('at', 0)) * 1000)},"
                     f"volume={cue.get('gain', 0.5)}[sfx{i}]")
        idx += 1
        licence.append(f"sfx: {os.path.basename(p)} ({cue.get('licence', 'recorded in run')})")
    names = ["[voice]"] + (["[bed]"] if any("[bed]" in p for p in parts) else []) + \
            [f"[sfx{i}]" for i in range(len([p for p in parts if p.startswith('[') and 'sfx' in p]))]
    filt2 = ";".join(parts) + f";{''.join(names)}amix=inputs={len(names)}:duration=first:dropout_transition=0," \
                              f"loudnorm=I=-16:TP=-1.5:LRA=11[aout]"
    pre = f"{out}/mixed.m4a"
    sh(*(["ffmpeg", "-y", "-threads", "2"] + mix_in + ["-filter_complex", filt2,
         "-map", "[aout]", "-c:a", "aac", "-b:a", "160k", pre]))

    main = f"{out}/main.mp4"
    sh("ffmpeg", "-y", "-i", silent, "-i", pre, "-map", "0:v", "-map", "1:a",
       "-c:v", "copy", "-c:a", "aac", "-b:a", "160k", "-shortest",
       "-movflags", "+faststart", main)
    # no 240p copy: Franklin does not use it (his call, 2027-01-01)

    open(f"{out}/LICENCE.txt", "w").write("\n".join(licence) + "\n" if licence else
                                          "voice only — no licensed bed or SFX in this run\n")
    for c in clips:
        os.remove(c)
    print("RESULT:", main, round(os.path.getsize(main) / 1e6, 1), "MB", round(dur_of(main), 1), "s",
          f"{len(clips)} cuts from {len(scenes)} images, {gap}s crossfades, "
          f"{dropped} captions skipped under overlays, sound:",
          "voice" + (" + bed" if music else "") + (f" + {len(cues)} sfx" if cues else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
