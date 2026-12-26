# flash_big

Put together from layers of several effects. Under each original line stands how it was resized for this demo. Colour and Brightness were changed too.

Original name in the notes: `VFXAssets/Particles/starsplosion`. How to read the lines and how to resize: `../NOTES.md`.

- **Glow2** @Particles(ori 20,0,0) — tex `12160798454` · Facing · LE -1 Br 10 · life 0.3 · EmitCount 1 · speed 0.002 · size 7.5 · transp 0:1, 0.05:0.9, 1:1 · color #000000 · Z -0.1
  - Here: size x 6 and speed x 6, 1 particles
- **Star1** @Particles(ori 20,0,0) — tex `15590535821` · Facing · LE 1 Br 5 · life 0.1 · EmitCount 1 · speed 0.1 · spread 360,360 · drag 10 · size 0:13.86, 0.108:10.386, 0.24:7.32, 0.332:5.505, 0.436:4.125, 0.53:2.672, 0.6:2.531, 0.7:1.758, 0.8:1.082, 0.9:0.494, 1:0, 1:0 · transp 0 · color #ff80f2 · Z 3 · squash 0:0.185, 0.14:-0.235, 0.316:0.019, 1:-0.25
  - Here: size x 3 and speed x 3, 1 particles
- **Star2** @Particles(ori 20,0,0) — tex `8535194548` · Facing · LE 1 Br 10 · life 0.4 · EmitCount 1, delay 0.15 · speed 0.1 · spread 360,360 · drag 10 · size 0:0, 0.047:8.516, 0.149:9.518, 0.251:10.02, 0.351:10.199, 0.471:10.492±0.501, 0.594:9.19, 0.896:0, 1:0 · transp 0 · color #ffca3c · rot -360..360 · rotSpeed -320..320 · Z 0.9
  - Here: size x 3.6 and speed x 3.6, 1 particles
- **Glow** @Particles(ori 20,0,0) — tex `12160798454` · Facing · LE 0 Br 5 · life 0.2 · EmitCount 1, delay 0.15 · speed 0.002 · size 0:0, 0.1:3.846, 0.2:5.061, 0.3:5.838, 0.4:6.385, 0.5:6.782, 0.6:7.071, 0.7:7.274, 0.8:7.408, 0.9:7.48, 1:7.5, 1:7.5 · transp 0:1, 0.05:0.5, 1:1 · color #ff80f2 · Z 0.8
  - Here: size x 5 and speed x 5, 1 particles
- **GlowRing** @Particles(ori 20,0,0) — tex `13450667463` · Facing · LE 1 Br 15 · life 0.8 · EmitCount 1, delay 0.15 · speed 0.051 · spread -360,360 · drag 25 · size 0:0, 0.1:2.32, 0.2:3.279, 0.3:3.942, 0.4:4.432, 0.5:4.8, 0.6:5.074, 0.7:5.271, 0.8:5.402, 0.9:5.476, 1:5.5 · transp 0:1, 0.224:0.716, 0.409:0.893, 0.672:0.989, 1:1 · color 0:#5490ff, 0.737:#905bff, 1:#cf22ff · Z 1.3
  - Here: size x 5 and speed x 5, 1 particles
- **Star3** @Particles(ori 20,0,0) — tex `17733110991` (4x4 OneShot) · Facing · LE 1 Br 5 · life 0.55 · EmitCount 1, delay 0.15 · speed 0.1 · spread 360,360 · drag 10 · size 0:0, 0.1:0.687, 0.2:1.619, 0.3:3.02, 0.4:5.803, 0.5:10.421, 0.6:11.876, 0.7:12.501, 0.8:12.814, 0.9:12.96, 1:13 · transp 0 · color #ff6fad · Z -0.5 · squash -0.15
  - Here: size x 3 and speed x 3, 1 particles
- **reachifyring** @Particles(ori 20,0,0) — tex `17708477042` (4x4 OneShot) · Facing · LE -0.5 Br 5 · life 0.7 · EmitCount 2, delay 0.12 · speed 0.021 · size 0:0, 0.1:2.32, 0.2:3.279, 0.3:3.942, 0.4:4.432, 0.5:4.8, 0.6:5.074, 0.7:5.271, 0.8:5.402, 0.9:5.476, 1:5.5 · transp 0 · color #ff80f2 > #1e6dff · rot -360..360 · Z -2
  - Here: size x 6 and speed x 6, 2 particles
- **Impact** @Particles(ori 20,0,0) — tex `15112965255` · Facing · LE 1 Br 5 · life 0.15 · EmitCount 5, delay 0.15 · speed 0 · size 0:0±0.397, 0.1:3.622±0.397, 0.2:4.813±0.397, 0.3:5.598±0.397, 0.4:6.17±0.397, 0.5:6.603±0.397, 0.6:6.934±0.397, 0.7:7.185±0.397, 0.8:7.368±0.397, 0.9:7.49±0.397, 1:7.547±0.397 · transp 0:0.85, 0.1:0.922, 0.2:0.946, 0.3:0.961, 0.4:0.973, 0.5:0.981, 0.6:0.988, 0.7:0.993, 0.8:0.996, 0.9:0.999, 1:1 · color #ff80f2 · rot -360..360 · rotSpeed -10..10 · Z 1 · TimeScale 0.65
  - Here: size x 4 and speed x 4, 3 particles
- **GlowRing2** @Particles(ori 20,0,0) — tex `13348146849` · Facing · LE 1 Br 10 · life 1 · EmitCount 1, delay 0.15 · speed 0.001 · size 0:0, 0.1:4.38, 0.2:5.614, 0.3:6.338, 0.4:6.802, 0.5:7.105, 0.6:7.298, 0.7:7.413, 0.8:7.473, 0.9:7.497, 1:7.5, 1:7.5 · transp 0:0.25, 0.2:1, 1:1 · color 0:#5490ff, 0.737:#905bff, 1:#cf22ff · Z 1.2
  - Here: size x 4.5 and speed x 4.5, 1 particles
- **reachifyline** @Particles(ori 20,0,0) — tex `15380222206` (4x4 OneShot) · Facing · LE 0 Br 5 · life 0.7 · EmitCount 1, delay 0.2 · speed 0.001 · spread 360,360 · size 0:1.83, 0.18:4.183, 0.504:5.424, 1:5.816 · transp 0:0, 0.1:0.014, 0.2:0.061, 0.3:0.144, 0.4:0.253, 0.5:0.375, 0.6:0.502, 0.7:0.629, 0.8:0.755, 0.9:0.879, 1:1 · color #6767ff · rot 90 · Z 1.5 · squash 0:-0.432, 0.144:-0.082, 0.266:0.268, 0.394:0.568, 0.506:0.928, 0.552:1.488, 0.648:1.568, 0.732:1.658, 0.808:1.758, 0.902:1.868, 1:2 · Locked
  - Here: size x 7 and speed x 7, 1 particles
- **reachifylineglow** @Particles(ori 20,0,0) — tex `15393254529` · Facing · LE 0 Br 8 · life 1.099 · EmitCount 2, delay 0.15 · speed 0 · spread 360,360 · size 6.977 > 4.686 · transp 0:0.438, 0.1:0.769, 0.199:0.825, 0.3:0.819, 0.4:0.875, 0.5:0.89, 0.6:0.934, 0.7:0.965, 0.8:0.985, 0.9:0.997, 1:1 · color #916fff · rot 90 · Z 4 · squash 0.085 > 4.012 · Locked
  - Here: size x 6 and speed x 6, 1 particles
- **lensFlare** @Particles(ori 20,0,0) — tex `14010452821` · Facing · LE 1 Br 10 · life 0.8 · EmitCount 1, delay 0.15 · speed 0.001 · size 0:1.796, 0.298:1.292, 0.678:0.622, 1:0 · transp 0.25 > 1 · color #7889ff · rot 90 · squash 0:-0.128, 0.412:2.033, 1:2.81
  - Here: size x 7 and speed x 7, 1 particles
- **Shards** @Particles(ori 20,0,0) — tex `7046374898` · VelPar · LE 0.4 Br 7 · life 0.25..0.4 · EmitCount 15, delay 0.32 · speed 22.5..45 · spread -360,360 · drag 5.5 · size 0:0, 0.049:1.688±1.575, 1:0 · transp 0 · color #f7d477 · Z 2
  - Here: size x 2.4 and speed x 2.4, 14 particles
- **Shards2** @Particles(ori 20,0,0) — tex `10439119562` · VelPar · LE 0.4 Br 7 · life 0.25..1 · EmitCount 15, delay 0.32 · speed 33.75..56.25 · spread -360,360 · drag 5.5 · size 0:0, 0.049:1±0.75, 1:0 · transp 0 · color #f7d477 · rot 90 · Z 2 · squash 1.3±0.1 > 0
  - Here: size x 2.2 and speed x 2.2, 16 particles
- **Shards3** @Particles(ori 20,0,0) — tex `10439119562` · VelPar · LE 0.4 Br 7 · life 0.34..1 · EmitCount 15, delay 0.32 · speed 33.75..45 · spread -360,360 · drag 7 · size 0:0, 0.049:0.675±0.338, 1:0 · transp 0 · color #f7d477 · rot 90 · Z 2
  - Here: size x 2.2 and speed x 2.2, 14 particles
- **Stars** @Particles(ori 20,0,0) — tex `8535194548` · Facing · LE 1 Br 10 · life 0.34..1.1 · EmitCount 15, delay 0.32 · speed 20..30 · spread -360,360 · drag 7 · size 0:0, 0.049:1±0.7, 1:0 · transp 0:0, 0.199:0, 0.2:1, 0.355:1, 0.356:0, 0.599:0, 0.601:1, 0.797:1, 0.804:0, 1:0 · color #ff80f2 · rot 90 · Z 2
  - Here: size x 2.4 and speed x 2.4, 10 particles
- **specs** @Particles(ori 20,0,0) — tex `13627608693` (4x4 Loop 0fps startRandom) · Facing · LE 0 Br 10 · life 1..2.2 · EmitCount 20, delay 0.32 · speed 3.75..112.5 · spread 360,360 · drag 13 · size 0:0, 0.1:0.3±0.2, 1:0 · transp 0 · color #ff80f2 · rot -360..360 · rotSpeed -360..360 · Z 1.25
  - Here: size x 3.36, speed x 2.4, 26 particles
- **specs** @Particles(ori 20,0,0) — tex `13627608693` (4x4 Loop 0fps startRandom) · Facing · LE 0 Br 10 · life 1..2.2 · EmitCount 20, delay 0.32 · speed 3.75..112.5 · spread 360,360 · drag 13 · size 0:0, 0.1:0.3±0.2, 1:0 · transp 0 · color #ff80f2 · rot -360..360 · rotSpeed -360..360 · Z 1.25
  - Here: size x 2.6 and speed x 2.6, 90 particles
- **specs** @Particles(ori 20,0,0) — tex `13627608693` (4x4 Loop 0fps startRandom) · Facing · LE 0 Br 10 · life 1..2.2 · EmitCount 20, delay 0.32 · speed 3.75..112.5 · spread 360,360 · drag 13 · size 0:0, 0.1:0.3±0.2, 1:0 · transp 0 · color #ff80f2 · rot -360..360 · rotSpeed -360..360 · Z 1.25
  - Here: size x 2.6 and speed x 2.6, 90 particles
