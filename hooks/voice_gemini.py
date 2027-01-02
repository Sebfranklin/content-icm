#!/usr/bin/env python3
"""voice_gemini.py — the Gemini voice path: Helium drafts, Achird speaks, TinyASR times.

usage: python3 hooks/voice_gemini.py runs/<id> [--speed 1.0]
reads : runs/<id>/03-script/script-direct.txt · runs/<id>/03-script/scenes.json
writes: runs/<id>/05-voice/vo-draft.json (Helium's per-scene draft + emotion styles)
        runs/<id>/05-voice/audio/vo-raw.wav, vo-final.wav, vo-final.mp3, stt-words.json
        runs/<id>/05-voice/voice.json (engine receipt)
exit  : 0 done · 2 bad usage/missing input · 3 no key · 4 provider error

Why: Franklin's rule (2027-01-02) — gemini-helium at high thinking is the main model that
DRAFTS everything (voiceover, video JSON, scripts — it has the creativity for it), emotion
wired per scene from scenes.json in the ICM flow, and Achird (Extended Voice Library,
API-only) speaks it. TinyASR does the word timings. Outputs mirror hooks/voice.py exactly
so render.py never notices the swap.
"""
import argparse, json, os, subprocess, sys, urllib.request

GEM = "https://generativelanguage.googleapis.com/v1beta"
DRAFT_MODEL = "gemini-helium"
TTS_MODEL = "gemini-3.8-flash-tts"
VOICE = "Achird"                      # default male voice (Franklin, 2027-01-02)
ENV = os.path.expanduser("~/.dsh/.env")


def key() -> str:
    k = os.environ.get("GEMINI_API_KEY")
    if not k and os.path.exists(ENV):
        for line in open(ENV, encoding="utf-8"):
            if line.startswith("GEMINI_API_KEY="):
                k = line.split("=", 1)[1].strip().strip('"').strip("'")
    if not k:
        sys.exit(3)
    return k


def call(model: str, body: dict, k: str, tries: int = 4) -> dict:
    last = None
    for t in range(tries):
        try:
            req = urllib.request.Request(
                f"{GEM}/models/{model}:generateContent",
                data=json.dumps(body).encode(),
                headers={"x-goog-api-key": k, "content-type": "application/json"})
            with urllib.request.urlopen(req, timeout=600) as r:
                return json.loads(r.read())
        except urllib.error.HTTPError as e:
            last = e
            if e.code in (429, 500, 503):        # transient: back off and retry
                import time
                time.sleep(10 * (t + 1))
                continue
            raise
    raise last


def draft(script: str, scenes: list, k: str) -> dict:
    """Helium at high thinking drafts the spoken narration: verbatim word stream per scene
    plus a style string per scene (the two-scope rule). Transcript stays verbatim."""
    scene_list = "\n".join(
        f"- scene {s['n']} ({s.get('seconds','?')}s): {s.get('title','')}" for s in scenes)
    prompt = f"""You are directing a voiceover for a {len(scenes)}-scene vertical film.
Draft the final spoken narration from the script below.

Rules:
- Keep the script's facts and wording; polish only for the ear (contractions, rhythm).
- Return ONLY JSON: {{"scenes":[{{"n":<scene n>,"text":"<ALL spoken words during this scene>",
  "style":"<3-8 word delivery direction, e.g. 'warm, building hope' or 'tense, slow, ominous'>"}}]}}
- The script is a continuous spoken flow; the scenes are picture beats under it. Distribute the
  script's sentences across the scenes in order so scene n's "text" is every word spoken while
  scene n is on screen — never split a sentence across scenes, never leave a scene empty.
- A scene lasting N seconds should carry about 2.7 * N words. The full script must be covered
  exactly once, in order.
- Emotion goes in "style" per scene (sustained delivery). Inside "text" you may use ONLY these
  inline tags at exact moments: <pause> <short pause> <long pause> <sigh> <breath> <gasp> <laugh>.
  No stage directions like <shout> — shouting belongs in "style".

Scenes:
{scene_list}

Script:
{script}"""
    d = call(DRAFT_MODEL, {
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"thinkingConfig": {"thinkingLevel": "high"},
                             "responseMimeType": "application/json"},
    }, k)
    raw = d["candidates"][0]["content"]["parts"][0]["text"]
    return json.loads(raw)


def speak(text: str, style: str, k: str) -> bytes:
    """Interactions API (/v1beta/interactions) — the only REST surface that accepts
    speech_metadata style annotations. Returns a WAV; headers stripped for stitching."""
    body = {
        "model": TTS_MODEL,
        "input": [{"type": "user_input", "content": [
            {"type": "text", "text": text,
             "annotations": [{"type": "speech_metadata", "style": style}]}]}],
        "response_format": {"type": "audio"},
        "generation_config": {"speech_config": [{"voice": VOICE}]},
    }
    req = urllib.request.Request(
        f"{GEM}/interactions",
        data=json.dumps(body).encode(),
        headers={"x-goog-api-key": k, "content-type": "application/json"})
    last = None
    d = None
    for t in range(4):
        try:
            with urllib.request.urlopen(req, timeout=600) as r:
                d = json.loads(r.read())
            break
        except urllib.error.HTTPError as e:
            last = e
            if e.code in (429, 500, 503):
                import time
                time.sleep(30 * (t + 1))
                continue
            raise
    if d is None:
        raise last
    return base64.b64decode(d["steps"][0]["content"][0]["data"])


def words_tinyasr(mp3: str) -> tuple:
    import tinyasr
    m = tinyasr.Model("en-es-it-pt")
    r = m.transcribe(mp3, language="en")
    w = [{"word": x.text, "start": round(x.start, 2), "end": round(x.end, 2)} for x in r.words]
    return w, (w[-1]["end"] if w else 0.0)


def words_assembly(mp3: str, k: str) -> tuple:
    """fallback STT (AssemblyAI), same shape as hooks/voice.py"""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import voice as v
    return v.words(mp3, v.key())


def sh(*cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        print((r.stderr or r.stdout)[-800:], file=sys.stderr)
        sys.exit(4)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("run")
    ap.add_argument("--speed", type=float, default=1.0)
    a = ap.parse_args()
    R = a.run.rstrip("/")
    script = open(f"{R}/03-script/script-direct.txt", encoding="utf-8").read().strip()
    scenes = json.load(open(f"{R}/03-script/scenes.json", encoding="utf-8"))
    if not scenes:
        print("RESULT: no scenes in scenes.json", file=sys.stderr)
        return 2
    k = key()
    out = f"{R}/05-voice/audio"
    os.makedirs(out, exist_ok=True)

    # 1. Helium drafts (high thinking)
    d = draft(script, scenes, k)
    lines = d.get("scenes") or []
    if not lines:
        print("RESULT: draft returned no scenes", file=sys.stderr)
        return 4
    json.dump(d, open(f"{R}/05-voice/vo-draft.json", "w"), indent=1)

    # 2. Achird speaks per scene (cached per scene so reruns skip finished ones); concat 24 kHz PCM
    raw = f"{out}/vo-raw.wav"
    pcm_parts = []
    for s in lines:
        cache = f"{out}/scene-{int(s['n']):03d}.wav"
        if os.path.exists(cache) and os.path.getsize(cache) > 1000:
            pcm_parts.append(open(cache, "rb").read())
            continue
        try:
            wav = speak(s["text"], s.get("style", ""), k)
        except Exception as e:
            print(f"note: scene {s['n']} styled TTS failed ({e}); retrying with no style", file=sys.stderr)
            wav = speak(s["text"], "", k)
        open(cache, "wb").write(wav)
        pcm_parts.append(wav)
        import time
        time.sleep(4)                   # stay under the free-tier RPM limit
    header = pcm_parts[0][:44]                      # 44-byte RIFF header from scene 1
    data = b"".join(p[44:] for p in pcm_parts)      # strip headers, concat PCM
    with open(raw, "wb") as f:
        f.write(header + data)

    # 3. speed + mp3, TinyASR timings
    final = f"{out}/vo-final.wav"
    if abs(a.speed - 1.0) > 0.01:
        sh("ffmpeg", "-y", "-i", raw, "-filter:a", f"atempo={a.speed}", final)
    else:
        sh("ffmpeg", "-y", "-i", raw, final)
    mp3 = f"{out}/vo-final.mp3"
    sh("ffmpeg", "-y", "-i", final, "-codec:a", "libmp3lame", "-q:a", 3, mp3)

    stt_fb = False
    try:
        w, duration = words_tinyasr(mp3)
    except Exception as e:
        print(f"note: TinyASR failed ({e}); falling back to AssemblyAI STT", file=sys.stderr)
        stt_fb = True
        w, duration = words_assembly(mp3, k)
    if not w:
        print("RESULT: no words aligned", file=sys.stderr)
        return 4
    json.dump(w, open(f"{out}/stt-words.json", "w"), indent=1)

    spoken = sum(len(s["text"].split()) for s in lines)
    wpm = round(spoken / (duration / 60)) if duration else 0
    report = {"engine": "gemini", "draft_model": DRAFT_MODEL, "voice_id": VOICE,
              "speed_factor": a.speed, "wpm": wpm, "duration_s": round(duration, 2),
              "words": len(w), "scenes": len(lines), "stt_engine": "assemblyai" if stt_fb else "tinyasr",
              "stt_words": "audio/stt-words.json", "paid_calls": ["tts"],
              "generated": __import__("datetime").date.today().isoformat()}
    json.dump(report, open(f"{R}/05-voice/voice.json", "w"), indent=2)
    print(f"RESULT: gemini voice {duration:.1f}s at {wpm} wpm, {len(lines)} scenes "
          f"(Helium draft -> Achird, TinyASR timings) -> {R}/05-voice")
    if wpm and (wpm < 170 or wpm > 200):
        print(f"note: {wpm} wpm outside 170-200; rerun with --speed {max(0.7, min(1.6, 185 / max(1, wpm))):.2f}")
    return 0


import base64

if __name__ == "__main__":
    sys.exit(main())
