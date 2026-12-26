#!/usr/bin/env python3
"""Looks closely at a short piece of a clip, up to 3 shots and 8 seconds together, so that it can be rebuilt 1:1.

  python3 study_shot.py CLIP.mp4 OUT [--start 12.4] [--seconds 6] [--crop W:H:X:Y] [--every 0.1] [--cuts 1.8,4.2]

Finds the cuts and writes for every shot OUT/shot_N.jpg (pictures with their times, ticks every 10 % on the edges) and OUT/shot_N_fast.jpg (every single frame around the biggest change),
OUT/report.md (brightness, movement, colours) and OUT/SHOT.md: the plan, with all measured numbers in it and the rest for you to fill.
All times count from --start. A cut is wrong or missing? Give the right ones with --cuts. Needs ffmpeg, numpy and Pillow. Nothing leaves this computer."""
import argparse, json, subprocess, sys
for _s in (sys.stdout, sys.stderr): _s.reconfigure(errors="replace")  # Windows: a letter the window can't show must not stop the script
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

LONGEST, SHOTS = 8.0, 3  # the free demo. The full version studies whole videos
W, H = 160, 90


def run(cmd):
    r = subprocess.run(cmd, capture_output=True)
    if r.returncode: sys.exit("ffmpeg failed: " + r.stderr.decode(errors="replace")[-500:])
    return r.stdout


def font(size):
    for p in ("DejaVuSans-Bold.ttf", "Arial Bold.ttf", "arialbd.ttf"):
        try: return ImageFont.truetype(p, size)
        except OSError: pass
    return ImageFont.load_default()


def pictures(a, fps, w, h):
    f = ([f"crop={a.crop}"] if a.crop else []) + [f"fps={fps}", f"scale={w}:{h}:flags=area"]
    raw = run(["ffmpeg", "-loglevel", "error", "-ss", str(a.start), "-t", str(a.seconds), "-i", a.clip, "-vf", ",".join(f), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"])
    return np.frombuffer(raw, np.uint8).reshape(-1, h, w, 3)


def sheet(path, frames, times, cols):
    h, w = frames[0].shape[:2]; pad, top = 8, 26; rows = -(-len(frames) // cols)
    page = Image.new("RGB", (cols * (w + pad) + pad, rows * (h + top + pad) + pad), (24, 25, 28)); d = ImageDraw.Draw(page); f = font(16)
    for k, (p, t) in enumerate(zip(frames, times)):
        x, y = pad + k % cols * (w + pad), pad + k // cols * (h + top + pad); d.text((x, y + 2), f"{t:.3f} s", fill=(235, 235, 235), font=f); page.paste(Image.fromarray(p), (x, y + top))
        for i in range(1, 10):
            n = 12 if i == 5 else 6; px, py = x + w * i // 10, y + top + h * i // 10
            for line in ((px, y + top, px, y + top + n), (px, y + top + h - n, px, y + top + h), (x, py, x + n, py), (x + w - n, py, x + w, py)): d.line(line, fill=(255, 210, 60), width=2)
    page.save(path, quality=90); print(path)


def palette(px, n=6):
    q = px.reshape(-1, 3) // 32; key = q @ np.array([64, 8, 1]); ids, count = np.unique(key, return_counts=True); out = []
    for i in np.argsort(-count)[:n]: c = px.reshape(-1, 3)[key == ids[i]].mean(0); out.append("#%02x%02x%02x %d%%" % (*c.astype(int), round(100 * count[i] / len(key))))
    return ", ".join(out)


def find_cuts(v, change, fps):
    """a cut changes the picture for good, a flash comes back. Something that starts out of the black is not a cut"""
    look = (v - v.mean((1, 2, 3), keepdims=True)) / (v.std((1, 2, 3), keepdims=True) + 6); gap = max(2, round(fps * .12)); cuts = []
    for i in range(2, len(v) - gap):
        around = np.median(np.r_[change[max(1, i - 8):i], change[i + 1:i + 9]]); stays = np.abs(look[i + gap] - look[i - 1]).mean()
        usual = np.median([np.abs(look[j + gap] - look[j - 1]).mean() for j in range(max(1, i - gap - 8), i - gap)] or [0])
        if v[max(0, i - gap):i].mean((1, 2, 3)).min() > 4 and change[i] > max(12, 3 * around + 2, .55 * v[i - 1:i + 1].mean((1, 2, 3)).max()) and stays > .5 and stays > 2.2 * usual and (not cuts or i - cuts[-1] > gap): cuts.append(i)
    return cuts


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("clip"); ap.add_argument("out"); ap.add_argument("--start", type=float, default=0); ap.add_argument("--seconds", type=float, default=LONGEST); ap.add_argument("--crop"); ap.add_argument("--every", type=float, default=.1); ap.add_argument("--cuts"); a = ap.parse_args()
    s = json.loads(run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height,avg_frame_rate", "-of", "json", a.clip]))["streams"][0]
    n, m = s["avg_frame_rate"].split("/"); fps = min(float(n) / float(m or 1), 60); w, h = map(int, a.crop.split(":")[:2]) if a.crop else (s["width"], s["height"]); note = []
    if a.seconds > LONGEST: note.append(f"Only the first {LONGEST:g} seconds: the free demo remakes a short piece, the full version whole videos."); a.seconds = LONGEST
    out = Path(a.out); out.mkdir(parents=True, exist_ok=True)
    v = pictures(a, fps, W, H).astype(np.float32)
    if len(v) < 3: sys.exit("no pictures at this time")
    change = np.r_[0, np.abs(v[1:] - v[:-1]).mean((1, 2, 3))]
    cuts = [round(float(x) * fps) for x in a.cuts.split(",")] if a.cuts else find_cuts(v, change, fps)
    if len(cuts) >= SHOTS: note.append(f"Only the first {SHOTS} shots, up to {cuts[SHOTS - 1] / fps:.2f} s. The full version does every shot of a video."); end = cuts[SHOTS - 1]; v, change, cuts = v[:end], change[:end], cuts[:SHOTS - 1]
    light = (v @ np.array([.2126, .7152, .0722], np.float32)).mean((1, 2)) / 255
    big = pictures(a, fps, 400, max(120, round(400 * h / w / 2) * 2))[:len(v)]; step = max(1, round(a.every * fps)); borders = [0, *cuts, len(big)]; rows, plan = [], []
    for k, (b, e) in enumerate(zip(borders, borders[1:]), 1):
        at = list(range(b, e, step)); sheet(out / f"shot_{k}.jpg", [big[i] for i in at], [i / fps for i in at], 5)
        inside = change.copy(); inside[:b + 1] = 0; inside[e:] = 0; peak = int(np.argmax(inside)); part = list(range(max(b, peak - 8), min(e, peak + 17))); sheet(out / f"shot_{k}_fast.jpg", [big[i] for i in part], [i / fps for i in part], 5)
        peaks = []
        for i in np.argsort(-inside):
            if len(peaks) < 5 and inside[i] > 4 and all(abs(i - j) > fps * .12 for j in peaks): peaks.append(int(i))
        moments = ", ".join(f"{i / fps:.3f}" for i in sorted(peaks)) or "none"; colours = palette(v[b:e][::max(1, (e - b) // 20)].astype(np.uint8), 6)
        rows.append(f"## Shot {k}: {b / fps:.2f} to {e / fps:.2f} s\n\nBiggest changes (hits, flashes, starts): {moments}\n\n| Time | Brightness | Movement | Colours |\n|---|---|---|---|\n" + "\n".join(f"| {i / fps:.2f} | {light[i] * 100:.0f} % | {change[i + (i == b and b > 0):min(i + step, e)].max(initial=0):.0f} | {palette(v[i].astype(np.uint8), 4)} |" for i in at))
        plan.append(f"""## Shot {k}: {b / fps:.2f} to {e / fps:.2f} s

- Measured: brightness {light[b:e].min() * 100:.0f} to {light[b:e].max() * 100:.0f} %, biggest changes at {moments} s
- Colours: {colours}
- Who owns which colour:
- Camera (height, distance, angle, field of view, what it does):
- Light (from where, what is a black shape against it):

| Thing | left edge % | top % | width % | height % | outline, colour, what it does |
|---|---|---|---|---|---|
|  |  |  |  |  |  |

| Person: time | pose | what moves first |
|---|---|---|
|  |  |  |

| Effect | first frame | biggest | last frame | shape, colours, layers from back to front | new drawing every N frames |
|---|---|---|---|---|---|
|  |  |  |  |  |  |
""")
    title = f"{Path(a.clip).name}, from {a.start:g} s, {len(big) / fps:.2f} s long, {fps:g} frames per second, {w} x {h}"
    (out / "report.md").write_text("# " + title + "\n\n" + "".join(x + "\n\n" for x in note) + "\n\n".join(rows) + "\n", encoding="utf-8")
    if not (out / "SHOT.md").exists(): (out / "SHOT.md").write_text(f"# Plan: {title}\n\nFill every empty place from the sheets before you write code. Times count from the start of the piece, so they are also the times of your cutscene. T.Length = {len(big) / fps:.2f}\n\n" + "\n".join(plan) + "\n## Different on purpose\n\nNo music, text, logos, eyes or faces.\n\n## Rounds\n\n| Round | Worst difference | Repaired |\n|---|---|---|\n", encoding="utf-8")
    print("\n".join(note + [f"{len(borders) - 1} shot(s), cuts at: " + (", ".join(f"{c / fps:.2f}" for c in cuts) or "none"), str(out / "report.md"), str(out / "SHOT.md")]))


if __name__ == "__main__": main()
