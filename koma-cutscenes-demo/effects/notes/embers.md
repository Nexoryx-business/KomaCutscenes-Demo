# embers

Put together from layers of several effects. Under each original line stands how it was resized for this demo. Colour and Brightness were changed too.

Original names in the notes: `VFXAssets/Particles/Rig/Part#2`, `Explosion Practice`, `Portal`. How to read the lines and how to resize: `../NOTES.md`.

- **glitch** @Part(Part 1.084,1.877,1.572) — tex `13271935089` · Facing · LE 0 Br 5 · life 1 · Rate 2 · speed 0..1 · drag 2 · size 0:0, 0.474:0.188, 1:0.062 · transp 0:1, 0.254:0.969, 0.289:0, 0.332:0.963, 1:1 · color #3877ff · Z 0.5 · squash 0 > -1.387 · Locked · emitFace Bottom
  - Here: size x 4 and speed x 4, 6 particles
- **the little balls** @Part(Part 1.084,1.877,1.572) — tex `13366474252` · Facing · LE 0 Br 5 · life 1 · Rate 40 · speed 0..1.5 · drag 2 · size 0:0, 0.47:0.015±0.007, 1:0 · transp 0 · color #417aff · emitFace Bottom
  - Here: size x 20 and speed x 20, 6 particles
- **Specs** @Attachment — tex `16171528032` · Facing · LE 1 Br 15 · life 0.5..1 · EmitCount 30 · speed 50..150 · spread 360,-360 · drag 12 · size 0:0, 0.28:0.619±0.3, 1:0 · transp 0 · color #ff7c30 > #ff3e03 · rot -360..360 · rotSpeed -1000..1000 · Z 4
  - Here: size x 6 and speed x 6, 4 particles
- **Stars** @PartEffect1(Part 17.042,0.184,16.498) — tex `18920754055` · Facing · LE 0 Br 10 · life 3.5..3.6 · EmitCount 0, Rate 12.5 · speed 0 · spread 360,360 · size 0.389 > 0 · transp 0 · color #6246ff · rot -360..360 · rotSpeed -50..50 · Z 2 · Box/Volume/InAndOut · Locked
  - Here: size x 1.6 and speed x 1.6, 3 particles
