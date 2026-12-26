# blast_smoke

Put together from layers of several effects. Under each original line stands how it was resized for this demo. Colour and Brightness were changed too.

Original names in the notes: `Explosion Practice`, `VFXAssets/Particles/Kaboom`, `VFXAssets/Particles/Model#2/StarkkVFX/WindExplosion`, `IAMATOMIC`. How to read the lines and how to resize: `../NOTES.md`.

- **Smoke** @Attachment — tex `13712007292` (4x4 Loop 5..8fps startRandom) · Facing · LE 0 · life 0.2..2 · EmitCount 15, delay 0.05 · speed 13.566..40.699 · spread 360,360 · drag 5 · size 0:0±5.427, 0.1:3.479±5.427, 0.2:6.767±5.427, 0.3:9.839±5.427, 0.4:12.669±5.427, 0.5:15.22±5.427, 0.6:17.448±5.427, 0.7:19.293±5.427, 0.8:20.677±5.427, 0.9:21.498±5.427, 1:21.706±5.427, 1:21.706±5.427 · transp 0:1, 0.076:0.471, 1:1 · color #000000 · rot -360..360
  - Here: size x 1, 12 particles
- **Smoke** @Ground Fx — tex `16154385929` (4x4 OneShot startRandom) · Facing · LE 1 · life 0.65..1.15 · EmitCount 35 · speed 10..65 · spread 360,-360 · drag 3.65 · size 10 · transp 0 > 1 · color #78a1ff · rot -360..360 · rotSpeed -35..35
  - Here: size x 1.5 and speed x 1.5, 16 particles
- **Dust** @Ground — tex `11866744589` (4x4 OneShot) · Facing · LE 0 Br 2 · life 0.6..1.35 · EmitCount 33 · speed 69.828..93.103 · spread 0,360 · drag 7 · acc 0,5.819,0 · size 0:4.626, 0.171:9.445, 0.445:13.706, 0.719:16.527, 1:18.003 · transp 0:1, 0.315:0.475±0.037, 1:1 · color #595959 · rot -180..180 · Disc/Volume/Outward
  - Here: size x 1.1 and speed x 1.1, 18 particles
- **FireSmoke** @Ground — tex `15072761142` (4x4 OneShot) · Facing · LE 0 LI 0.9 · life 0.85..1 · EmitCount 25 · speed 78.202..130.336 · spread 0,360 · drag 6 · size 10.427 > 13.197 · transp 0:1, 0.585:0.688, 1:1 · color #ffffff · rot -360..360 · Locked
  - Here: size x 1.2 and speed x 1.2, 14 particles
- **Smoke1** @Core — tex `16867447521` (4x4 OneShot) · Facing · LE -1 Br 4 · life 0.5..1 · EmitCount 10, Rate 250 · speed 350..800 · spread 10,180 · drag 8 · size 0:0, 0.205:21.054±13.103, 0.533:31.252±19.204, 1:33.227±22.884 · transp 0:1, 0.203:0.381, 0.793:0.031, 1:1 · color #5d5d5d · rot -360..360 · Z -1 · Disc/Volume/Outward · Locked
  - Here: size x 0.24 and speed x 0.24, 16 particles
- **Mist2** @Attachment — tex `14727016281` (8x8 OneShot) · Facing · LE 0 Br 15 · life 0.2..0.4 · EmitCount 15 · speed 20..160 · spread 360,360 · drag 20 · size 0:0±3, 0.1:5.971±3, 0.2:9.057±3, 0.3:10.545±3, 0.4:11.287±3, 0.5:11.666±3, 0.6:11.858±3, 0.7:11.949±3, 0.8:11.987±3, 0.9:11.999±3, 1:12±3, 1:12±3 · transp 0 > 1 · color #ff4f0a · rot -1000..1000 · rotSpeed -10..10 · Z -1 · Box/Volume/InAndOut · TimeScale 0.5
  - Here: size x 2 and speed x 2, 10 particles
