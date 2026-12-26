# The person

Viewers forgive a plain rock. They never forgive a person who slides between two poses.

```lua
self.hero = Actor.new(stage, { skin = P.figure, shirt = P.deep, pants = P.deep })
local walk = Acts.walk({ from = V(0, 0, 16), to = V(0, 0, 0), at = 0, speed = 8 })
local keys = { { 0, walk, .1, "exact" }, { 2, { pose = "wary", at = V(0, 0, 0), face = 0 }, .4 } }       -- { time, pose, seconds, ease }
for _, k in Acts.knockback({ at = A.hit + .05, from = V(0, 0, 0), push = V(0, 0, -12) }) do table.insert(keys, k) end
self.move = Motion.new({ from = 0, to = T.Length, start = walk(0), keys = keys, add = { Acts.breathe(), Acts.tremble({ from = 2.6, to = 4, grow = true }) } })
-- update: self.hero:play(self.move, t)
```

## The ten moves

| | |
|---|---|
| `Acts.walk{from, to, at, speed, tired}` | second result: when he stands |
| `Acts.run{from, to, at, speed}` | about 20 studs per second |
| `Acts.idle{pose, at, face}` and `Acts.breathe()` | nobody stands still, put `breathe` into `add` of everyone |
| `Acts.jump{at, from, to, height}` | second result: when he lands |
| `Acts.strike{at, from, face, step}` | the fist is there exactly at `at` |
| `Acts.throw{at, from, face, step}` | the hand opens at `at` |
| `Acts.react{at, from, face, push, power}` | takes a hit and stays on his feet |
| `Acts.knockback{at, from, push}` | is thrown, slides, gets up |
| `Acts.kneel{at, from, face}`, `Acts.rise{...}` | down on one knee, and up again |
| `Acts.tremble{from, to, power, grow}` | effort or fear, goes into `add` |

Moves are lists of keys, so they can follow each other in one list. Poses with a name: `stand tired proud wary crouch kneel windup strike follow pull push shield hurt thrown adrift leap armed dive triumph`. A pose can be changed: `{ pose = "wary", lean = -20, h = { -10, 30, 0 } }`. All parts are explained at the top of `Motion.luau`.

## What makes it look alive

- **Before the action comes the opposite:** down before up, back before forward, 0.2 to 0.6 seconds. If there is no time, shorten the action, never the wind-up.
- **The hit takes two to four frames.** Then he stops in it, goes a little too far and comes back.
- **The head knows first.** It turns 0.1 to 0.3 seconds before the body.
- **Whoever is hit answers in the same frame**, bigger than the blow.
- **Different on both sides:** weight on one leg, shoulders against hips.
- **A costume:** at least three or four pieces with `hero:wear("Torso", S.box(...), CF(0, 0, 0), Enum.Material.Fabric)`: a hood, a belt, a shoulder, a bag. A bare block figure looks like a test. No face.
- Watch it as film. A still picture can't show whether his feet slide.

## Finished animations

14 fight animations by fwjelaa (FWJ STUDIOS) lie in `Cutscene/Clips`: `fw_Barrage` `fw_Block` `fw_ChargedPunch` `fw_Dash` `fw_DashSide` `fw_Fall` `fw_GroundSlam` `fw_HitReact` `fw_Idle` `fw_M1_1_Weighty` `fw_M1_2_Weighty` `fw_M1_4` `fw_Run` `fw_SpinKick`.

```lua
local Clip = require(ctx.kit.Clip)
self.punch = Clip.new(ctx.clips.fw_ChargedPunch, { at = 2, ground = CFrame.new(0, 0, 10) }) -- he looks along -Z
self.hero:play(self.punch, t)            -- every frame
local hit = self.punch:mark("Hit")       -- flash, shake and sound belong exactly here
```

`speed`, `trim = { from, to }` and `mirror = true` change it. `fw_Idle`, `fw_Block`, `fw_Fall` and `fw_Run` repeat and need `to`. They stay on the spot: for a run or a dash give `ground` a function of `t`. Credit fwjelaa if you publish it.
