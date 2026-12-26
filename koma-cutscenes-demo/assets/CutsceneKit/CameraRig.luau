-- The camera is a function of time: the same picture on every run. Shake = trauma squared, so small hits stay small.
local U = require(script.Parent.Util)
local Rig = {}; Rig.__index = Rig
-- shots = { { from, to, function(u, t, ctx) return cframe, fov end }, ... }  u runs 0..1 inside the shot
-- def.Hand = 0..1: how much the camera breathes, as if someone held it. .3 is a calm operator, 0 a machine
-- kicks = { { time, strength 0..1.3, half-life }, ... }   holds = { { from, to, strength, fade in, fade out }, ... }
function Rig.new(def)
	local c = workspace.CurrentCamera
	return setmetatable({ cam = c, shots = def.Shots, kicks = def.Kicks or {}, holds = def.Holds or {}, scale = def.ShakeScale or 1, hand = def.Hand or .3, saved = { c.CameraType, c.CFrame, c.FieldOfView, c.Focus } }, Rig)
end
function Rig.look(from, at, rollDegrees)
	local d = at - from; local up = if math.abs(d.Unit.Y) > .985 then Vector3.new(0, 0, -1) else Vector3.yAxis
	return CFrame.lookAt(from, at, up) * CFrame.Angles(0, 0, math.rad(rollDegrees or 0))
end
function Rig:update(t, ctx)
	local s = self.shots[#self.shots]; for _, x in self.shots do if t < x[2] then s = x break end end
	local cf, fov = s[3](math.clamp((t - s[1]) / (s[2] - s[1]), 0, 1), t, ctx); local x = 0; local hand = self.hand
	if hand > 0 then cf = cf * CFrame.Angles(math.rad(.9 * hand * U.noise(t * .55, 81)), math.rad(1.1 * hand * U.noise(t * .47, 82)), math.rad(.7 * hand * U.noise(t * .38, 83))) end
	for _, k in self.kicks do if t >= k[1] and t < k[1] + k[3] * 8 then x += k[2] * 2 ^ (-(t - k[1]) / k[3]) end end
	for _, h in self.holds do x += h[3] * U.win(t, h[1], h[2], h[4], h[5]) end
	x = math.min(x, 1.3) ^ 2 * self.scale
	if x > 5e-4 then local f = t * 15; cf = cf * CFrame.new(U.noise(f, 71) * .42 * x, U.noise(f, 72) * .42 * x, 0) * CFrame.Angles(U.noise(f, 73) * .034 * x, U.noise(f, 74) * .034 * x, U.noise(f, 75) * .05 * x) end
	local c = self.cam; c.CameraType = Enum.CameraType.Scriptable; c.CFrame = cf; c.Focus = cf * CFrame.new(0, 0, -20); c.FieldOfView = fov or 60; self.cf = cf
	return cf
end
function Rig:release()
	local c, s = self.cam, self.saved; c.CameraType = s[1]; c.FieldOfView = s[3]; c.CFrame = s[2]; c.Focus = s[4]
	local p = game:GetService("Players").LocalPlayer; local h = p and p.Character and p.Character:FindFirstChildOfClass("Humanoid"); if h then c.CameraType = Enum.CameraType.Custom; c.CameraSubject = h end
end
return Rig
