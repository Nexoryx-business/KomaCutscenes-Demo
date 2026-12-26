#!/usr/bin/env python3
"""Puts your remake next to the original, moment by moment, and names the worst ones.

  python3 compare_shot.py CLIP.mp4 TAKE OUT [--start 12.4] [--seconds 6] [--take-start 0] [--every 0.25] [--crop W:H:X:Y] [--take-crop W:H:X:Y]

TAKE = a recording of your cutscene, or a folder with pictures of it named by their second (0.40.png, 1.25.png).
Writes OUT/compare.jpg (original left, yours right, worst first), and with a recording also OUT/side_by_side.mp4 without sound.
Numbers: light, colour and shape, 0 = the same, over 30 = clearly wrong. They find the moments, your eyes decide. Needs ffmpeg, numpy and Pillow."""
import argparse, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from study_shot import LONGEST, font, run

W, H = 480, 270


def grab(source, t, crop):
    """one picture at the second t, made to fit without changing its format"""
    if Path(source).is_dir():
        f = pictures_in(source)[t]; im = Image.open(f).convert("RGB")
        if crop: w, h, x, y = map(int, crop.split(":")); im = im.crop((x, y, x + w, y + h))
        im.thumbnail((W, H)); page = Image.new("RGB", (W, H)); page.paste(im, ((W - im.width) // 2, (H - im.height) // 2)); return np.asarray(page)
    f = ([f"crop={crop}"] if crop else []) + [f"scale={W}:{H}:force_original_aspect_ratio=decrease:flags=area", f"pad={W}:{H}:-1:-1"]
    raw = run(["ffmpeg", "-loglevel", "error", "-ss", f"{max(t, 0):.4f}", "-i", str(source), "-frames:v", "1", "-vf", ",".join(f), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"])
    return np.frombuffer(raw, np.uint8).reshape(H, W, 3) if len(raw) == W * H * 3 else None


def pictures_in(folder):
    found = {}
    for f in Path(folder).iterdir():
        try: found[float(f.stem)] = f
        except ValueError: pass
    return found


def differences(a, b):
    a, b = a.astype(float), b.astype(float); g = np.array([.2126, .7152, .0722]); la, lb = a @ g, b @ g
    small = lambda x: x.reshape(18, H // 18, 32, W // 32, *x.shape[2:]).mean((1, 3))
    light = abs(la.mean() - lb.mean()) / 255 * 100
    ca, cb = small(a), small(b); colour = np.abs((ca - ca.mean(2, keepdims=True)) - (cb - cb.mean(2, keepdims=True))).mean() / 128 * 100
    sa, sb = small(la), small(lb); na, nb = (sa - sa.mean()) / (sa.std() + 6), (sb - sb.mean()) / (sb.std() + 6); shape = min(np.abs(na - nb).mean() / 1.6 * 100, 100)
    return light, colour, shape


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("clip"); ap.add_argument("take"); ap.add_argument("out"); ap.add_argument("--start", type=float, default=0); ap.add_argument("--seconds", type=float, default=LONGEST); ap.add_argument("--take-start", type=float, default=0); ap.add_argument("--every", type=float, default=.25); ap.add_argument("--crop"); ap.add_argument("--take-crop"); a = ap.parse_args()
    a.seconds = min(a.seconds, LONGEST); out = Path(a.out); out.mkdir(parents=True, exist_ok=True); still = Path(a.take).is_dir()
    times = sorted(t for t in pictures_in(a.take) if t <= a.seconds) if still else list(np.arange(a.every / 2, a.seconds, a.every)); rows = []
    for t in times:
        x, y = grab(a.clip, a.start + t, a.crop), grab(a.take, t if still else a.take_start + t, a.take_crop)
        if x is not None and y is not None: d = differences(x, y); rows.append((d[0] + d[1] + d[2], t, d, x, y))
    if not rows: sys.exit("no moment that exists in both. Pictures have to be called by their second, such as 1.25.png")
    rows.sort(key=lambda r: -r[0]); show = rows[:12]; top = 26; page = Image.new("RGB", (2 * W + 24, len(show) * (H + top + 8) + 8), (24, 25, 28)); d = ImageDraw.Draw(page); f = font(16)
    for k, (_, t, n, x, y) in enumerate(show):
        py = 8 + k * (H + top + 8); d.text((8, py + 2), f"{t:.2f} s    light {n[0]:.0f}   colour {n[1]:.0f}   shape {n[2]:.0f}", fill=(235, 235, 235), font=f); page.paste(Image.fromarray(x), (8, py + top)); page.paste(Image.fromarray(y), (W + 16, py + top))
    page.save(out / "compare.jpg", quality=90)
    mean = np.mean([r[2] for r in rows], 0); print(f"{len(rows)} moments. On average: light {mean[0]:.0f}, colour {mean[1]:.0f}, shape {mean[2]:.0f}\nRepair first: " + ", ".join(f"{t:.2f} s ({('light', 'colour', 'shape')[int(np.argmax(n))]})" for _, t, n, _, _ in rows[:3]) + f"\n{out / 'compare.jpg'}")
    if not still:
        def half(i, crop): return f"[{i}:v]" + (f"crop={crop}," if crop else "") + f"fps=30,scale=960:540:force_original_aspect_ratio=decrease,pad=960:540:-1:-1,setsar=1[s{i}]"
        run(["ffmpeg", "-y", "-loglevel", "error", "-ss", str(a.start), "-t", str(a.seconds), "-i", a.clip, "-ss", str(a.take_start), "-t", str(a.seconds), "-i", a.take, "-filter_complex", half(0, a.crop) + ";" + half(1, a.take_crop) + ";[s0][s1]hstack=shortest=1", "-an", "-c:v", "libx264", "-crf", "18", "-pix_fmt", "yuv420p", str(out / "side_by_side.mp4")])
        print(f"{out / 'side_by_side.mp4'}: for you and the person, not for uploading if the clip belongs to somebody else")


if __name__ == "__main__": main()
