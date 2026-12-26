# KomaCutscenes, free demo

Cutscenes for Roblox Studio, made by your AI. You write one sentence, it directs, animates, lights, blows things up and puts real sounds under it.

**Watch `full-version-matrix-breach.mp4` first.** That is what the full version made: 46 seconds, all in Roblox, with 621 real 3D meshes. The whole place is in `matrix-breach/`: run `python3 koma-cutscenes-demo/scripts/check.py --matrix` once (or follow `HOW_TO_OPEN.txt`), open `MatrixBreach.rbxlx`, press Play, then **M**.

## Join the Discord

**https://discord.gg/mJ6R5bQaVF**

- Get the latest updates first
- Apply to become a tester
- Talk with the team
- Grab free drops and giveaways
- Get our other free skills, like this one:

### The 1:1 replication skill

Send your AI a picture of a weapon, a pet or almost anything else, and it rebuilds it in Blender as a 3D model for Roblox, as close to 1:1 as it gets. It's free: members unlock it by being active on the Discord.

| Sniper | Rifle | Sword |
|---|---|---|
| <a href="koma-cutscenes-demo/showcase/sniper.jpg"><img src="koma-cutscenes-demo/showcase/sniper.jpg" width="270" alt="Sniper: the picture, the 3D model, and the model with effects"></a> | <a href="koma-cutscenes-demo/showcase/rifle.jpg"><img src="koma-cutscenes-demo/showcase/rifle.jpg" width="270" alt="Rifle: the picture, the 3D model, and the model with effects"></a> | <a href="koma-cutscenes-demo/showcase/sword.jpg"><img src="koma-cutscenes-demo/showcase/sword.jpg" width="270" alt="Sword: the picture, the 3D model, and the model with effects"></a> |

Click a picture to see it big. The 3D models are rendered in Blender.

## What the demo can do

- **Your own cutscene:** up to 10 seconds, one place, one big moment.
- **A 1:1 remake:** a short piece of a video, up to 3 shots and 8 seconds together.
- A character that walks, runs, hits, gets hit and is blown away, with weight.
- The explosion from Matrix Breach, in your colours.
- 38 professional effects, with notes on every layer and how to resize them, 14 finished fight animations and 303 real sounds.

![The 38 effects](koma-cutscenes-demo/effects/preview.jpg)

Try this:

> Use koma-cutscenes-demo. A knight finds a glowing crack in the ground of a dark cave. It opens. 8 seconds, cold blue against orange.

> Use koma-cutscenes-demo. Remake the shot from 0:12 to 0:15 of this clip in Roblox, 1:1: my-clip.mp4

## Install

**Download:** the zip under [Releases](https://github.com/Nexoryx-business/KomaCutscenes-Demo/releases/latest). Unpack it.

1. Put the folder `koma-cutscenes-demo` into the skills folder of your AI. For Claude Code that is `~/.claude/skills/` (Windows: `C:\Users\YOU\.claude\skills\`). Other AIs that can work with files: tell them to read `koma-cutscenes-demo/SKILL.md` first.
2. You need Roblox Studio, Python with `numpy` and `Pillow`, and ffmpeg. [Rojo](https://rojo.space) makes it easier. `python3 scripts/check.py` in the skill folder shows what is missing (on Windows write `python` instead of `python3`).
3. Start a new chat and write what you want to see.

In the finished place: press Play, then **M** to start and **X** to stop.

## Demo and full version

| | Free demo | Full version |
|---|---|---|
| Your own cutscenes | up to 10 seconds, one place | any length, many places, the workflow behind Matrix Breach |
| 1:1 remakes | up to 3 shots, 8 seconds, by eye | whole videos with every cut, camera and movement worked out from the video |
| Professional effects | 38 | 685 |
| Animations | 10 moves and 14 finished animations | 330 animations, and sword fights |
| Meshes | the explosion | everything from Matrix Breach (621), and tools for your own |
| Sounds | 303 | the whole library, about 270 MB, and a sound designer |
| Guides | the basics | fights, colours and contrast, prompts for ChatGPT pictures |

**Good to know:** meshes and sounds are only on your computer. In a published game, or on the computer of a friend, they are missing until you upload them to Roblox. Your AI can explain how.

The demo is not the full version with a lock on it. The rest simply isn't in these files.

Terms: `LICENSE.md`. Whose work is in here: `CREDITS.md`.
