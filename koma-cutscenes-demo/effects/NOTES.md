# The notes about the effects

How the effects are built, layer by layer, with every number, and how to resize them. One file per effect: `notes/<name of the effect>.md`. Open only the one you need.

These notes come from the 02 - VFX vault. They are copied here, cut down to the 38 effects of this demo. The numbers were read out of open-source effects, see `ABOUT.md` for the makers.

## Resizing

**In a cutscene** the kit does it. The last number is the scale: `self.hit:burst(t, 4, CFrame.new(0, 3, 0), .5)`.

**In Studio, in one call:** put the effect into a Model and use `model:ScaleTo(factor)`.

- `ScaleTo` also scales Beam `Width0/1` and `CurveSize0/1` and ParticleEmitter `Size`, `Speed` and `Acceleration`, so a whole beam + particle effect resizes in one call and keeps its proportions (at 0.45: smoke speed 55 → 24.75, size 8.33 → 3.75, wind acceleration 550 → 247.5). `Drag` is not scaled, and since travel ≈ speed / drag the effect still shrinks with the model.
- `ScaleTo(x)` is absolute against the model's canonical scale, not relative to its current size. Use `clone:ScaleTo(factor * source:GetScale())`.

**By hand,** k times as big, proportions kept:

- Part sizes x k, and child-part offsets from the root x k.
- Every `Attachment.Position` x k.
- Beam `Width0/1` and `CurveSize0/1` x k.
- ParticleEmitter `Size` (value and envelope), `Speed` and `Acceleration` x k.
- Unchanged: `Lifetime`, `Rate`, `TextureLength`, `TextureSpeed`, `Brightness`.

**Slower or faster:** `Lifetime`, `Rate` and `Speed` are changed together, never one alone.

## How to read the lines in `notes/`

`tex` = texture id (`rbxassetid://<id>`) · `(4x4 OneShot)` = flipbook layout and mode · `Facing` / `VelPerp` / `VelPar` / `FacingWorldUp` = `Orientation` (FacingCamera, VelocityPerpendicular, VelocityParallel, FacingCameraWorldUp) · `LE` = LightEmission, `Br` = Brightness, `LI` = LightInfluence · `a > b` = start > end · `t:v` lists = keypoints · `±e` = envelope · `EmitCount / delay / duration` = the `EmitCount` / `EmitDelay` / `EmitDuration` attributes · `Rate n (off)` = `Enabled` false · `Z` = ZOffset · `@Name` = the attachment or part holding the layer · `×N` = N identical layers. Defaults are left out (spread 0, drag 0, acceleration 0, rotation 0, Z 0, Br 1, LI 0, Box emitter, not locked, TimeScale 1).

In the files of this demo `Brightness` is lower than in the notes, because the originals were lit for bright maps and turn white on dark ones.

## Techniques these effects are built from

1. **Flat ground cards.** `Orientation = VelocityPerpendicular`, `Speed = 0.001` (not 0: the card needs a velocity to orient), attachment pointing up. This is how every ground ring, shockwave, crack, ground shade and slash card is made (1,758 emitters). Size grows from 0 to its peak; lifetime 0.2 to 0.75 s for rings, 0.5 to 3 s for cracks.
2. **Streaks.** `Orientation = VelocityParallel` plus `Squash` 1 to 3 stretches a spark, debris chip or speed line along its travel. High speed (40 to 200), drag 3 to 10 so it brakes, size shrinking to 0.
3. **Flipbook OneShot for anything that evolves.** Smoke, fire, slashes, cracks, lightning: 4x4 (sometimes 8x8) sheets in `OneShot` mode play once across the particle lifetime, so lifetime sets the playback speed. `Loop` with `FlipbookStartRandom` is used only for looping auras and fire.
4. **Brightness instead of LightEmission.** Half the layers keep `LightEmission 0` and push `Brightness` to 5, 10, 15, even 100 with `LightInfluence 0`. The colour stays saturated and readable on bright backgrounds; additive `LE 1` is kept for flashes, glows and rings.
5. **Dark copy under bright copy.** The same layer is duplicated: one black or very dark (`LE 0`, lower Z, sometimes transparency 0.9), one coloured and bright on top (higher Z, small Z step like 1 and 1.01). It gives outlines and contrast (`SlashBG` + `SlashMain`, grey + red specs, dark + bright sparks).
6. **ZOffset layering.** Smoke behind (`Z -1` to `-5`), body at 0 to 1, flashes and glows in front (`Z 2` to `15`). Two cards on the same plane get 0.01 to 0.1 of difference to avoid flicker.
7. **Charge-in.** Either negative `Speed` (243 emitters, for example `-131..-150` with VelPar) or a `Sphere` / `Disc` shape with `ShapeInOut = Inward`, often with `TimeScale 0.3` to 0.7, or size curves that shrink to 0. Particles are born on a shell and fly to the centre.
8. **Locked for anything attached.** `LockedToPart = true` on 3,459 emitters: impacts, slashes, auras and orbs all move with their part.
9. **Beat structure with `EmitDelay`.** Layers are grouped on a few delays (0, 0.03, 0.2, 0.3, 1.7...): anticipation, hit, aftermath. `EmitDuration` (for example 0.3) keeps a layer emitting for that long instead of one burst.
10. **Collapsing beams.** A beam is authored at its visible width and carries the attributes `Duration`, `Width0`, `Width1` (the END widths, usually 0) and `EmitDelay`: the runtime tweens the width from the property to the attribute. Without the runtime the beam sits frozen at full size.
11. **Scrolling curved beams** build funnels and limb auras: several beams in a ring, `CurveSize0/1` non zero, `TextureMode = Stretch`, `TextureSpeed` 1 to 5, two or three textures at different speeds and transparencies.
12. **Static shaped beams** build claws and blades: `TextureSpeed 0`, `FaceCamera`, width tapering, transparency fading at both ends, 4 or 5 beams stacked per claw (black outline, colour, light core).
13. **Spin.** Rings, wind and crescents get `RotSpeed` (180 to 400 for discs, 800 to 2,000 for crescents) and a random start `Rotation`.
14. **LightEmission outside 0 to 1.** 716 emitters use a negative value (`-0.3`, `-1`, `-5`, `-10`) and 84 a value above 1 (2 to 5). The docs describe the property between 0 and 1; the engine accepts these values and the packs rely on them for dark or over-bright layers. Not confirmed by eye here: test the look before copying.

## Typical settings per layer type

Medians over all emitters of that type (in brackets the middle half of the values). `n` = EmitCount.

| Layer | Orientation | Texture form | Lifetime | Peak size | Speed | Other | Light | n |
|---|---|---|---|---|---|---|---|---|
| **Spark** (775) | Facing, or VelPar + squash | single image | 1 (0.6 to 1.5) | 1 (0.5 to 3.8), shrinks | 45 (5 to 100) | drag 5, opaque | LE 0 or 1, Br 5 to 15 | 10 |
| **Smoke** (639) | Facing, random rotation | 4x4 or 8x8 OneShot | 1.2 (0.8 to 1.8) | 6.7 (3 to 14), grows | 30 | drag 4, fade in and out | LE 0, Br 1 | 12 |
| **Shockwave** (603) | VelPerp flat card | single or 4x4 | 0.65 (0.35 to 1.2) | 15 (6 to 30), grows from 0 | 0.001 | fade in and out | LE 1 (or 0) | 3 |
| **Wind ring** (555) | VelPerp | single or 4x4 | 0.75 | 18 (10 to 30), grows | about 0 | rotSpeed not 0, fade in and out | LE 1 | 3 |
| **Slash** (483) | VelPerp (VelPar for thrusts) | 4x4 OneShot or single | 0.4 (0.3 to 0.55) | 15 (8 to 24) | 0.001 to 0.1 | rotSpeed, Z 0.4 to 1 | LE 0 + Br 15, or negative LE | 3 |
| **Fire** (471) | Facing or VelPar | 4x4 OneShot | 0.8 | 4 (2 to 10), grows | 25 (6 to 87) | drag 4, locked, squash | LE 0, Br 5 to 10 | 10 |
| **Flash** (385) | Facing or VelPerp | single | 0.35 (0.2 to 0.75) | 15 (6 to 34) | about 0 | Z 2 and more | LE 1 | 3 |
| **Glow** (359) | Facing | single or 4x4 | 1 | 5 (1.6 to 17) | about 0 | locked, fade in and out | LE 1 | 1 |
| **Debris** (349) | VelPar + squash | single | 0.7 | 2.9 | 96 (35 to 213) | drag 5, gravity on a third | LE 0 | 15 |
| **Star / glint** (326) | Facing | single | 1 | 1.25 | about 0 | locked | Br 10 | 1 |
| **Lightning** (250) | Facing or VelPar | 4x4 OneShot | 0.4 (0.25 to 0.65) | 4.8 | 0.1 | spread 360,360, squash | Br 15 to 100 | 3 |
| **Speed lines** (230) | VelPar + squash | single | 0.5 | 6.4 | 50 (up to 180) | drag 3 | LE 0 or 1 | 5 |
| **Crack** (169) | VelPerp flat card | 4x4 OneShot or single | 1 (0.4 to 1.5) | 15 (7.5 to 29) | 0.001 | random rotation | LE 0 (dark) | 1 |
| **Water** (128) | Facing | 4x4 OneShot | 0.9 | 2.1 | varies | | LE 0 or 1 | varies |

## Common mistakes

- **Speed 0 on a VelocityPerpendicular card.** The card has no velocity to orient against. Use 0.001.
- **Copying a texture as a single image when the source uses it as a flipbook** (or the reverse). The notes say it behind the texture: `(4x4 OneShot)`. Set `FlipbookLayout` to match.
- **Raising LightEmission to make a layer brighter.** It washes the colour out on bright maps. Raise `Brightness` with `LightInfluence 0`, keep LE 1 for flashes and glows.
- **One bright layer with no dark layer under it.** The effect loses its shape against a light background. Add the dark copy at a lower ZOffset.
- **Showing a pack beam without its runtime.** It stays frozen at full width, because the collapse is in the attributes.
- **Trusting a negative or above-1 LightEmission blindly.** Outside the documented range: look at the result first.
- **Looking at ground cards from ground level.** Flat cards are invisible edge-on: view from about 30 degrees above.
- **Shipping pack content without checking the licence.** The effects were made by other people, see `ABOUT.md`.
- **Leaving enabled looping emitters in a one-shot effect.** Set `Enabled = false` and put the timing in `EmitCount` / `EmitDelay` / `EmitDuration`.

## Checklist

- [ ] Layers listed (flash, ring, smoke, sparks, cracks, slash card, beams) before choosing textures
- [ ] Texture ids taken from the notes with the right flipbook grid
- [ ] Ground rings, cracks and slashes are VelPerp with speed 0.001
- [ ] Sparks, debris and lines are VelPar with squash, drag 3 to 10, size shrinking to 0
- [ ] Brightness and LightInfluence 0 used for colour, LE 1 only for flashes and glows
- [ ] Dark copy under the bright copy, ZOffset ordered back to front
- [ ] Beats set with `EmitDelay`; one-shot layers disabled with `EmitCount`
- [ ] Beams carry `Duration` / `Width0` / `Width1` when they must collapse
- [ ] Effect looked at in Studio from above before it is called done
- [ ] Pack licence checked before shipping
