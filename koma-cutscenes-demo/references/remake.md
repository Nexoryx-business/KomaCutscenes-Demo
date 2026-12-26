# 1:1: a short piece of a clip

Up to 3 shots and 8 seconds together. There is a reference here, so don't ask for pictures and don't invent anything: look closely instead. Work from numbers. "A fast flash" is an opinion, "white for 0.04 s at 2.31 s" can be built.

## 1. Study it

```bash
python3 scripts/study_shot.py CLIP.mp4 study --start 12.4 --seconds 6
```

Black bars, watermarks or burned-in text go away with `--crop W:H:X:Y`. Then look at every sheet: `shot_N.jpg` (yellow ticks: every 10 % of the picture) and `shot_N_fast.jpg` (every single frame around the biggest change). Does a sheet show two different pictures? Then a cut was missed: run it again with `--cuts 1.8,4.2`. Longer clip, or more shots? Take the best 8 seconds.

## 2. Fill the plan

`study/SHOT.md` is already there with times, brightness and colours. Fill every empty place **before any code**. What is hard to see belongs in it, not only what is easy: what moves first, what is black, which frame is the last one of a flash.

**From percent to studs.** At the distance d the camera sees `2 x d x tan(field of view / 2)` studs of height. A person of 5 studs that fills 40 % of the height is in a picture of 12.5 studs: with a field of view of 50 that is a distance of 13.4. So choose the field of view, take the size of the person or the main thing, and the distance follows. Do this for every shot, first picture and last picture.

**Movement.** From `shot_N_fast.jpg` write the time of these five pictures: end of the wind-up, last one before the hit, the hit, end of the stop, standing again. The number of frames between them is the character of the movement, take it over exactly. For each one note chest, both arms, both legs, how far the feet are apart.

**Drawn or smooth?** If a picture stays the same for two or three frames, the original is drawn on twos or threes. Then effects and person jump at the same rate, `U.step(t, 12)`, and only the camera is smooth.

## 3. Build it, in this order

| Round | What | Good enough when |
|---|---|---|
| 1 | `T.Length`, `T.Shots` with the cuts and cameras, big shapes as plain blocks | the outline of the big things covers the original |
| 2 | sky, ground, light, colours, black | small and blurred, both pictures look the same |
| 3 | the person, with the five times | the black outline is the same in all five |
| 4 | effects, from the back to the front | first, biggest and last frame fit |
| 5 | shakes, flashes, small things, sound | |

What you see, and what makes it in this kit:

| In the clip | Here |
|---|---|
| hard bright blade or star with a glowing edge | `S.burst`, `S.shard`, `S.extrude`, no material |
| lightning, cracks | `S.bolt`, `S.crack`, several of them in `stage:flip`, a new one every 2 or 3 frames |
| ring that races out | `S.ring` with `live = true`, or `Fx.stack` with `ring` |
| explosion | `Blast`, or one of the finished effects in `effects.md` |
| anime smoke, black ink | `Fx.stack` with `ink` and `smoke` |
| speed lines | `S.streaks`, `speed_lines` |
| trail of a hand or a weapon | `Fx.trail`, `Fx.slash` |
| a wall or the sky that breaks | `S.shatter` |
| flash, black frame, black bars | `T.Screen` |
| wide cinema picture | `bars = 1 - 1.778 / format`, for 2.39:1 that is 0.26 |

## 4. Compare

Record your cutscene, or freeze it at a few times (`build.md`) and save the pictures as `0.40.png`, `1.25.png` and so on in one folder. Then:

```bash
python3 scripts/compare_shot.py CLIP.mp4 TAKE.mp4 compare --start 12.4 --seconds 6 --take-start 1.1
```

`compare.jpg` has the original on the left, yours on the right, the worst moment first. Repair the biggest difference, in this order: time of the cut, camera and size in the picture, amount of black, outline of the main effect, colour, details. Write every round into the table in `SHOT.md`. At least four rounds, and always look at the worst moment, never at the average. Small things at the edge don't matter as long as something in the middle is wrong.

## Rules

Own sounds from `sound.md`, timed to the picture. Leave out music, text, logos, eyes and faces. No frames, sounds or textures of the original go into the game. If the clip belongs to somebody and they want to publish the remake, say one time that figures and logos from a series belong to someone.

## What this demo can't do

It gives a good remake of a short piece, made by eye and with a few numbers. Whole videos, a camera that is worked out from the picture, movement that is traced from the video, patterns traced from the ground and the check of every single frame are in the full version. If they ask for that, say it in one line and make the best 8 seconds.
