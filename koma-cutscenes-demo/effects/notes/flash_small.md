# flash_small

Put together from layers of several effects. Under each original line stands how it was resized for this demo. Colour and Brightness were changed too.

Original names in the notes: `VFXAssets/Particles/Model#4/SlashCombo/Charge`, `WarpFlare`, `VFXAssets/Particles/starsplosion`. How to read the lines and how to resize: `../NOTES.md`.

- **ParticleEmitter** @Attachment — tex `14638171362` · Facing · LE 0 Br 5 · life 0.2 · EmitCount 1, delay 1.3 · speed 0.002 · size 24 > 0 · transp 0 · color #ffffff · rot 0..360 · rotSpeed 300
  - Here: size x 0.4 and speed x 0.4, 1 particles
- **ParticleEmitter** @Attachment — tex `14558343616` · Facing · LE 1 Br 10 · life 0.2 · EmitCount 10, delay 1.3 · speed 0.002 · size 13.65 > 0 · transp 0 · color #ffffff · rot 0..360 · rotSpeed 300
  - Here: size x 0.62 and speed x 0.62, 2 particles
- **flarebright** @Attachment — tex `10598374841` · Facing · LE 1 Br 3 · life 0.1..0.2 · EmitCount 2 · speed 0 · spread 360,360 · drag 15 · size 30 · transp 0 · color 0:#8102ff, 0.47:#0048bc, 1:#b3a9ff · Z 0.2 · squash 0:1.95, 0.47:-1.125, 1:0.6 · Locked · TimeScale 0.75
  - Here: size x 0.33 and speed x 0.33, 1 particles
- **GlowRing** @Particles(ori 20,0,0) — tex `13450667463` · Facing · LE 1 Br 15 · life 0.8 · EmitCount 1, delay 0.15 · speed 0.051 · spread -360,360 · drag 25 · size 0:0, 0.1:2.32, 0.2:3.279, 0.3:3.942, 0.4:4.432, 0.5:4.8, 0.6:5.074, 0.7:5.271, 0.8:5.402, 0.9:5.476, 1:5.5 · transp 0:1, 0.224:0.716, 0.409:0.893, 0.672:0.989, 1:1 · color 0:#5490ff, 0.737:#905bff, 1:#cf22ff · Z 1.3
  - Here: size x 1.1 and speed x 1.1, 1 particles
- **Shards2** @Particles(ori 20,0,0) — tex `10439119562` · VelPar · LE 0.4 Br 7 · life 0.25..1 · EmitCount 15, delay 0.32 · speed 33.75..56.25 · spread -360,360 · drag 5.5 · size 0:0, 0.049:1±0.75, 1:0 · transp 0 · color #f7d477 · rot 90 · Z 2 · squash 1.3±0.1 > 0
  - Here: size x 0.55 and speed x 0.55, 9 particles
- **Glow** @Particles(ori 20,0,0) — tex `12160798454` · Facing · LE 0 Br 5 · life 0.2 · EmitCount 1, delay 0.15 · speed 0.002 · size 0:0, 0.1:3.846, 0.2:5.061, 0.3:5.838, 0.4:6.385, 0.5:6.782, 0.6:7.071, 0.7:7.274, 0.8:7.408, 0.9:7.48, 1:7.5, 1:7.5 · transp 0:1, 0.05:0.5, 1:1 · color #ff80f2 · Z 0.8
  - Here: size x 1, 1 particles
