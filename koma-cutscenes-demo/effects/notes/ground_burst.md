# ground_burst

Put together from layers of several effects. Under each original line stands how it was resized for this demo. Colour and Brightness were changed too.

Original names in the notes: `VFXAssets/Particles/Model#2/StarkkVFX/WindExplosion`, `VFXAssets/AxeSlam/AxeSlam/Effects/Handler/Slam`. How to read the lines and how to resize: `../NOTES.md`.

- **Realistic_Contrast** @Ground — tex `13781849388` (4x4 OneShot) · VelPerp · LE 0 Br 10 · life 1 · EmitCount 1 · speed 0.012 · size 0:0, 0.041:22.846, 0.183:23.367, 1:23.276 · transp 0.75 · color #000000 · rot -360..360 · Locked
  - Here: size x 1.9 and speed x 1.9, 1 particles
- **hit** @Impact — tex `16125610617` (4x4 OneShot) · VelPerp · LE -5 Br 155 · life 1.18..1.967 · EmitCount 2 · speed 0 · spread 1,1 · size 0:3.865, 0.1:8.043, 0.2:10.959, 0.3:13.157, 0.4:14.871, 0.5:16.224, 0.6:17.291, 0.7:18.117, 0.8:18.731, 0.9:19.143, 1:19.322 · transp 0:1, 0.15:0, 0.75:0, 1:1 · color #ffffff · rot 0..360 · velInherit 1 · attrs BaseEmitCount=4.05, BaseRate=4.05
  - Here: size x 1.5 and speed x 1.5, 1 particles
- **hitFast** @Impact — tex `17062491705` (4x4 OneShot) · VelPerp · LE -5 Br 155 · life 0.257..0.428 · EmitCount 2 · speed 0.003 · spread 1,1 · size 0:6.224, 0.1:12.953, 0.2:17.649, 0.3:21.19, 0.4:23.95, 0.5:26.129, 0.6:27.847, 0.7:29.178, 0.8:30.167, 0.9:30.83, 1:31.119 · transp 0:1, 0.15:0, 0.75:0, 1:1 · color #ffffff · rot 0..360 · velInherit 1 · attrs BaseEmitCount=4.05, BaseRate=4.05
  - Here: size x 1.2 and speed x 1.2, 1 particles
- **ParticleEmitter** @Ground — tex `13712006632` · VelPerp · LE 1 LI 1 · life 0.15..0.4 · EmitCount 15 · speed 0.001 · size 0:0, 0.1:14.569, 0.2:22, 0.3:25.578, 0.4:27.368, 0.5:28.285, 0.6:28.749, 0.7:28.971, 0.8:29.063, 0.9:29.091, 1:29.095 · transp 0 > 1 · color #ffffff · rot -360..360 · Z 1
  - Here: size x 1.9 and speed x 1.9, 6 particles
- **ParticleEmitter** @Ground — tex `14621031119` (4x4 OneShot) · VelPerp · LE 1 LI 1 · life 0.2..0.8 · EmitCount 15 · speed 0.001 · size 0:0, 0.1:14.569, 0.2:22, 0.3:25.578, 0.4:27.368, 0.5:28.285, 0.6:28.749, 0.7:28.971, 0.8:29.063, 0.9:29.091, 1:29.095 · transp 0 > 1 · color #ffffff · rot -360..360 · Z 1
  - Here: size x 1.8 and speed x 1.8, 3 particles
- **Smoke** @Ground — tex `13414392494` (4x4 OneShot) · Facing · LE 1 · life 0.3..0.5 · EmitCount 50 · speed 174.569..349.137 · spread 0,-180 · drag 10 · acc 0,0,17.457 · size 18.769±4.447 > 0 · transp 0:1, 0.483:0.881, 1:1 · color #ffffff · rot -360..360 · Z 1 · Locked
  - Here: size x 1, 22 particles
- **UpDust** @Ground — tex `9146886834` (8x8 OneShot) · Facing · LE 0 Br 12 · life 1 · EmitCount 12 · speed 40.733..93.103 · spread 360,360 · drag 5 · acc 0,-69.828,0 · size 0:4.626, 0.114:8.096, 0.289:10.891, 0.571:12.24, 1:13.108 · transp 0:1, 0.318:0.481±0.037, 1:1 · color #595959 · rot -180..180 · Disc/Volume/Outward
  - Here: size x 1, 12 particles
- **Dust** @Ground — tex `9146886834` (8x8 OneShot) · Facing · LE 0 Br 7.25 · life 1.1..1.25 · EmitCount 12 · speed 40.733..58.19 · spread 360,360 · drag 7 · size 0:4.626, 0.235:10.023, 0.475:12.688, 0.709:14.461, 1:15.684 · transp 0:1, 0.748:0.415±0.114, 1:1 · color #595959 · rot -180..180 · Z 2.15 · Disc/Volume/Outward
  - Here: size x 1.2 and speed x 1.2, 14 particles
- **Dust** @Ground — tex `11866744589` (4x4 OneShot) · Facing · LE 0 Br 2 · life 0.6..1.35 · EmitCount 33 · speed 69.828..93.103 · spread 0,360 · drag 7 · acc 0,5.819,0 · size 0:4.626, 0.171:9.445, 0.445:13.706, 0.719:16.527, 1:18.003 · transp 0:1, 0.315:0.475±0.037, 1:1 · color #595959 · rot -180..180 · Disc/Volume/Outward
  - Here: size x 1.1 and speed x 1.1, 20 particles
- **Rocks** @Ground — tex `12402297665` (2x2 OneShot) · Facing · LE 0 · life 1..2 · EmitCount 20 · speed 29.095..69.828 · spread 70,70 · acc 0,-58.19,0 · size 0.873±0.873 > 0 · transp 0 · color #ffffff · rot -360..360 · rotSpeed -360..360
  - Here: size x 1, 18 particles
- **Rocks** @Ground — tex `12402297665` (2x2 OneShot) · Facing · LE 0 · life 1..2 · EmitCount 20 · speed 29.095..69.828 · spread 70,70 · acc 0,-58.19,0 · size 0.873±0.873 > 0 · transp 0 · color #ffffff · rot -360..360 · rotSpeed -360..360
  - Here: size x 0.6 and speed x 0.6, 16 particles
- **shards** @Impact — tex `17465313360` (4x4 OneShot) · VelPar · LE -11 Br 15 · life 0.462..0.694 · EmitCount 6 · speed 42.87..222.207 · spread 45,45 · drag 16.894 · size 0:0, 0.299:5.743±1.831, 0.698:0.832±0.803, 1:0 · transp 0 · color #ffffff · squash 0:0, 0.415:-0.938, 1:-1.2 · attrs BaseEmitCount=3.375, BaseRate=12.656
  - Here: size x 1, 10 particles
- **shards** @Impact — tex `120699296593251` (4x4 OneShot) · VelPar · LE 0 Br 15 · life 0.462..0.694 · EmitCount 6 · speed 32.152..78.594 · spread 45,45 · drag 6.495 · size 0:0, 0.299:8.408±2.681, 0.698:1.219±1.176, 1:0 · transp 0 · color #000000 · squash 0:0, 0.415:-0.938, 1:-1.2 · attrs BaseEmitCount=3.375, BaseRate=12.656
  - Here: size x 1.05 and speed x 1.05, 6 particles
