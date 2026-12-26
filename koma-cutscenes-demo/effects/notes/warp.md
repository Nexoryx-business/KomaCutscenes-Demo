# warp

Put together from layers of several effects. Under each original line stands how it was resized for this demo. Colour and Brightness were changed too.

Original names in the notes: `Portal`, `VFXAssets/Particles/Electric Thingys`, `Textures/Flipbooks/MagicLines`. How to read the lines and how to resize: `../NOTES.md`.

- **CircleCenter3** @Effects — tex `124649184587590` · VelPerp · LE 1 Br 100 · life 1.001 · EmitCount 0, Rate 10 · speed 0.014 · size 12.825 · transp 0 · color #304cff · rot -500..500 · rotSpeed 360 · Z -1 · Locked · TimeScale 0.7
  - Here: size x 0.62 and speed x 0.62, 2 particles
- **CircleCenter2** @Effects — tex `137616452433379` · VelPerp · LE 1 Br 10 · life 1.001 · EmitCount 0, Rate 3 · speed 0.014 · size 0:7.329, 0.1:7.936, 0.2:8.386, 0.3:8.727, 0.4:8.984, 0.5:9.177, 0.6:9.318, 0.7:9.417, 0.8:9.481, 0.9:9.517, 1:9.527, 1:9.527 · transp 0 · color #304cff · rotSpeed 360 · Locked
  - Here: size x 0.75 and speed x 0.75, 1 particles
- **CircleCenter** @Effects — tex `139907108933554` · VelPerp · LE 1 Br 50 · life 1.001 · EmitCount 0, Rate 3 · speed 0 · spread 5,5 · size 0:8.428±1.036, 0.197:8.248±1.133, 0.43:8.457±0.895, 0.733:8.159±1.014, 1:8.428±0.906 · transp 0 · color #1a25ff · rot -500..500 · rotSpeed 360 · Z 1.001 · Locked
  - Here: size x 0.7 and speed x 0.7, 1 particles
- **CenterCircleOutside2Black** @Effects — tex `134871315187295` · VelPerp · LE 0 Br 2 · life 1 · EmitCount 0, Rate 7 · speed 0 · size 0:14.657±1.832, 0.1:14.657±1.832, 0.2:14.657±1.832, 0.3:14.657±1.832, 0.4:14.657±1.832, 0.5:14.657±1.832, 0.6:14.657±1.832, 0.7:14.657±1.832, 0.8:14.657±1.832, 0.9:14.657±1.832, 1:14.657±1.832, 1:14.657±1.832 · transp 0:1, 0.467:0, 1:1 · color #0800ff · rot -500..500 · rotSpeed 180 · Z -4 · Locked
  - Here: size x 0.62 and speed x 0.62, 1 particles
- **Base** @Attachment — tex `14836842440` (4x4 OneShot) · VelPerp · LE 1 Br 5 · life 1.25 · EmitCount 0, Rate 2 · speed 0.001 · size 10 · transp 0:1, 0.5:0, 1:1 · color #4e95d1 · rot -10..10 · rotSpeed -25 · Z 0.1 · Locked
  - Here: size x 0.95 and speed x 0.95, 1 particles
- **ParticleEmitter** @Attachment — tex `14793176090` (8x8 OneShot) · VelPerp · LE 1 Br 5 · life 2 · EmitCount 0, Rate 2 · speed 0.001 · size 4.5 · transp 0:1, 0.5:0, 1:1 · color #4e95d1 · Locked
  - Here: size x 1.9 and speed x 1.9, 1 particles
- **ParticleEmitter** @Attachment — tex `14475273913` · Facing · LE 1 Br 5 · life 1 · Rate 2 · speed 0 · spread -1000,1000 · drag 1 · size 3 · transp 0:1, 0.502:0, 1:1 · color #ffffff
  - Here: size x 3.4 and speed x 3.4, 2 particles
- **EffectSpecs1** @PartEffect1(Part 17.042,0.184,16.498) — tex `127087582325428` (4x4 OneShot) · FacingWorldUp · LE 1 Br 25 · life 1 · EmitCount 12, Rate 3 · speed 0.004 · size 9.161 · transp 0 · color 0:#000dff, 0.477:#4c58ff, 1:#000dff · rot -500..500 · Z 2 · Disc/Volume/Inward partial 0 · Locked
  - Here: size x 0.62 and speed x 0.62, 2 particles
- **EffectSpecs2** @PartEffect1(Part 17.042,0.184,16.498) — tex `111088800612397` (4x4 OneShot) · FacingWorldUp · LE 1 Br 25 · life 1 · EmitCount 12, Rate 3 · speed 0.004 · size 9.161 · transp 0 · color 0:#000dff, 0.477:#4c58ff, 1:#000dff · rot -500..500 · Z 2 · Disc/Volume/Inward partial 0 · Locked
  - Here: size x 0.62 and speed x 0.62, 2 particles
- **Eletric** @PartEffect1(Part 17.042,0.184,16.498) — tex `130194649909711` (4x4 OneShot) · Facing · LE 1 Br 10 · life 1 · EmitCount 12, Rate 1 · speed 0.004 · size 12.825 · transp 0 · color 0:#000dff, 0.477:#4c58ff, 1:#000dff · rot -500..500 · Z 2 · Disc/Volume/Inward partial 0 · Locked
  - Here: size x 0.72 and speed x 0.72, 2 particles
- **Smoke** @PartEffect1(Part 17.042,0.184,16.498) — tex `133229746174698` (8x8 OneShot) · Facing · LE 1 Br 0.5 · life 1.5 · Rate 15 · speed 0.148..7.381 · drag 8 · size 18.322 · transp 0:1, 0.494:0, 1:1 · color 0:#1100ff, 0.442:#1808ff, 1:#0000ff · rot -500..500 · Z -3 · Disc/Surface/Outward partial -0.5 · Locked · TimeScale 0.55
  - Here: size x 0.5 and speed x 0.5, 3 particles
- **SpcsFront** @PartEffect1(Part 17.042,0.184,16.498) — tex `84026052578030` · VelPar · LE 1 Br 10 · life 0.5..1 · Rate 38 · speed 3.664..9.161 · drag 5 · size 1.832 · transp 0:0, 0.824:0, 1:1 · color #7c7cff
  - Here: size x 0.6 and speed x 0.6, 6 particles
- **Spark2** @PartEffect1(Part 17.042,0.184,16.498) — tex `16020762555` · Facing · LE -5 Br 10 · life 0.5..1 · Rate 20 · speed 0.148..7.381 · spread 30,30 · drag 8 · size 1.476 > 0 · transp 0:1, 0.501:0, 1:1 · color 0:#5d00ff, 0.493:#ac85ff, 1:#5d00ff · rot -500..500 · rotSpeed -50..50 · Z 1 · Box/Volume/Outward partial 0.4 · Locked
  - Here: size x 0.6 and speed x 0.6, 6 particles
