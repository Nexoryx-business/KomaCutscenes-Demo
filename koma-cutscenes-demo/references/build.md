# Building with the kit

## Into Studio

`python3 scripts/new_project.py PROJECT --main HEX --second HEX`, then the first way that works:

1. **Rojo:** `rojo build PROJECT/default.project.json -o PROJECT/Cutscene.rbxlx` and open that file. Press Play, then M.
2. **A Roblox Studio MCP server is connected:** create the same tree through it. Look at what else is open in that place and leave it alone.
3. **Neither:** ReplicatedStorage gets the folders `CutsceneKit` and `Cutscene` (every .luau a ModuleScript, .rbxmx files are inserted from file), StarterPlayerScripts gets `Client.client.luau` as a LocalScript. You can't see the result then: ask for screenshots of the moments you name.

First time on this computer, or something doesn't work: `python3 scripts/check.py`. It says what is missing and installs nothing.

## Only on this computer

**The explosion meshes and the sound file are not in the place file.** They lie in Studio's own folder on this computer (`rbxasset://`), and the place only points to them. Everything else, the shapes made in code, the person, the finished effects, is in the place and travels with it. So:

| When | What happens | What to do |
|---|---|---|
| Studio was updated | it starts with a new, empty folder: the explosion is invisible and there is no sound | `check.py --project PROJECT` shows it. Run `meshes.py --to PROJECT` with the same colours and `sound.py mix` again, then build the place again |
| a friend opens the place file | the same on their computer, without any error on the screen | they need the demo too and run both scripts there, or you upload (next row) |
| the game is published | nobody sees or hears them | upload them once, below |

**Upload for a published game.** The person does this, with their own account:

1. `python3 scripts/meshes.py --glb blast.glb --main HEX --second HEX`, then Studio: 3D Import, choose `blast.glb`.
2. Put the new MeshIds into the parts of `Cutscene/Meshes/Parts`. The names are the same.
3. Upload the .ogg (Creator Hub or Asset Manager) and write its id into `T.Sounds` instead of the `rbxasset://` line.
4. Game Settings, Security: switch on "Allow Mesh / Image APIs". The shapes made in code need it in a published game.

**Say this at every hand-over, before they show it to anybody.** Don't build the explosion again out of code shapes to get around it. It looks far worse, uploading takes a few minutes.

## The parts

- **`Timeline.luau`**: length (up to 10 s), named times `T.At`, colours `T.Pal`, shots, shakes, light, black and flashes, sound. Scenes read from it, so one number moves everything that belongs to it.
- **`Scenes/*.luau`**: `From`, `To`, `build(ctx, stage)` makes things once behind the black screen, `update(ctx, t, dt)` places all of them for the time `t`. Two modules can share a place: write `At = "1_First"` into the second, for example one for the place and one for the effects.
- Everything is placed relative to the stage. The ground is at height 0, a person is 5 studs tall and looks along -Z.

```lua
function Scene:build(ctx, stage)
	self.sky = stage:mesh(S.sky(900, { rgb(4, 8, 14), rgb(10, 26, 44), rgb(30, 70, 100) }, .5, 200, 3), "Sky")
	self.rocks = {}; local first = stage:mesh(S.rock(8, { seed = 4, color = P.deep }), "Rock", nil, Enum.Material.Slate)
	for i = 1, 14 do self.rocks[i] = stage:copy(first) end            -- the same mesh again costs nearly nothing
	self.glow = stage:card("glow")                                    -- glow, core, smoke, streak, glint, ring
	self.light = stage:light(P.main, 50, true)
end
function Scene:update(ctx, t)
	self.sky:at(CF()); for i, r in self.rocks do r:at(CF(-60 + i * 9, 0, 40 + 20 * U.hash(i)) * CFrame.Angles(0, i, 0)) end
	self.glow:set(V(0, 6, 30), 40, P.main, .6 * U.ramp(t, 2, 4)); self.light:set(V(0, 6, 28), 4 * U.ramp(t, 2, 4))
end
```

- `obj:at(cframe, scale, tint, alpha)` every frame, also for things that never move. `obj:hide()` when it should be gone. Things that change size need `live = true` (third value of `stage:mesh`).
- Meshes without a material glow in their own colour. With a material they take light and shadow: ground, rocks and walls need one, or they look like paper.
- Shapes in code (`Shapes.luau`, options above every function): `sky ground rock box lathe extrude tube shatter plates crack ribbon bolt ring burst shard sphere streaks`. `shatter` gives a wall that breaks into real pieces, `crack` a tear with bright edges.
- `Fx.pieces` throws things with real falling and bouncing. `Fx.trail` leaves a sheet of light behind a hand.
- Useful functions in `Util`: `ramp(t, a, b)` 0 to 1 softly, `win(t, a, b, in, out)` on and off, `decay(t, a, half)` a hit that fades, `hash(i)` always the same random number, `noise(t, seed)`.

## Camera

`T.Shots` is a list `{ from, to, function(u, t, ctx) return CFrame, field of view end }` without gaps, `Rig.look(from, at, tilt)` helps. Close and low makes big. Every shot moves a little, and only in one way. Cut on a movement, in the middle of it. After the hit the camera is further away than before. `T.Kicks = { { time, strength, half-life } }`: 0.3 is hardly visible, 1.1 once in the film, for the hit.

## Looking at it

In Studio, without pressing Play (replace the folders after a change, Studio remembers old modules):

```lua
local RS = game:GetService("ReplicatedStorage")
local s = require(RS.CutsceneKit.Show).new(RS.Cutscene); s:hold(4.05)   -- with particles. s:seek(t) is faster, without them
s:stop()                                                                -- puts everything back
```

Take a picture of every moment (white outlines there only come from the mouse standing on a mesh). Then once in Play mode with M: the Output shows frames per second, the longest frame and errors. Zero errors before you hand it over.

## If something is wrong

| You see | Reason |
|---|---|
| Everything flat and grey | meshes without a material in a lit scene, or `ambient` too bright: go below 60 |
| Colours are nearly white | `bloom` too high, or colours above 200 on glowing meshes |
| A thing stays when it should be gone | no `:hide()`, or `update` ended too early |
| He slides over the ground | the speed of `Acts.walk` does not fit the way |
| The explosion is invisible or the sound is gone, and it worked before | Studio was updated, or it is another computer: "Only on this computer" above |
| The explosion is a white ball | the camera is inside it: further away, or a smaller `size` |
