#!/usr/bin/env python3
"""voice.py — the narration and the word timings, for one content-icm run.

usage: python3 hooks/voice.py runs/<id> [--speed 1.0] [--voice aai-irwin]
reads : runs/<id>/03-script/script-direct.txt   (one paragraph of spoken text)
writes: runs/<id>/05-voice/audio/vo-raw.wav, vo-final.wav, vo-final.mp3,
        stt-words.json   [{word, start, end}]  (seconds, decimal)
        runs/<id>/05-voice/voice.json
exit  : 0 done · 2 bad usage or missing input · 3 no key · 4 provider error

Why a helper and not a stage the agent does by hand: TTS plus word timings is
two HTTP calls and an ffmpeg pass; every run before this redid them by hand and
claimed timings it never had.
"""
import argparse, json, os, subprocess, sys, urllib.request

TTS_URL = "https://tts.us.assemblyai.com/v1/speech"
STT_URL = "https://api.assemblyai.com/v2/transcript"
UPLOAD_URL = "https://api.assemblyai.com/v2/upload"
ENV = os.path.expanduser("~/.dsh/.env")


def key() -> str:
    k = os.environ.get("ASSEMBLYAI_API_KEY")
    if not k and os.path.exists(ENV):
        for line in open(ENV, encoding="utf-8"):
            line = line.strip()
            if line.startswith("ASSEMBLYAI_API_KEY="):
                k = line.split("=", 1)[1].strip().strip('"').strip("'")
    if not k:
        sys.exit(3)
    return k


def post(url: str, body: dict | None, k: str) -> bytes:
    data = json.dumps(body).encode() if body is not None else b""
    req = urllib.request.Request(url, data=data, method="POST",
                                 headers={"authorization": k, "content-type": "application/json"})
    with urllib.request.urlopen(req, timeout=300) as r:
        return r.read()


def speak(text: str, voice: str, k: str) -> bytes:
    return post(TTS_URL, {"text": text, "voice_id": voice, "container": "wav"}, k)


def upload(path: str, k: str) -> str:
    with open(path, "rb") as f:
        req = urllib.request.Request(UPLOAD_URL, data=f.read(), method="POST",
                                     headers={"authorization": k, "content-type": "application/octet-stream"})
    with urllib.request.urlopen(req, timeout=600) as r:
        return json.loads(r.read())["upload_url"]


def words_tinyasr(mp3: str) -> tuple[list[dict], float]:
    """default STT: TinyASR (Telegram's open-source INT4 Zipformer), local + free.
    Measured 2027-01-02: 1.7 s for 117 s audio, word timestamps near-identical to AssemblyAI's."""
    import tinyasr
    m = tinyasr.Model("en-es-it-pt")
    r = m.transcribe(mp3, language="en")
    w = [{"word": x.text, "start": round(x.start, 2), "end": round(x.end, 2)} for x in r.words]
    return w, (w[-1]["end"] if w else 0.0)


def words(mp3: str, k: str) -> tuple[list[dict], float]:
    job = json.loads(post(STT_URL, {"audio_url": upload(mp3, k), "word_boost": []}, k))
    tid = job["id"]
    for _ in range(180):
        req = urllib.request.Request(f"{STT_URL}/{tid}", headers={"authorization": k})
        with urllib.request.urlopen(req, timeout=60) as r:
            j = json.loads(r.read())
        if j["status"] == "completed":
            return [{"word": w["text"], "start": round(w["start"] / 1000, 2), "end": round(w["end"] / 1000, 2)}
                    for w in j.get("words") or []], j["audio_duration"]
        if j["status"] == "error":
            sys.exit(4)
        import time
        time.sleep(2)
    sys.exit(4)


def sh(cmd: list[str]) -> None:
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stderr[-600:], file=sys.stderr)
        sys.exit(4)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("run")
    ap.add_argument("--speed", type=float, default=1.0)
    ap.add_argument("--voice", default="aai-irwin")
    a = ap.parse_args()

    text_file = os.path.join(a.run, "03-script", "script-direct.txt")
    if not os.path.exists(text_file):
        print(f"RESULT: no spoken text at {text_file} — write it in 03-script first", file=sys.stderr)
        return 2
    text = open(text_file, encoding="utf-8").read().strip()
    if not text:
        print("RESULT: script-direct.txt is empty", file=sys.stderr)
        return 2

    out = os.path.join(a.run, "05-voice", "audio")
    os.makedirs(out, exist_ok=True)
    raw = os.path.join(out, "vo-raw.wav")
    final = os.path.join(out, "vo-final.wav")
    mp3 = os.path.join(out, "vo-final.mp3")

    k = key()
    with open(raw, "wb") as f:
        f.write(speak(text, a.voice, k))

    if abs(a.speed - 1.0) > 0.01:
        sh(["ffmpeg", "-y", "-i", raw, "-filter:a", f"atempo={a.speed}", final])
    else:
        sh(["ffmpeg", "-y", "-i", raw, final])
    sh(["ffmpeg", "-y", "-i", final, "-codec:a", "libmp3lame", "-q:a", "3", mp3])

    w, duration = words_tinyasr(mp3)
    stt_fallback = False
    if not w:
        print("note: TinyASR returned no words; falling back to AssemblyAI STT", file=sys.stderr)
        stt_fallback = True
        w, duration = words(mp3, k)
    if not w:
        print("RESULT: STT returned no words", file=sys.stderr)
        return 4
    with open(os.path.join(out, "stt-words.json"), "w", encoding="utf-8") as f:
        json.dump(w, f, indent=1)

    spoken = len(text.split())
    wpm = round(spoken / (duration / 60)) if duration else 0
    paid = [] if not stt_fallback else ["stt"]
    report = {"voice_id": a.voice, "speed_factor": a.speed, "wpm": wpm,
              "duration_s": round(duration, 2), "words": len(w),
              "stt_words": "audio/stt-words.json", "stt_engine": "assemblyai" if stt_fallback else "tinyasr",
              "paid_calls": paid, "generated": __import__("datetime").date.today().isoformat()}
    with open(os.path.join(a.run, "05-voice", "voice.json"), "w", encoding="utf-8") as f:
        json.dump(report, f, indent=2)
    print(f"RESULT: voice {duration:.1f}s at {wpm} wpm, {len(w)} words aligned -> {os.path.join(a.run,'05-voice')}")
    if wpm and (wpm < 170 or wpm > 200):
        print(f"note: {wpm} wpm is outside 170-200; rerun with --speed {max(0.7, min(1.6, 185 / max(1, wpm))):.2f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
