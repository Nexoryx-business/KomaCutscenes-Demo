--!nocheck
-- One ready explosion: the one from our film Matrix Breach, without its numbers. A star of black and glowing blades that has its full size in the first frame, a burning core,
-- a shell of splinters, tilted rings, a shockwave on the ground, debris that bounces and stays, and small late explosions.
-- It is a function of time like everything else: call blast:update(t) in every frame, and any moment can be frozen.
-- Blades, rings and pieces are meshes (scripts/meshes.py). Smoke, sparks and flashes are the effects in Cutscene/Library; without them it uses layers of the kit.
local Kit = script.Parent
local U, Fx = require(Kit.Util), require(Kit.Fx)
local Blast = {}; Blast.__index = Blast
local V, CF, ANG, pi = Vector3.new, CFrame.new, CFrame.Angles, math.pi
local WHITE, INK = Color3.new(1, 1, 1), Color3.fromRGB(4, 5, 8)

-- { angle in the picture (0 right, 90 up), lean towards the camera, length, thickness, which blade }. Long, middle and short, never evenly spread
local STAR = {
	{ 34, .10, 150, 1.35, 1 }, { 157, -.05, 142, 1.25, 1 }, { 96, -.2, 118, .95, 3 }, { 214, .15, 128, 1.4, 4 }, { 327, -.1, 136, 1.3, 1 }, { 268, .12, 74, .9, 3 }, { 8, .2, 104, .9, 4 }, { 182, .25, 96, .85, 2 },
	{ 62, .3, 88, .85, 4 }, { 126, .25, 92, .8, 1 }, { 240, -.25, 84, .8, 2 }, { 297, .3, 80, .8, 4 }, { 48, -.4, 62, .7, 2 }, { 111, -.5, 58, .65, 2 }, { 143, .6, 64, .7, 3 }, { 198, -.45, 60, .6, 2 }, { 254, .55, 56, .7, 4 }, { 312, -.5, 60, .65, 1 },
	{ 345, .55, 66, .65, 2 }, { 20, -.6, 52, .55, 2 }, { 78, .8, 46, .6, 3 }, { 170, .85, 44, .55, 3 }, { 225, .9, 40, .55, 3 }, { 282, .95, 42, .5, 2 }, { 335, 1, 38, .55, 3 }, { 120, 1.2, 36, .5, 2 },
}
-- small late explosions: { right, up, towards the camera, seconds after the big one, size }
local LATE = { { 43, 13, 16, .42, 1 }, { -49, -9, 24, .63, 1.2 }, { -16, 36, 6, .86, .8 }, { 27, -30, 34, 1.04, 1.05 } }

-- ctx, stage = what build() of the scene gets
-- o = { at = moment of the explosion, pos = Vector3, view = Vector3 from pos towards the camera of that moment,
--       size = 1 (longest blades 150 studs; .2 fits a person, .45 a house), main, second, hot = colours, floor = height of the ground (nil = in the air),
--       charge = seconds in which it gathers before (nil = none), late = 0..4 small explosions afterwards, debris = how many pieces }
function Blast.new(ctx, stage, o)
	local size = o.size or 1; local main, hot = o.main or Color3.fromRGB(90, 200, 255), o.hot or WHITE; local second = o.second or main
	local self = setmetatable({ stage = stage, at = o.at, E = o.pos, size = size, time = o.time or math.clamp(size ^ .3, .45, 1), floor = o.floor, charge = o.charge, main = main, hot = hot, pale = hot:Lerp(main, .4), blades = {}, rings = {}, subs = {} }, Blast)
	local E = o.pos; local view = (o.view or V(0, 0, 1)).Unit; local right = (if math.abs(view.Y) > .97 then V(0, 0, -1) else V(0, 1, 0)):Cross(view).Unit; local up = view:Cross(right)
	local top = math.max(main.R, main.G, main.B, .01); local ex, ey, ez = 1 + 2 * (1 - main.R / top), 1 + 2 * (1 - main.G / top), 1 + 2 * (1 - main.B / top)
	self.cool = function(b) b = math.floor(math.clamp(b, 0, 1) * 48 + .5) / 48; return Color3.new(b ^ ex, b ^ ey, b ^ ez) end -- cools from white through the main colour into black, never into grey

	local kinds = { "Spike_A", "Spike_B", "Spike_C", "Spike_D" }
	local function blade(from, dir, length, width, kind, t0, hold, id)
		local z = dir.Unit; local x = (if math.abs(z.Y) > .97 then V(1, 0, 0) else V(0, 1, 0)):Cross(z).Unit; local y = z:Cross(x); local r = U.hash(id, 3) * 2 * pi; x, y = x * math.cos(r) + y * math.sin(r), y * math.cos(r) - x * math.sin(r)
		table.insert(self.blades, { m = stage:asset(kinds[kind], true), o = from, x = x, y = y, z = z, len = length * size, w = width * size, t0 = t0, hold = hold * (1 + .7 * U.hash(id, 4)), gone = .42 + .3 * U.hash(id, 5), id = id })
	end
	local function around(degrees, lean) local a = math.rad(degrees); return right * math.cos(a) + up * math.sin(a) + view * lean end
	for i, s in STAR do blade(E, around(s[1], s[2]), s[3], s[4], s[5], 0, .36, i) end
	for j = 1, math.min(o.late or 4, #LATE) do
		local q = LATE[j]; local p = E + (right * q[1] + up * q[2] + view * q[3]) * size; if o.floor then p = V(p.X, math.max(p.Y, o.floor + 4 * size), p.Z) end
		self.subs[j] = { o = p, t0 = q[4], s = q[5], heart = stage:asset("Heart", true), glow = stage:card("glow"), star = stage:card("glint") }
		for k = 1, 6 do blade(p, around((k + .7 * U.hash(j, k)) * 60, U.hash(j, k, 2) - .3), (20 + 30 * U.hash(j, k, 3)) * q[5], .52 * q[5], 1 + (k + j) % 4, q[4], .13, 100 * j + k) end
	end
	self.core, self.heart = stage:asset("Core", true), stage:asset("Heart", true); self.shell = stage:family("shell", true)
	self.rings = { { m = stage:asset("Ring", true), tilt = ANG(math.rad(16), 0, math.rad(-13)), r0 = 12, r1 = 215, spin = .7, t0 = .03, life = 1.1, b = 1 }, { m = stage:asset("Ring", true), tilt = ANG(math.rad(66), .5, 0), r0 = 8, r1 = 140, spin = -.9, t0 = .1, life = .9, b = .8 } }
	if o.floor then self.ground, self.crest = stage:asset("Ground", true), stage:asset("Crest", true) end
	self.debris = Fx.pieces(stage, { cf = CF(E), n = o.debris or 36, seed = 3, looks = stage:family("debris", true), size = { .5 * size, 2.4 * size }, dir = V(0, 1, 0), cone = 130, speed = { 40 * size, 165 * size }, spread = 9 * size, gravity = 46 * size, drag = .95, spin = 320, floor = o.floor, bounce = .3, keep = 5 })
	self.splinters = Fx.pieces(stage, { cf = CF(E), n = 60, seed = 9, size = { .7 * size, 5 * size }, dir = V(0, 1, 0), cone = 160, speed = { 70 * size, 260 * size }, spread = 8 * size, gravity = 40 * size, drag = 1.3, spin = 700, floor = o.floor, life = { .5, 1.7 }, color = { self.pale, second }, delay = .05 })
	self.haze, self.flash, self.flare = stage:card("glow"), stage:card("glow"), stage:card("glint"); self.light = stage:light(main, 60, true)

	local function finished(name) local src = ctx.library and ctx.library:FindFirstChild(name); return src and Fx.library(stage, src, { hue = main, bright = 3 }) end
	local list = {}; self.list = list
	local function add(name, a, p, scale) local f = finished(name); if f then table.insert(list, { f = f, a = a, p = p, s = scale * size }) end; return f end
	local pro = add("blast_core", 0, E, 3.2); add("blast_shock", .01, E, 4); add("flash_big", 0, E, 3); add("spark_burst", .02, E, 4); add("blast_smoke", .1, E, 3.4)
	if o.floor then add("ground_burst", .02 + (E.Y - o.floor) / size / 420, V(E.X, o.floor, E.Z), 3) end
	for _, s in self.subs do add("flash_small", s.t0, s.o, 2.4 * s.s); add("spark_burst", s.t0, s.o, 1.8 * s.s) end
	self.embers = finished("embers"); if o.charge then self.pull, self.arcs = finished("charge_in"), finished("crackle") end
	if not pro then
		table.insert(list, { a = 0, p = E, s = size, f = Fx.stack(stage, { { "hit", big = 90, color = { hot, main } }, { "hit", at = .05, big = 120, color = { main, INK }, add = 0 }, { "ring", big = 240, color = main }, { "smoke", at = .06, n = 16, big = 60, color = { main, INK }, speed = { 30, 90 } },
			{ "ink", at = .1, n = 12, big = 44, color = INK, speed = { 40, 120 } }, { "spark", n = 60, big = 22, color = { hot, main }, speed = { 160, 520 } }, { "ember", at = .2, n = 40, big = 1.6, color = { hot, second }, speed = { 20, 90 } } }) })
	end
	return self
end

function Blast:update(t)
	local E, size, cool = self.E, self.size, self.cool; local a = (t - self.at) / self.time
	for _, l in self.list do l.f:burst(t, self.at + l.a * self.time, CF(l.p), l.s) end
	if self.embers then self.embers:stream(t, self.at + .35, self.at + 3, CF(E), 1 - U.inv(t, self.at + 1.5, self.at + 3) * .7, 2.4 * size) end
	-- it gathers: everything is pulled in, a small heart beats faster and faster, then a tenth of a second of nothing. That short dark moment is what makes the first frame hit
	if self.charge then
		local from, to = self.at - self.charge, self.at - .1; local u = U.inv(t, from, to); local on = t >= from and t < to; local beat = .8 + .2 * math.sin(u * u * 60)
		if self.pull then self.pull:stream(t, from, to - .1, CF(E), .4 + 1.6 * u, 3 * size) end; if self.arcs then self.arcs:stream(t, from + self.charge * .35, to, CF(E), .5 + u, 3.4 * size) end
		if on then self.heart:at(CF(E) * ANG(t * 3, t * 2, 0), (.06 + .5 * u ^ 3) * beat * size, WHITE); self.flash:set(E, (20 + 80 * u ^ 2) * beat * size, self.main, .25 + .55 * u, 0, 1.2); self.light:set(E, 1 + 5 * u ^ 2 * beat); return end
	end
	if a < 0 or a > 5 then return self:clear() end
	local two = math.floor(a * 24) -- flickers on every second frame, like drawn effects
	for _, s in self.blades do
		local b = a - s.t0
		if b < 0 or b > s.hold + s.gone then s.m:hide() continue end
		local u = U.inv(b, s.hold, s.hold + s.gone); local L = s.len * (.88 + .12 * U.outExpo(b / .09) + .16 * b) * (1 - .55 * u); local out = s.len * (.02 + .85 * U.outCubic(u)) -- first it stands, then it slides out of the middle
		local w = s.w * (1 + .55 * U.decay(b, 0, .035)) * (1 + .13 * (U.hash(two, s.id) - .5)) * (1 - U.smooth(u)) ^ .8
		s.m:at(CFrame.fromMatrix(s.o + s.z * out, s.x, s.y, s.z), V(math.max(w, .01), math.max(w, .01), math.max(L / 100, .001)), cool((1 - U.smooth(u * 2.1)) * (1 - .25 * U.inv(b, .12, s.hold)))) -- the light dies first, the black blade stays a little longer
	end
	if a < .62 then self.core:at(CF(E) * ANG(.4 + a * .9, a * 1.4, .3), math.max((.72 + .68 * U.outExpo((a - .09) / .16)) * (1 - U.smooth(U.inv(a, .3, .62))), .01) * size, cool(1 - .7 * U.ramp(a, .2, .5))) else self.core:hide() end
	if a < .5 then self.heart:at(CF(E) * ANG(a * 3, a * 2, 0), (1.25 + .25 * U.outExpo(a / .08)) * (1 - U.ramp(a, .2, .5) * .98) * size, WHITE) else self.heart:hide() end
	for i, m in self.shell do
		local h = U.hash(i, 21); local u = a / (1.35 + .75 * h); if u >= 1 then m:hide() continue end
		m:at(CF(E) * CFrame.fromAxisAngle(U.unit(i + 7), (.16 + .2 * h) * a), (15 + 165 * (.82 + .4 * h) * (1 - 2 ^ (-a * 2.3))) / 30 * size, cool((1 - U.smooth(u)) ^ 1.3 * (if U.hash(two, i) > .9 then .5 else 1)))
	end
	for _, g in self.rings do
		local b = a - g.t0; local u = b / g.life; if b < 0 or u >= 1 then g.m:hide() continue end
		local k = (g.r0 + (g.r1 - g.r0) * U.outCubic(u)) / 50 * size; g.m:at(CF(E) * g.tilt * ANG(0, g.spin * U.outCubic(u) * 1.6, 0), V(k, 1, k), cool(g.b * (1 - u) ^ 1.25))
	end
	if self.ground then
		local b = a - .02 - (E.Y - self.floor) / size / 420; local r = 6 + 230 * (1 - 2 ^ (-b * 1.7)); local fade = 1 - U.smooth((r - 80) / 140)
		if b < 0 or fade <= .01 then self.ground:hide(); self.crest:hide() else
			local k = r / 50 * size; self.ground:at(CF(E.X, self.floor + .5 * size, E.Z), V(k, 1, k), cool(fade)); self.crest:at(CF(E.X, self.floor, E.Z) * ANG(0, two % 2 * .02, 0), V(k, math.max(.06, 1.5 * math.exp(-r / 75) * (.9 + .2 * U.hash(two, 3))) * size, k), cool(fade ^ 1.6))
		end
	end
	self.debris:show(a); self.splinters:show(a)
	self.flash:set(E, (150 + 190 * U.outExpo(a / .1)) * size, self.pale, if a < .6 then U.decay(a, .05, .075) else 0, 0, 1.6); self.flare:set(E, 330 * (.72 + .28 * U.outExpo(a / .05)) * size, self.hot, math.clamp(1.15 - a / .2, 0, 1), 11 - 20 * a, 2.2)
	self.haze:set(E, (210 + 170 * U.outCubic(a / 1.6)) * size, U.dim(self.main, .85), .8 * U.win(a, -.1, 3.4, .1, 2.9) * (.9 + .1 * U.noise(a * 9, 2)), 0, 1.5); self.light:set(E, 14 * U.decay(a, .06, .16) + 3 * U.win(a, 0, 3.4, .05, 3))
	for j, s in self.subs do
		local b = a - s.t0; if b < 0 or b > .6 then s.heart:hide(); s.glow:hide(); s.star:hide() continue end
		if b < .3 then s.heart:at(CF(s.o) * ANG(b * 5, j, 0), .62 * s.s * (.8 + .4 * U.outExpo(b / .06)) * (1 - .98 * U.ramp(b, .07, .3)) * size, WHITE) else s.heart:hide() end
		s.glow:set(s.o, 74 * s.s * size, self.main, U.decay(b, .03, .1) * .9, 0, 1.2); s.star:set(s.o, 88 * s.s * size, self.pale, math.clamp(1.2 - b / .12, 0, 1), 25 * j + 20 * b, 2)
	end
end
-- everything that is not a particle disappears
function Blast:clear()
	for _, s in self.blades do s.m:hide() end; for _, m in self.shell do m:hide() end; for _, g in self.rings do g.m:hide() end; for _, s in self.subs do s.heart:hide(); s.glow:hide(); s.star:hide() end
	self.core:hide(); self.heart:hide(); if self.ground then self.ground:hide(); self.crest:hide() end; self.debris:hide(); self.splinters:hide(); self.flash:hide(); self.flare:hide(); self.haze:hide(); self.light:hide()
end
return Blast
