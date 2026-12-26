--!nocheck
-- EMPTY FRAME of a cutscene: every table the kit reads, with nothing designed in it. Fill it with your own idea.
-- All times live here. Scenes read T.At, so moving one number moves picture, camera, light and sound together.
local Kit = game:GetService("ReplicatedStorage"):WaitForChild("CutsceneKit")
local U, Rig = require(Kit.Util), require(Kit.CameraRig)
local V, rgb = Vector3.new, Color3.fromRGB
local T = { Length = 8 } -- at most 10 in the free demo

-- every hit, cut, breath and silence gets a name
T.At = { hit = 4 }
-- every colour has an owner: main = the place and its power, deep = its dark version, hot = only the hottest points, second = the opposite (what breaks, burns or fights back), figure = the person
T.Pal = { hot = rgb(245, 250, 255), main = rgb(90, 200, 255), deep = rgb(10, 26, 44), second = rgb(255, 120, 40), figure = rgb(200, 196, 190) }

local look = Rig.look -- look(from, at, tilt in degrees)
local function at(cf) return T.origin("1_First") * cf end -- cameras are given relative to the stage of a scene
-- { from, to, function(u, t, ctx) return CFrame, field of view end }   u runs 0..1 inside the shot. No gaps between shots
T.Shots = {
	{ 0, T.Length, function(u, t) return at(look(V(9, 4, -14 + 2 * U.smooth(u)), V(0, 3, 0), 0)), 55 end },
}
-- shake: { time, strength, half-life in seconds }   0.3 hardly visible, 0.8 strong, above 1 once in a cutscene
T.Kicks = {}
-- tremble: { from, to, strength, fade in, fade out }
T.Holds = {}
-- light: { time, look, seconds it takes }. sun = direction from the stage to the sun or moon. Dark, but a person always has a bright edge
local dark = { ambient = rgb(58, 68, 88), brightness = 2.4, sun = V(-.7, .45, .55), tint = rgb(255, 255, 255), bloom = .7, contrast = .05, vignette = .5 }
T.Looks = { { 0, dark } }
-- what lies over the whole picture: black 0..1, flash 0..1 with flashColor, bars = share of the height covered by black bars above and below together
function T.Screen(t) return { black = 1 - U.ramp(t, 0, .4) + U.ramp(t, T.Length - .5, T.Length - .05), flash = 0, flashColor = T.Pal.hot, bars = .1 } end
-- sound effects only: { moment of the hit, "rbxassetid://...", volume, pre = seconds in the file before the hit, speed, stop, fade, loop }. scripts/sound.py writes this line
T.Sounds = {}
return T
