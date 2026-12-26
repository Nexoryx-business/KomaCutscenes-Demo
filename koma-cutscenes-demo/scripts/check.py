#!/usr/bin/env python3
"""Says what is missing on this computer. Looks only, installs nothing.

  python3 check.py                       programs, Studio, and whether this folder is complete
  python3 check.py --project PROJECT     also: are the meshes and the sound of this cutscene in Studio right now? They disappear with every Studio update
  python3 check.py --matrix              also: copies the meshes and sounds of matrix-breach/MatrixBreach.rbxlx into Studio's folder, so that you can open and play it

Works without numpy. The other scripts take the place of Studio's folder from here."""
import argparse, glob, importlib, os, re, shutil, subprocess, sys
for _s in (sys.stdout, sys.stderr): _s.reconfigure(errors="replace")  # Windows: a letter the window can't show must not stop the script

SKILL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HOME = os.path.expanduser("~")
PLACES = [os.path.join(os.environ.get("LOCALAPPDATA", "?"), app, "Versions", "*", "content") for app in ("Roblox", "Bloxstrap", "Fishstrap")] + [
    os.path.join(os.environ.get(e, "?"), "Roblox", "Versions", "*", "content") for e in ("ProgramFiles(x86)", "ProgramFiles")] + [
    "/Applications/RobloxStudio.app/Contents/Resources/content", HOME + "/Applications/RobloxStudio.app/Contents/Resources/content",
    HOME + "/.var/app/org.vinegarhq.Vinegar/data/vinegar/versions/*/content", HOME + "/.local/share/vinegar/versions/*/content"]


def content_folder():
    """Studio's content folder, the newest one if there are several. None if there is no Studio"""
    found = [p for t in PLACES for p in glob.glob(t) if os.path.isdir(os.path.join(p, "fonts")) and (os.path.basename(os.path.dirname(os.path.dirname(p))) != "Versions" or glob.glob(os.path.join(os.path.dirname(p), "RobloxStudio*")))]
    return max(found, key=os.path.getmtime) if found else None


def answer(*cmd):
    try: r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=20)
    except (OSError, subprocess.SubprocessError): return None
    return r.stdout.decode(errors="replace") if r.returncode == 0 else None


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--project"); ap.add_argument("--matrix", action="store_true"); ap.add_argument("--content", help="Studio's content folder, if it is not found"); a = ap.parse_args()
    missing = []

    def line(ok, what, why="", need=True):
        print("%-8s %s%s" % ("ok" if ok else "MISSING" if need else "optional", what, "" if ok or not why else "\n         " + why))
        if not ok and need: missing.append(what)

    line(sys.version_info >= (3, 9), "Python %d.%d" % sys.version_info[:2], "the scripts need Python 3.9 or newer: https://www.python.org")
    for module, name, use in (("numpy", "numpy", "meshes, sound and the 1:1 scripts"), ("PIL", "Pillow", "the 1:1 scripts")):
        try: line(True, "%s %s" % (name, importlib.import_module(module).__version__))
        except Exception as e: line(False, name, "for %s. Get it with: %s -m pip install %s   (%s)" % (use, os.path.basename(sys.executable) or "python3", name.lower(), e))
    text = answer("ffmpeg", "-hide_banner", "-encoders")
    line(text is not None, "ffmpeg", "for sound and for looking at videos. Windows: winget install ffmpeg   Mac: brew install ffmpeg   Then open a new window")
    if text is not None:
        line("libvorbis" in text, "ffmpeg can write .ogg", "this ffmpeg was built without libvorbis: sound.py needs the full build")
        line("libx264" in text, "ffmpeg can write .mp4", "without libx264 compare_shot.py makes pictures, but no video", need=False)
        line(answer("ffprobe", "-version") is not None, "ffprobe", "it normally comes together with ffmpeg")
    line(answer("rojo", "--version") is not None, "Rojo", "makes one place file out of the project. Without it the folders are put into Studio by hand or by your AI: https://rojo.space", need=False)

    content = a.content or content_folder()
    line(bool(content), "Roblox Studio", "no folder of Studio found. Open Studio one time, or give the folder with --content")
    if content:
        print("         " + content); line(os.access(content, os.W_OK), "Studio's folder can be written", "the explosion meshes and the sound have to be copied into it")

    for folder, ending, least in (("assets/meshes", ".npz", 22), ("assets/CutsceneKit", ".luau", 15), ("assets/clips", ".luau", 14), ("effects", ".rbxmx", 38), ("sounds", "", 304)):
        n = len([f for f in glob.glob(os.path.join(SKILL, folder, "*" + ending)) if os.path.isfile(f)]); line(n >= least, "%s (%d files)" % (folder, n), "should be at least %d. Download the demo again" % least)

    if a.project and content:
        files = glob.glob(os.path.join(a.project, "Cutscene", "*.rbxmx")) + glob.glob(os.path.join(a.project, "Cutscene", "*.luau")); wanted = set()
        if not files: line(False, "a cutscene in " + a.project, "there is no folder Cutscene in it")
        for f in files:
            with open(f, encoding="utf-8", errors="replace") as x: wanted |= set(re.findall(r"rbxasset://([\w./ -]+\.(?:mesh|ogg|mp3|wav|png))", x.read()))
        gone = sorted(w for w in wanted if not os.path.isfile(os.path.join(content, w)))
        if any(w.endswith(".mesh") for w in gone): line(False, "%d meshes of this cutscene in Studio" % len(gone), "the explosion is invisible. Run meshes.py --to %s again, with the same colours. Usual reason: Studio was updated" % a.project)
        if any(not w.endswith(".mesh") for w in gone): line(False, "the sound of this cutscene in Studio", "it is silent. Run sound.py mix again. Usual reason: Studio was updated")
        if wanted and not gone: line(True, "all %d meshes and sounds of this cutscene are in Studio" % len(wanted))
        if wanted: print("LOOK     They are only on THIS computer. A friend or a published game doesn't see and hear them: references/build.md, \"Only on this computer\"")

    matrix = os.path.join(os.path.dirname(SKILL), "matrix-breach", "mb10")
    if content and os.path.isdir(matrix):
        there = os.path.join(content, "mb10")
        if a.matrix: shutil.copytree(matrix, there, dirs_exist_ok=True); print("copied   " + there)
        n = sum(1 for f in glob.glob(os.path.join(matrix, "**", "*"), recursive=True) if os.path.isfile(f) and not os.path.isfile(os.path.join(there, os.path.relpath(f, matrix))))
        line(n == 0, "Matrix Breach is ready to open", "%d files are not in Studio's folder yet: check.py --matrix copies them. Close Studio first" % n, need=False)
    print("\nEverything that is needed is here." if not missing else "\nStill needed: " + ", ".join(missing)); return 1 if missing else 0


if __name__ == "__main__": sys.exit(main())
