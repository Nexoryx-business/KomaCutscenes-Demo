# blast_shock

Put together from layers of several effects. Under each original line stands how it was resized for this demo. Colour and Brightness were changed too.

Original names in the notes: `VFXAssets/Particles/Kaboom`, `FullMoveAssets/Szl/Arrow/ArrowThingyExplosion`, `IAMATOMIC`, `VFXAssets/Particles/Model#2/StarkkVFX/WindExplosion`. How to read the lines and how to resize: `../NOTES.md`.

- **Shockwave** @Ground Fx — tex `16674688946` · VelPerp · LE 1 Br 2 · life 0..0.65 · EmitCount 10 · speed 0.01 · spread 15,-15 · size 2.084 > 19.692±1.555 · transp 0:1, 0.426:0.106, 1:1 · color #6f91ff · rot -360..360
  - Here: size x 2.6 and speed x 2.6, 2 particles
- **Shockwave** @Ground Fx — tex `16673227008` · VelPerp · LE 0 Br 15 · life 0..0.65 · EmitCount 25 · speed 0.01 · spread 15,-15 · size 2.084 > 19.692±1.555 · transp 0:1, 0.426:0.106, 1:1 · color #6f91ff · rot -360..360
  - Here: size x 3 and speed x 3, 4 particles
- **Shockwave** @Ground Fx — tex `16673281984` · VelPerp · LE 0 Br 15 · life 0..0.65 · EmitCount 25 · speed 0.01 · spread 15,-15 · size 2.084 > 19.692±1.555 · transp 0:1, 0.39:0.639±0.213, 0.632:0.866±0.259, 1:1 · color #6f91ff · rot -360..360
  - Here: size x 3 and speed x 3, 4 particles
- **Shockwave1** @Attachment — tex `15314587909` · VelPerp · LE -0.5 Br 15 · life 0.5 · EmitCount 2 · speed 0.014 · size 0:0, 0.025:15.024, 1:40.864 · transp 0:1, 0.135:0, 0.367:0.581, 0.621:0.863, 1:1 · color 0:#ff2554, 0.495:#2c0707, 1:#ff0000 · rot -360..360 · Z -3
  - Here: size x 1.45 and speed x 1.45, 2 particles
- **Shockwave2** @Attachment — tex `15315925771` · VelPerp · LE -0.5 Br 15 · life 0.5 · EmitCount 2 · speed 0.014 · size 0:0, 0.025:15.024, 1:40.864 · transp 0:1, 0.135:0, 0.338:0, 0.449:0.544, 0.621:0.863, 1:1 · color 0:#ff2554, 0.495:#2c0707, 1:#ff0000 · rot -360..360 · Z 2
  - Here: size x 1.45 and speed x 1.45, 1 particles
- **Shockwave3** @Attachment — tex `73090298247659` (4x4 OneShot) · VelPerp · LE -0.5 Br 15 · life 0.5..0.8 · EmitCount 2 · speed 0.014 · size 34.055 · transp 0 · color 0:#ff8945, 0.31:#5f1018, 0.619:#1a0407, 1:#27080c · rot -360..360
  - Here: size x 1.6 and speed x 1.6, 2 particles
- **Pulse** @Core — tex `14762708319` (4x4 OneShot) · VelPerp · LE 0.8 Br 2 · life 0.15..0.4 · EmitCount 2, Rate 10 · speed 5 · size 0:0, 0.175:48.759±37.192, 0.584:87.307±49.98, 1:97.1±26.719 · transp 0 · color #7d26ff · rot -360..360 · Locked
  - Here: size x 0.44 and speed x 0.44, 2 particles
- **Pulse** @Core — tex `14762708319` (4x4 OneShot) · VelPerp · LE 0.8 Br 2 · life 0.15..0.4 · EmitCount 2, Rate 10 · speed 5 · size 0:0, 0.175:48.759±37.192, 0.584:87.307±49.98, 1:97.1±26.719 · transp 0 · color #7d26ff · rot -360..360 · Locked
  - Here: size x 0.46 and speed x 0.46, 1 particles
- **ParticleEmitter** @K — tex `14910146650` · VelPerp · LE 1 Br 20 · life 0.28..0.66 · EmitCount 1 · speed 0.002 · size 0:0, 0.053:14.379, 0.105:22.929, 0.158:27.584, 0.21:30.588, 0.263:32.723, 0.316:34.326, 0.368:35.57, 0.421:36.555, 0.474:37.345, 0.526:37.982, 0.579:38.496, 0.632:38.909, 0.684:39.238, 0.737:39.496, 0.789:39.691, 0.842:39.834, 0.895:39.929, 0.947:39.983, 1:40 · transp 0:1, 0.096:0.749, 0.796:0.923, 1:1 · color #ffffff · rot -360..60
  - Here: size x 1.5 and speed x 1.5, 1 particles
- **Lightning** @Ground Fx — tex `15463104296` (4x4 OneShot startRandom) · VelPar · LE 0 Br 15 · life 0.15..0.75 · EmitCount 85 · speed 45..110 · spread 360,-360 · drag 10 · size 0:0, 0.258:2.587, 1:3 · transp 0:0.802, 0.318:0.136, 1:0 · color #4b84ff · squash -0.85
  - Here: size x 1.6 and speed x 1.6, 36 particles
