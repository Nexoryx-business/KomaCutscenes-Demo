#!/usr/bin/env python3
"""Makes a project folder that is ready to be filled: kit, empty cutscene, finished effects and animations, and the explosion in your colours.

  python3 new_project.py PROJECT --main 5ac8ff --second ff7828

main = the colour of the place and its power, second = its opposite. Needs numpy. Change the colours later: change T.Pal in Cutscene/Timeline.luau and run meshes.py again."""
import argparse, re, shutil
from pathlib import Path
import meshes

SKILL = Path(__file__).resolve().parent.parent

ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument("project"); ap.add_argument("--main", type=meshes.hexcolor, default="5ac8ff"); ap.add_argument("--second", type=meshes.hexcolor, default="ff7828")
ap.add_argument("--content", help="Studio's content folder, if it is not found"); a = ap.parse_args()
to = Path(a.project)
if (to / "Cutscene").exists():
    raise SystemExit(f"{to / 'Cutscene'} exists already, nothing was changed")
to.mkdir(parents=True, exist_ok=True)
for name in ("CutsceneKit", "Cutscene"):
    shutil.copytree(SKILL / "assets" / name, to / name, dirs_exist_ok=True)
for name in ("Client.client.luau", "default.project.json"):
    shutil.copy(SKILL / "assets" / name, to / name)
library = to / "Cutscene/Library"; library.mkdir()
for f in sorted((SKILL / "effects").glob("*.rbxmx")):
    shutil.copy(f, library / f.name)
clips = to / "Cutscene/Clips"; clips.mkdir()
for f in sorted((SKILL / "assets/clips").glob("*.luau")):
    shutil.copy(f, clips / f.name)
line = to / "Cutscene/Timeline.luau"; text = line.read_text(encoding="utf-8")
for key, color in (("main", a.main), ("second", a.second)):
    text = re.sub(rf"\b{key} = rgb\([^)]*\)", f"{key} = rgb({', '.join(str(int(color[i:i + 2], 16)) for i in (0, 2, 4))})", text, count=1)
line.write_text(text, encoding="utf-8")
meshes.pack(to, a.main, a.second, a.content)
print(f"ready: {to}\nnext: fill Cutscene/Timeline.luau and Cutscene/Scenes, then: rojo build {to / 'default.project.json'} -o {to / 'Cutscene.rbxlx'}")
