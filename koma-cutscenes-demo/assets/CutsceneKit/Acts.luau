--!nocheck
-- Actions. The first group returns function(t) for things that keep going, the second returns a list of keys for things that happen once. Both go into the keys of Motion.new.
-- They are starting points: change the numbers until the action belongs to this character in this moment.
local U = require(script.Parent.Util)
local Acts = {}
local V, sin, cos, pi, max, min = Vector3.new, math.sin, math.cos, math.pi, math.max, math.min
local function heading(d) return math.deg(math.atan2(-d.X, -d.Z)) end

------------------------------------------------------------------ keeps going
-- walking from one point to another. o = { from, to, at = start time, speed = studs/s, stride, lean, tired = 0..1, brake = seconds to stop }
function Acts.walk(o)
	local way = o.to - o.from; local L = way.Magnitude; local dir = way.Unit; local v, brake, tired = o.speed or 7, o.brake or .7, o.tired or 0; local dur = L / v + brake * .5; local yaw = heading(dir); local stride = o.stride or 5.1
	return function(t)
		t -= o.at or 0; local s, sp
		if t < dur - brake then s, sp = v * max(t, 0), 1 else local q = U.inv(t, dur - brake, dur); s, sp = v * (dur - brake) + v * brake * (q - q * q * .5), 1 - q end
		local amp = U.smooth(t / .35) * U.smooth(sp * 3) * (1 - .3 * tired); local ph = s / stride * 2 * pi; local sw, A = sin(ph), 37 * amp; local fr, fl = max(0, cos(ph)) * amp, max(0, -cos(ph)) * amp -- the leg that comes forward slides up into the hip: that reads as a bent knee
		local limp = tired * max(0, sin(ph)) * 5
		return { at = o.from + dir * min(s, L) + V(0, 0, 0), face = yaw, lean = (o.lean or -4) * amp - 10 * tired, roll = 1.8 * cos(ph) * amp + limp, twist = 7 * sw * amp, down = 2 * (1 - cos(math.rad(A * sw))) * .85 + .06 * amp * cos(2 * ph) + .12 * tired,
			h = { 2 * amp + 1.6 * sin(2 * ph) * amp - 16 * tired, -7 * sw * amp, 0 }, ra = { -A * .8 * sw * (1 - .4 * tired) + 5, 0, 4 + 2 * amp }, la = { A * .8 * sw * (1 - .4 * tired) + 5, 0, -4 - 2 * amp }, rl = { A * sw, 0, 2 }, ll = { -A * sw, 0, -2 },
			rlo = { 0, (.5 - .25 * tired) * fr, -.22 * fr }, llo = { 0, (.5 - .25 * tired) * fl, -.22 * fl }, rao = { 0, .05 * amp, .3 * sw * amp }, lao = { 0, .05 * amp, -.3 * sw * amp } }
	end, (o.at or 0) + dur -- second result: when he stands
end
-- running: leans in, both feet leave the ground, arms pump. o like walk
function Acts.run(o)
	local way = o.to - o.from; local L = way.Magnitude; local dir = way.Unit; local v, stride = o.speed or 20, o.stride or 12; local yaw = heading(dir)
	return function(t)
		t -= o.at or 0; local s = v * max(t, 0); local ph = s / stride * 2 * pi; local sw = sin(ph); local x = (ph % pi - pi / 2) / 1.1; local up = max(0, 1 - x * x); local fr, fl = max(0, cos(ph)), max(0, -cos(ph))
		return { at = o.from + dir * min(s, L) + V(0, (o.hop or .45) * up, 0), face = yaw, lean = o.lean or -20, roll = 3 * cos(ph), twist = 16 * sw, down = .22, h = { 14 + 3 * sin(2 * ph), -13 * sw, 0 }, ra = { -72 * sw + 12, 0, 10 }, la = { 72 * sw + 12, 0, -10 }, rl = { 62 * sw + 6, 0, 2 }, ll = { -62 * sw + 6, 0, -2 },
			rlo = { 0, .85 * fr, -.45 * fr }, llo = { 0, .85 * fl, -.45 * fl }, rao = { 0, .12 * math.abs(sw), .55 * sw }, lao = { 0, .12 * math.abs(sw), -.55 * sw } }
	end, (o.at or 0) + L / v
end
-- standing still is never still. pose = any pose, life = how much he moves
function Acts.idle(o)
	local p = o.pose or "stand"; local k, s = o.life or 1, o.seed or 1
	return function(t) local r = { pose = p, at = o.at, face = o.face }; local add = Acts.breathe({ life = k, seed = s })(t); for n, x in add do r[n] = x end; return r end
end
-- ADD, not a pose: breathing and small shifts of weight. Put it into "add" of nearly every motion. pace = breaths per second, hard = after a fight
function Acts.breathe(o)
	o = o or {}; local k, s, pace = o.life or 1, o.seed or 1, o.pace or .28; local hard = if o.hard then 2.6 else 1
	return function(t)
		local b = sin(t * pace * 2 * pi); local n = U.noise
		return { lean = (.9 * b * hard + 1.2 * n(t * .31, s)) * k, roll = 1.1 * n(t * .27, s + 1) * k, twist = 2 * n(t * .23, s + 2) * k, down = (.02 + .02 * b * hard) * k, h = { (-1.1 * b * hard + 3 * n(t * .4, s + 3)) * k, 6 * n(t * .21, s + 4) * k, 0 }, ra = { 2 * n(t * .33, s + 5) * k, 0, (1.2 + 1.2 * b * hard) * k }, la = { 2 * n(t * .36, s + 6) * k, 0, -(1.2 + 1.2 * b * hard) * k },
			rao = { 0, .05 * b * hard * k, .05 * n(t * .29, s + 7) * k }, lao = { 0, .05 * b * hard * k, .05 * n(t * .26, s + 8) * k } }
	end
end
-- ADD: trembling with effort or fear between two times. power 1 = clearly visible, grow = starts weak
function Acts.tremble(o)
	return function(t)
		local w = U.win(t, o.from, o.to, o.fadeIn or .3, o.fadeOut or .12) * (o.power or 1) * (if o.grow then .15 + .85 * U.inv(t, o.from, o.to) ^ 1.6 else 1); if w <= 0 then return {} end
		local n = function(s) return U.noise(t * 17, s) * w end
		return { lean = 2.6 * n(61), roll = 1.6 * n(62), twist = 2.2 * n(63), h = { 3.4 * n(64), 2.4 * n(65), 0 }, ra = { 5 * n(66), 0, 3 * n(67) }, la = { 5 * n(68), 0, 3 * n(69) }, rl = { 2 * n(70), 0, 0 }, ll = { 2 * n(71), 0, 0 } }
	end
end
------------------------------------------------------------------ happens once: lists of keys
local function stay(t0, t1) return { { t0, t1 + .02, "rl", out = .05 }, { t0, t1 + .02, "ll", out = .05 } } end -- both feet stay where they are
-- how long a jump of this height takes. Every jump, flip, thrown weapon and falling person of a film uses the same gravity (90 studs per second²: quick, but with weight; 60 = giant or dream, 28 = like on the moon). Higher means longer, never faster
function Acts.air(height, gravity) return math.sqrt(8 * height / (gravity or 90)) end
-- jump from one point to another. o = { at = time, from, to, height, air = seconds (leave it out: it follows from the height), ready = seconds of crouching }. Lands with a deep crouch and comes up slowly
function Acts.jump(o)
	local t0 = o.at; local ready, air = o.ready or .32, o.air or Acts.air(o.height or 6); local a, b = o.from, o.to; local yaw = o.face or heading(b - a + V(0, 0, -1e-4)); local lift, land = t0 + ready, t0 + ready + air
	local function arc(pose) return function(t) local u = U.inv(t, lift, land); return { pose = pose, at = a:Lerp(b, u) + V(0, 4 * (o.height or 6) * u * (1 - u), 0), face = yaw } end end
	return { { t0, { pose = "crouch", at = a, face = yaw }, ready * .8, "out", plant = stay(t0, lift) }, { lift - .03, arc("leap"), .1, "out", air = { lift, land } }, { lift + air * .55, arc(o.fall or "adrift"), air * .4 }, { land - .02, { pose = "crouch", at = b, face = yaw, down = 1.05, lean = -42 }, .07, "out" }, { land + (o.rest or .45), { pose = o.after or "wary", at = b, face = yaw }, .6 } }, land
end
-- the answer to a blow, for blows that do not knock him off his feet (that is Acts.knockback). o = { at = the moment of the hit, from, face, push = Vector3: where the blow travels, power = 1 jolt, 2 two stumbling steps, 3 his knees give way, where = "head", "body" or "legs", after = pose }
-- The chest goes along with the blow, head and arms stay behind for a moment: that is what makes a body look heavy. Second result: where he stands afterwards
function Acts.react(o)
	local t, k, a = o.at, o.power or 1, o.from; local yaw = o.face or 0; local n = o.push * V(1, 0, 1); n = if n.Magnitude > .01 then n.Unit else V(0, 0, 1); local l = CFrame.Angles(0, math.rad(-yaw), 0) * n; local x, z = l.X, l.Z -- + right, + to his back
	local s = ({ .75, 1, 1.25 })[k] or 1; local w = o.where or "body"; local b = a + n * ({ .5, 2.4, 1.6 })[k]; local half = a:Lerp(b, .55)
	local bend = if w == "head" then 26 * z else -34 * math.max(z, .35); local low = if w == "legs" then .8 elseif w == "body" then .45 else .15
	local feet = 29 * .3 * (b - a).Magnitude * z - bend * s -- the feet stay where they are, only the body is moved: legs are counted from the chest, so what the chest leans has to be taken off again
	local hit = { at = a:Lerp(b, .3), face = yaw, lean = bend * s, roll = -30 * x * s, twist = -34 * x * s, down = low * s, h = { (if w == "head" then 34 * z else -22) * s, 26 * x, 20 * x }, ra = { (if w == "head" then 46 else 58) * s, 0, 26 - 40 * x }, la = { (if w == "head" then 38 else 64) * s, 0, -26 - 40 * x }, rl = { feet + 6, 0, 8 }, ll = { feet - 12, 0, -10 }, rao = { 0, .1, -.5 * s }, lao = { 0, .05, -.55 * s }, rlo = { 0, .3 * low, -.2 }, llo = { 0, .3 * low, .1 } }
	local one = if math.abs(x) > math.abs(z) then (if x > 0 then "rl" else "ll") else (if z > 0 then "rl" else "ll"); local two = if one == "rl" then "ll" else "rl"; local far = b - a -- the foot on the side he is thrown to catches him first
	local plant = if k == 1 then { { t, t + .8, one, steps = { { at = t + .2, time = .17, by = far, lift = .2 } } }, { t, t + .8, two, steps = { { at = t + .36, time = .18, by = far, lift = .15 } } } }
		elseif k == 2 then { { t, t + 1.2, one, steps = { { at = t + .02, time = .13, by = far * .72, lift = .35 }, { at = t + .5, time = .2, by = far * .28, lift = .2 } } }, { t, t + 1.2, two, steps = { { at = t + .17, time = .18, by = far, lift = .4 } } } }
		else { { t, t + .3, one, steps = { { at = t + .05, time = .15, by = far, lift = .25 } } }, { t, t + .26, two, steps = { { at = t + .16, time = .12, by = far, lift = .15 } } } }
	local keys = { { t, hit, .07, "burst", plant = plant } }
	if k == 1 then table.insert(keys, { t + .16, { pose = o.after or "wary", at = b, face = yaw }, .42 })
	elseif k == 2 then
		table.insert(keys, { t + .16, { pose = "hurt", at = half, face = yaw, lean = -16, roll = 12 * (if x > 0 then -1 else 1), ll = { -14, 0, -10 }, rl = { 40, 0, 6 }, down = .4, llo = { 0, .25, 0 } }, .2, "out" }); table.insert(keys, { t + .4, { pose = "hurt", at = b, face = yaw, lean = -34, roll = 6 * x, rl = { 6, 0, 8 }, ll = { 54, 0, -8 }, down = .5, rlo = { 0, .25, 0 } }, .24, "out" }); table.insert(keys, { t + .95, { pose = o.after or "wary", at = b, face = yaw }, .7 })
	else table.insert(keys, { t + .22, { pose = "kneel", at = b, face = yaw, lean = -28, down = 1.3, ll = { -38, 0, -7 } }, .34, "in" }); table.insert(keys, { t + .6, { pose = "kneel", at = b, face = yaw, lean = -36, down = 1.3, h = { -30, 8, 0 }, rl = { 46, 0, 8 }, ll = { -31, 0, -7 } }, .5 }) end
	return keys, b
end
-- a hit with the whole body: wind up, hold it, four frames into the hit, stop on it, follow through, come back.
-- o = { at = the moment of the hit: the fist IS there at this time, so flash, sparks, shake and sound get the same number, ready, hold, stop = how long he sticks in the hit (light .05, heavy .12, the finisher .25), after = pose }
function Acts.strike(o)
	local t = o.at; local ready, hold = o.ready or .55, o.hold or .12; local step = o.step -- Vector3 of the step into the hit
	local function p(name, at) return { pose = name, at = at, face = o.face } end; local a = o.from; local b = a and step and a + step
	return { { t - ready - hold, p(o.wind or "windup", a), ready, "out" }, { t - .067, p(o.pose or "strike", b), .067, "snap" }, { t + (o.stop or .07), p(o.follow or "follow", b), .22, "out" }, { t + (o.stop or .07) + (o.rest or .55), p(o.after or "wary", b), .7 } }
end
-- throwing. The hand opens at "at". Same as strike, but he steps into it and the arm goes on
function Acts.throw(o) o = table.clone(o); o.ready = o.ready or .7; o.hold = o.hold or .18; return Acts.strike(o) end
-- knocked off his feet by something from direction "push" (Vector3, length = how far), slides, stops, gets up. o = { at, from, push, air, up = seconds until he stands }
function Acts.knockback(o)
	local a, t = o.from, o.at; local b = a + o.push; local yaw = o.face or heading(-o.push); local air = o.air or .55
	local function fly(q) local u = U.outCubic(U.inv(q, t, t + air)); return { pose = "thrown", at = a:Lerp(a:Lerp(b, .75), u) + V(0, 3.2 * 4 * u * (1 - u) * (o.height or .5), 0), face = yaw, lean = 40 + 50 * u } end
	return { { t, fly, .07, "burst", air = { t + .02, t + air } }, { t + air - .04, function(q) return { pose = "crouch", at = a:Lerp(b, .75 + .25 * U.outCubic(U.inv(q, t + air, t + air + .5))), face = yaw, down = 1.1, lean = -20 } end, .1, "out" }, { t + (o.up or 1.4), { pose = "hurt", at = b, face = yaw }, .8 } }
end
-- drops onto one knee or gets up from it
function Acts.kneel(o) return { { o.at, { pose = "kneel", at = o.from, face = o.face }, o.time or .5, "in" } } end
function Acts.rise(o) return { { o.at, { pose = "crouch", at = o.from, face = o.face, down = .8, lean = -30 }, (o.time or 1.2) * .45 }, { o.at + (o.time or 1.2) * .4, { pose = o.after or "stand", at = o.from, face = o.face }, (o.time or 1.2) * .6, "smoother" } } end
Acts.heading = heading
return Acts
