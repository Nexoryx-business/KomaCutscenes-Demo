#!/usr/bin/env python3
"""Real recordings, each with its HIT exactly on its moment, mixed into one file.

  python3 sound.py find metal hit                      what there is
  python3 sound.py mix CUES.json --to PROJECT          writes PROJECT/sound/soundtrack.ogg, puts it into Studio's content folder and prints the line for T.Sounds
  python3 sound.py mix CUES.json --to PROJECT --video take.mp4    also PROJECT/sound/with_sound.mp4

CUES.json is a list. "at" is the moment of the hit from T.At, not the start of the file:
  {"at": 4.0, "sound": "explosion_booming_punchy", "level": 1}
  {"at": 4.0, "sound": "impact_deep_boom", "level": 0.9, "speed": 0.8}                  slower = deeper and bigger
  {"at": 3.9, "sound": "energy_vortex", "level": 0.5, "reverse": true, "cut": 1.2}      played backwards it sucks in, only its last 1.2 s
  {"at": 0, "sound": "ambience_soft_breeze", "level": 0.2, "start": true, "length": 6, "fade": 1}   a bed: "at" is where it begins
Also: low / high = keep only below / above so many Hz, pan = -1 left .. 1 right, hit = seconds into the file, if the measured hit is the wrong one.
No music in here on purpose. Needs numpy and ffmpeg."""
import argparse, json, re, subprocess, sys
from pathlib import Path
import numpy as np
from check import content_folder

HERE = Path(__file__).resolve().parent.parent / "sounds"
RATE = 48000


def index():
    return json.loads((HERE / "index.json").read_text(encoding="utf-8"))


def film_length(project):
    line = Path(project) / "Cutscene/Timeline.luau"; m = re.search(r"\bLength = ([\d.]+)", line.read_text(encoding="utf-8")) if line.exists() else None
    return float(m[1]) if m else None


def load(path, c):
    f = [f"aresample={RATE}"]
    if c.get("speed", 1) != 1: f = [f"aresample={RATE}", f"asetrate={round(RATE * c['speed'])}", f"aresample={RATE}"]
    if c.get("high"): f.append(f"highpass=f={c['high']}")
    if c.get("low"): f.append(f"lowpass=f={c['low']}")
    r = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(path), "-af", ",".join(f), "-ac", "2", "-f", "f32le", "-"], capture_output=True)
    if r.returncode: sys.exit(f"{path}: {r.stderr.decode(errors='replace')[-300:]}")
    x = np.frombuffer(r.stdout, np.float32).reshape(-1, 2).copy()
    return x / max(np.abs(x).max(), 1e-6)


def hit_of(x):
    """the first moment that is nearly as loud as the loudest one, then back to where it begins to rise"""
    n = RATE // 200; e = np.sqrt((x[:len(x) // n * n].reshape(-1, n * 2) ** 2).mean(1)); e = np.convolve(e, np.ones(2) / 2, "same"); k = int((e >= e.max() * .6).argmax())
    while k > 0 and e[k - 1] > e.max() * .3: k -= 1
    return k * n / RATE


def mix(cues, to, video, length):
    known = index(); total = length or film_length(to) or max(c["at"] for c in cues) + 4; out = np.zeros((round((total + 1) * RATE), 2), np.float32); rows = []
    for c in cues:
        path = HERE / known[c["sound"]]["file"] if c["sound"] in known else Path(c["sound"])
        if not path.exists(): sys.exit(f"no sound called {c['sound']}. Look with: sound.py find <words>")
        x = load(path, c)
        if c.get("reverse"): x = x[::-1].copy()
        if c.get("cut"): x = x[-round(c["cut"] * RATE):] if c.get("reverse") else x[:round(c["cut"] * RATE)]
        if c.get("length"):  # a bed: repeated with soft joins until it is long enough
            want = round(c["length"] * RATE); j = min(RATE // 2, len(x) // 4); up = np.sqrt(np.linspace(0, 1, j))[:, None]
            while len(x) < want: x = np.r_[x[:-j], x[-j:] * up[::-1] + x[:j] * up, x[j:]]
            x = x[:want]
        hit = 0 if c.get("start") else len(x) / RATE if c.get("reverse") else c.get("hit", hit_of(x)) if "hit" not in c else c["hit"] / c.get("speed", 1)
        fade = min(round(c.get("fade", .02) * RATE), len(x) // 2)
        if fade: ramp = np.linspace(0, 1, fade)[:, None]; x[-fade:] *= ramp[::-1]
        if fade and (c.get("start") or c.get("reverse")): x[:fade] *= ramp
        p = (c.get("pan", 0) + 1) * np.pi / 4; x = x * c.get("level", .7) * np.array([np.cos(p), np.sin(p)], np.float32) * 1.414
        at = round((c["at"] - hit) * RATE)
        if at < 0: x = x[-at:]; at = 0
        x = x[:max(0, len(out) - at)]; out[at:at + len(x)] += x; rows.append(f"{c['at']:6.2f} s  {c['sound']}  (hit {hit:.2f} s into it)")
    top = np.abs(out).max(1); n = RATE // 100; block = np.r_[top, np.zeros(-len(top) % n)].reshape(-1, n).max(1)  # turns down only the loudest moments, so the quiet ones stay loud enough
    drive = 1 / max(np.percentile(block[block > .01], 97) if (block > .01).any() else 1, .5); gain = np.minimum(1, .89 / np.maximum(block * drive, 1e-6))
    gain = np.array([gain[max(0, i - 1):i + 4].min() for i in range(len(gain))]); smooth = np.interp(np.arange(len(out)), np.arange(len(gain)) * n + n / 2, gain)
    out = np.clip(out * drive * smooth[:, None], -.95, .95)[:round(total * RATE)]; tail = min(RATE // 4, len(out)); out[-tail:] *= np.linspace(1, 0, tail)[:, None]
    folder = Path(to) / "sound"; folder.mkdir(parents=True, exist_ok=True); ogg = folder / "soundtrack.ogg"
    r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "6", str(ogg)], input=out.astype(np.float32).tobytes(), capture_output=True)
    if r.returncode: sys.exit(r.stderr.decode(errors="replace")[-300:])
    print("\n".join(rows)); print(f"{len(cues)} sounds -> {ogg}, {total:.1f} s")
    content = content_folder()
    if content:
        base = Path(content) / "cutscene_sound"; base.mkdir(exist_ok=True); number = 1 + max([int(p.stem.rsplit("_", 1)[1]) for p in base.glob("track_*.ogg")] or [0]); (base / f"track_{number}.ogg").write_bytes(ogg.read_bytes())
        print(f'T.Sounds = {{ {{ 0.02, "rbxasset://cutscene_sound/track_{number}.ogg", 1, sync = true }} }}   -- only on this computer. For a published game upload soundtrack.ogg and write its rbxassetid')
    else: print("Studio's content folder was not found: upload soundtrack.ogg and write its rbxassetid into T.Sounds")
    if video:
        mp4 = folder / "with_sound.mp4"; r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", video, "-i", str(ogg), "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", str(mp4)], capture_output=True); print(mp4 if r.returncode == 0 else r.stderr.decode(errors="replace")[-300:])


ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); sub = ap.add_subparsers(dest="do", required=True)
f = sub.add_parser("find"); f.add_argument("words", nargs="*"); m = sub.add_parser("mix"); m.add_argument("cues"); m.add_argument("--to", required=True); m.add_argument("--video"); m.add_argument("--length", type=float); a = ap.parse_args()
if a.do == "mix": mix(json.loads(Path(a.cues).read_text(encoding="utf-8")), a.to, a.video, a.length)
else:
    words = [w.lower() for w in a.words]; found = [(sum(w in (k + " " + " ".join(v["tags"])).lower() for w in words), k, v) for k, v in index().items()]
    for s, k, v in sorted(found, key=lambda q: (-q[0], q[1])):
        if s or not words: print(f"{k:44} {v['seconds']:5.1f} s   {', '.join(v['tags'][:7])}")
