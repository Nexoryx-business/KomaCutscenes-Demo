--!nocheck
-- Layers for effects: particles with code-drawn textures, layers of finished effects (Fx.library), debris with real physics, trails, cloth. One layer is never an effect: stack 6 to 12 with different starts, sizes and speeds,
-- and put a mesh with a clear outline in the middle (Shapes). All sizes in studs, all times in seconds of the cutscene clock.
local Kit = script.Parent
local U, Paint = require(Kit.Util), require(Kit.Paint)
local Fx = {}
local V, CF, rad = Vector3.new, CFrame.new, math.rad
local WHITE, rgb = Color3.new(1, 1, 1), Color3.fromRGB

---------------------------------------------------------------- particles
-- starting values for each kind of layer. Every one of them can be overwritten in the stack
Fx.KIND = {
	smoke = { tex = "puff", n = 14, rate = 12, life = { .9, 1.9 }, big = 7, grow = { { 0, .3 }, { .2, .72 }, { 1, 1 } }, alpha = { { 0, 0 }, { .06, .85 }, { .5, .6 }, { 1, 0 } }, speed = { 6, 20 }, drag = 3.2, spin = { -40, 40 }, rise = 3, add = 0 },
	ink = { tex = "ink", n = 12, rate = 12, life = { .5, 1.1 }, big = 7, grow = { { 0, .35 }, { .25, .85 }, { 1, 1 } }, alpha = { { 0, 1 }, { 1, 1 } }, speed = { 10, 34 }, drag = 5, spin = { -60, 60 }, add = 0 },
	fire = { tex = "fire", n = 12, rate = 26, life = { .35, .75 }, big = 4, grow = { { 0, .5 }, { .3, 1 }, { 1, .7 } }, alpha = { { 0, 0 }, { .1, 1 }, { 1, .9 } }, speed = { 3, 9 }, drag = 1, turn = { -14, 14 }, spin = { -20, 20 }, rise = 7, add = .35 },
	dust = { tex = "dust", n = 16, rate = 14, life = { .8, 1.6 }, big = 9, grow = { { 0, .3 }, { .25, .8 }, { 1, 1 } }, alpha = { { 0, 0 }, { .1, .7 }, { 1, 0 } }, speed = { 14, 40 }, drag = 4, spread = { 180, 4 }, dir = "Front", turn = { -8, 8 }, spin = { -8, 8 }, add = 0 },
	spark = { tex = "needle", n = 30, rate = 30, life = { .18, .55 }, big = 2.4, grow = { { 0, .7 }, { .15, 1 }, { 1, 0 } }, alpha = { { 0, 1 }, { .7, 1 }, { 1, 0 } }, speed = { 40, 130 }, drag = 4, fall = 30, along = true, vary = .5, squash = .9, add = 1 },
	ember = { tex = "flake", n = 24, rate = 16, life = { 1.2, 3 }, big = .32, grow = { { 0, 1 }, { .7, .8 }, { 1, 0 } }, alpha = { { 0, 1 }, { 1, 1 } }, speed = { 4, 22 }, drag = 1.6, turn = { 0, 360 }, spin = { -260, 260 }, rise = 3, vary = .6, add = .8 },
	glint = { tex = "glint", n = 1, rate = 4, life = { .16, .3 }, big = 14, grow = { { 0, .3 }, { .18, 1 }, { 1, .1 } }, alpha = { { 0, 1 }, { .5, 1 }, { 1, 0 } }, turn = { -12, 12 }, z = 2, add = 1 },
	hit = { tex = "hit", n = 1, rate = 3, life = { .22, .34 }, big = 18, grow = { { 0, .7 }, { .3, 1 }, { 1, 1.1 } }, alpha = { { 0, 1 }, { 1, 1 } }, turn = { 0, 360 }, z = 1, add = .6 },
	ring = { tex = "ring", n = 1, rate = 3, life = { .35, .5 }, big = 34, grow = { { 0, .08 }, { .12, .5 }, { .4, .85 }, { 1, 1 } }, alpha = { { 0, 1 }, { .3, .9 }, { 1, 0 } }, turn = { 0, 360 }, add = .7 },
	arc = { tex = "arc", n = 5, rate = 14, life = { .12, .3 }, big = 7, grow = { { 0, 1 }, { 1, .9 } }, alpha = { { 0, 1 }, { .8, 1 }, { 1, 0 } }, turn = { 0, 360 }, fps = 22, vary = .5, add = 1 },
	glow = { tex = "glow", n = 1, rate = 6, life = { .3, .5 }, big = 20, grow = { { 0, .6 }, { .1, 1 }, { 1, .8 } }, alpha = { { 0, .8 }, { 1, 0 } }, add = 1 },
	line = { tex = "streak", n = 20, rate = 40, life = { .2, .5 }, big = 10, grow = { { 0, 1 }, { 1, .8 } }, alpha = { { 0, 0 }, { .2, .8 }, { 1, 0 } }, speed = { 60, 160 }, along = true, squash = 0, vary = .5, add = .8 },
	mote = { tex = "core", n = 20, rate = 10, life = { 2, 5 }, big = .14, grow = { { 0, 0 }, { .2, 1 }, { .8, 1 }, { 1, 0 } }, alpha = { { 0, .8 }, { 1, .8 } }, speed = { .3, 1.6 }, vary = .6, add = .6 },
	warp = { tex = "ring", warp = 1, n = 1, rate = 2, life = { .35, .5 }, big = 40, grow = { { 0, .05 }, { .3, .7 }, { 1, 1 } }, alpha = { { 0, 1 }, { 1, 0 } }, add = 0 }, -- bends the picture behind it. Weak graphics levels leave it out
}
local SHAPE = { ball = "Sphere", box = "Box", disc = "Disc", tube = "Cylinder" }
local function numbers(rows, mul, vary)
	local k = {}; for i, r in rows do local v = r[2] * mul; k[i] = NumberSequenceKeypoint.new(r[1], v, math.min(v * (vary or 0), v)) end
	if k[1].Time > 0 then table.insert(k, 1, NumberSequenceKeypoint.new(0, k[1].Value, 0)) end; if k[#k].Time < 1 then table.insert(k, NumberSequenceKeypoint.new(1, k[#k].Value, 0)) end; return NumberSequence.new(k)
end
local function colours(c)
	if typeof(c) == "Color3" then return ColorSequence.new(c) end; if #c == 1 then return ColorSequence.new(c[1]) end
	local k = {}; for i, x in c do k[i] = if typeof(x) == "Color3" then ColorSequenceKeypoint.new((i - 1) / (#c - 1), x) else ColorSequenceKeypoint.new(x[1], x[2]) end; return ColorSequence.new(k)
end
Fx.colours, Fx.numbers = colours, numbers

-- layers = { { "smoke", at = .05, big = 12, color = { hot, main, dark }, ... }, ... }   Options of a layer:
--   at = seconds after the hit   n = how many at once   rate = how many per second (stream)   life = { from, to }   big = largest size   grow, alpha = { { share of life, share } ... }   vary = how uneven the sizes are, 0..1
--   color = one colour or a list over its life   add = 0 (paint, can be dark) .. 1 (light)   bright   speed = { from, to }   drag   rise / fall = studs/s²   force = Vector3
--   spread = { x, y } degrees, or "all"   dir = Top, Front, Bottom ...   along = points where it flies   flat = lies across its flight   turn, spin = degrees   squash = -1..1 (+ narrow and tall)
--   from = { "ball" | "box" | "disc" | "tube", size, skin = only its surface, inward = flies to the middle }   fps = the drawings run in a loop   z = nearer to the camera   stay = moves along with the source   tex, warp
--   strength = 0..1 of the whole layer   lit = 0..1 how much the light of the map colours it (0 = shows its own colour)
--   The source looks along -Z of the CFrame you give. "Top" is its +Y, "Front" its -Z. spread = { around X, around Z } of that direction. A "tube" stands along +Y
function Fx.stack(stage, layers)
	local s = { list = {} }
	for i, raw in layers do
		local o = table.clone(Fx.KIND[raw[1]] or error("no kind of layer called " .. tostring(raw[1]))); for k, v in raw do o[k] = v end
		local p = Instance.new("Part"); p.Name = o[1]; p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.CastShadow = true, false, false, false, 1, false; p.CFrame = stage.HIDE
		local src = o.from or {}; local size = src[2] or .1; size = if typeof(size) == "Vector3" then size else V(size, size, size); p.Size = size:Max(V(.05, .05, .05))
		local e = Instance.new("ParticleEmitter"); e.Enabled = false; e.Rate = o.rate; e.Lifetime = NumberRange.new(o.life[1], o.life[2]); e.LightInfluence, e.LightEmission, e.Brightness = o.lit or 0, o.add or 0, o.bright or 1; e.Color = colours(o.color or WHITE)
		local tex = Paint.get(o.tex); if o.warp then e.WarpContent = tex; e.TextureContent = tex; e.WarpSize = NumberSequence.new(o.warp) else e.TextureContent = tex end
		if Paint.FLIP[o.tex] then e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4; if o.fps then e.FlipbookMode = Enum.ParticleFlipbookMode.Loop; e.FlipbookFramerate = NumberRange.new(o.fps); e.FlipbookStartRandom = true else e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot; e.FlipbookBlendFrames = o.tex ~= "ink" and o.tex ~= "hit" end end
		local a = {}; for k, r in o.alpha do a[k] = NumberSequenceKeypoint.new(r[1], 1 - math.clamp(r[2] * (o.strength or 1), 0, .99)) end; if a[1].Time > 0 then table.insert(a, 1, NumberSequenceKeypoint.new(0, a[1].Value)) end; if a[#a].Time < 1 then table.insert(a, NumberSequenceKeypoint.new(1, a[#a].Value)) end; e.Transparency = NumberSequence.new(a)
		e.Drag = o.drag or 0; local sp = o.spread or (o.speed and "all") or { 0, 0 }; e.SpreadAngle = if sp == "all" then Vector2.new(180, 180) else Vector2.new(sp[1], sp[2]); e.EmissionDirection = Enum.NormalId[o.dir or "Top"]
		e.Rotation = NumberRange.new((o.turn or { 0, 0 })[1], (o.turn or { 0, 0 })[2]); e.RotSpeed = NumberRange.new((o.spin or { 0, 0 })[1], (o.spin or { 0, 0 })[2]); e.Squash = NumberSequence.new(o.squash or 0); e.ZOffset = o.z or 0; e.LockedToPart = o.stay or false
		if o.along then e.Orientation = Enum.ParticleOrientation.VelocityParallel elseif o.flat then e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular end
		if src[1] then e.Shape = Enum.ParticleEmitterShape[SHAPE[src[1]]]; e.ShapeStyle = if src.skin then Enum.ParticleEmitterShapeStyle.Surface else Enum.ParticleEmitterShapeStyle.Volume; if src.inward then e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward; e.SpreadAngle = Vector2.zero end end
		e.Parent = p; p.Parent = stage.folder; table.insert(stage.emitters, e); e.TimeScale = stage.speed or 1
		s.list[i] = { o = o, p = p, e = e, size = p.Size, scale = 0 }
	end
	local function scaled(l, k)
		if math.abs(l.scale - k) < .01 then return end; l.scale = k; local o = l.o; l.p.Size = l.size * k; l.e.Size = numbers(o.grow, o.big * k, o.vary or .25)
		local v = o.speed or { 0, 0 }; l.e.Speed = NumberRange.new(v[1] * k, v[2] * k); l.e.Acceleration = ((o.force or V(0, 0, 0)) + V(0, (o.rise or 0) - (o.fall or 0), 0)) * k
	end
	for _, l in s.list do scaled(l, 1) end
	-- fires once when the clock passes "at" (each layer after its own delay). Call it every frame. cf = where, relative to the stage
	function s:burst(t, at, cf, scale)
		for _, l in self.list do local x = at + (l.o.at or 0); if stage.prev <= x and t > x then scaled(l, scale or 1); l.p.CFrame = stage.origin * cf; l.e:Emit(l.o.n); stage.shown[self] = true end end
	end
	-- runs between two times. Call it every frame, cf may move. amount = 0..1 or more
	function s:stream(t, from, to, cf, amount, scale)
		local on = t >= from and t < to and (amount or 1) > .01
		for _, l in self.list do local go = on and t >= from + (l.o.at or 0); if go then scaled(l, scale or 1); l.p.CFrame = stage.origin * cf; l.e.Rate = l.o.rate * (amount or 1); stage.shown[self] = true end; if l.e.Enabled ~= go then l.e.Enabled = go end end
	end
	function s:hide() stage.shown[self] = nil; for _, l in self.list do l.e.Enabled = false; l.e:Clear() end end -- everything gone at once: for cuts and blackouts
	return s
end

---------------------------------------------------------------- finished effects
-- plays the particle layers of a finished effect on the clock of the show: those in Cutscene/Library, a pack the person owns, or their own work. The maker's textures, curves and timing stay,
-- which is why such layers look better than layers invented from zero. source = any Instance with ParticleEmitters inside. Its pivot becomes the source of the effect. The attributes EmitCount, EmitDelay and EmitDuration are used if they exist
-- o = { scale = 1, hue = Color3 (every colour turns to this hue; black, white and brightness stay), bright = highest Brightness allowed (most effects were tuned for bright maps and turn white on black), amount = times as many, only = { names }, skip = { names } }
-- After that like a stack: fx:burst(t, at, cf, scale) or fx:stream(t, from, to, cf, amount, scale)
function Fx.library(stage, source, o)
	o = o or {}; local s = { list = {} }; local pv = if source:IsA("PVInstance") then source else source:FindFirstChildWhichIsA("PVInstance", true); local home = if source:IsA("Attachment") then source.WorldCFrame elseif pv then pv:GetPivot() else CF()
	local function map(seq, k) local r = {}; for i, q in seq.Keypoints do r[i] = NumberSequenceKeypoint.new(q.Time, q.Value * k, q.Envelope * k) end; return NumberSequence.new(r) end
	local function span(r, k) return NumberRange.new(r.Min * k, r.Max * k) end; local hue = o.hue and (o.hue:ToHSV())
	local all = source:GetDescendants(); if source:IsA("ParticleEmitter") then table.insert(all, source) end
	for _, raw in all do
		if not raw:IsA("ParticleEmitter") or (not o.pixels and (raw.Name:lower():find("pixel") or raw.Name == "the little balls")) or (o.only and not table.find(o.only, raw.Name)) or (o.skip and table.find(o.skip, raw.Name)) then continue end
		local host = raw.Parent; local part = host and host:IsA("BasePart"); local p = Instance.new("Part"); p.Name = raw.Name; p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1; p.Size = if part then host.Size else V(.05, .05, .05); p.CFrame = stage.HIDE
		local e = raw:Clone(); local ts = if raw.TimeScale > 0 then raw.TimeScale else 1; e.Enabled, e.LightInfluence = false, 0; e.Lifetime = span(e.Lifetime, 1 / ts); e.Drag *= ts; e.RotSpeed = span(e.RotSpeed, ts); if o.bright then e.Brightness = math.min(e.Brightness, o.bright) end
		if hue then local r = {}; for i, q in e.Color.Keypoints do local _, sat, v = q.Value:ToHSV(); r[i] = ColorSequenceKeypoint.new(q.Time, if sat < .06 then q.Value else Color3.fromHSV(hue, sat, v)) end; e.Color = ColorSequence.new(r) end
		e.TimeScale = stage.speed or 1; e.Parent = p; p.Parent = stage.folder; table.insert(stage.emitters, e)
		local wait = raw:GetAttribute("EmitDelay") or 0; local n = raw:GetAttribute("EmitCount") or math.max(1, raw.Rate * .2)
		table.insert(s.list, { p = p, e = e, off = home:ToObjectSpace(if part then host.CFrame elseif host and host:IsA("Attachment") then host.WorldCFrame else home), size = p.Size, grow = e.Size, speed = span(raw.Speed, ts), force = raw.Acceleration * ts * ts, z = raw.ZOffset, rate = raw.Rate * ts, n = math.max(1, math.floor(n * (o.amount or 1) + .5)), at = wait / ts, dur = (raw:GetAttribute("EmitDuration") or 0) / ts, scale = 0 })
	end
	if #s.list == 0 then error("no particle layers in " .. source:GetFullName()) end
	local function scaled(l, k) k *= o.scale or 1; if math.abs(l.scale - k) < .01 then return end; l.scale = k; l.p.Size = l.size * k; l.e.Size = map(l.grow, k); l.e.Speed = span(l.speed, k); l.e.Acceleration = l.force * k; l.e.ZOffset = l.z * k end
	local function put(l, cf, scale) scaled(l, scale or 1); l.p.CFrame = stage.origin * cf * (l.off.Rotation + l.off.Position * l.scale); stage.shown[s] = true end
	for _, l in s.list do scaled(l, 1) end
	function s:burst(t, at, cf, scale)
		for _, l in self.list do local x = at + l.at; if stage.prev <= x and t > x then put(l, cf, scale); l.e:Emit(l.n) end; if l.dur > 0 then local go = t > x and t < x + l.dur; if go then put(l, cf, scale); l.e.Rate = l.rate end; if l.e.Enabled ~= go then l.e.Enabled = go end end end
	end
	function s:stream(t, from, to, cf, amount, scale)
		local on = t >= from and t < to and (amount or 1) > .01; for _, l in self.list do local go = on and t >= from + l.at; if go then put(l, cf, scale); l.e.Rate = l.rate * (amount or 1) * (o.amount or 1) end; if l.e.Enabled ~= go then l.e.Enabled = go end end
	end
	function s:hide() stage.shown[self] = nil; for _, l in self.list do l.e.Enabled = false; l.e:Clear() end end
	return s
end

---------------------------------------------------------------- debris: thrown, turning, falling, bouncing. Worked out while loading, so it can be frozen like everything else
-- o = { cf = where it starts, n, seed, looks = { mesh objects to copy } or nil for sharp glowing splinters, size = { from, to } in studs (with looks: how many times as big as the mesh you give), dir = Vector3, cone = degrees around it (180 = all), speed = { from, to }, spread = studs around the start,
--       gravity, drag, spin = degrees/s, floor = height where it lands, bounce, life = { from, to } (nil = it stays), color or { hot, cold }, delay = most seconds a piece starts later }
function Fx.pieces(stage, o)
	local list, rate = {}, 30; local seed = o.seed or 1; local dir = (o.dir or V(0, 1, 0)).Unit; local base = CFrame.lookAt(Vector3.zero, dir, if math.abs(dir.Y) > .9 then V(1, 0, 0) else V(0, 1, 0)); local cone = o.cone or 60
	for i = 1, o.n or 30 do
		local h = function(k) return U.hash(seed * 13.7 + i, k) end; local size = U.lerp(o.size[1], o.size[2], h(1) ^ 2.4) -- few big ones, many small
		local ang, tilt = h(2) * 2 * math.pi, rad(cone) * h(3) ^ .6; local d = base * V(math.sin(tilt) * math.cos(ang), math.sin(tilt) * math.sin(ang), -math.cos(tilt)); local v = d * U.lerp(o.speed[1], o.speed[2], h(4)) * (1.15 - .4 * h(1) ^ 2.4)
		local p = o.cf.Position + (if o.spread then U.unit(seed + i * 3.1) * o.spread * h(5) ^ .5 else Vector3.zero); local axis, w = U.unit(seed + i * 7.7), rad(o.spin or 420) * (.35 + h(6)) * (1.3 - .7 * h(1)); local rot = CFrame.fromAxisAngle(U.unit(seed + i), h(7) * 6)
		local life = if o.life then U.lerp(o.life[1], o.life[2], h(8)) else (o.keep or 6); local path = { rot + p }; local still
		for f = 1, math.floor(life * rate) do
			local dt = 1 / rate; v = v * math.exp(-(o.drag or .5) * dt) + V(0, -(o.gravity or 60) * dt, 0); p += v * dt; rot = CFrame.fromAxisAngle(axis, w * dt) * rot
			if o.floor and p.Y < o.floor + size * .3 then p = V(p.X, o.floor + size * .3, p.Z); if math.abs(v.Y) < 6 then v = V(v.X * .55, 0, v.Z * .55); w *= .5; if v.Magnitude < .6 then still = true end else v = V(v.X * .62, -v.Y * (o.bounce or .32), v.Z * .62); w *= .6 end end
			path[f + 1] = rot + p; if still then break end
		end
		local look; if o.looks then look = stage:copy(o.looks[(i - 1) % #o.looks + 1], "Piece", true) else
			local q = Instance.new(if i % 3 == 0 then "WedgePart" elseif i % 3 == 1 then "CornerWedgePart" else "Part"); q.Size = V(size * (.18 + .3 * h(9)), size, size * (.1 + .2 * h(10))); q.Material, q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow = Enum.Material.Neon, true, false, false, false, false; q.CFrame = stage.HIDE; q.Parent = stage.folder; look = q end
		list[i] = { path = path, size = size, look = look, life = o.life and life, late = (o.delay or 0) * h(11) }
	end
	local set, first = { list = list }, {}; local hot, cold = o.color, nil; if type(o.color) == "table" then hot, cold = o.color[1], o.color[2] end; hot = hot or WHITE; cold = cold or hot
	function set:show(t) -- t = seconds since the hit
		stage.shown[self] = true; local parts, cfs = {}, {}
		for i, q in list do
			local x = (t - q.late) * rate; local gone = x < 0 or (q.life and t - q.late > q.life)
			if gone then if first[i] then first[i] = nil; if o.looks then q.look:hide() else q.look.CFrame = stage.HIDE end end continue end
			local k = math.min(math.floor(x) + 1, #q.path); local cf = if k < #q.path then q.path[k]:Lerp(q.path[k + 1], x - k + 1) else q.path[k]
			if o.looks then if not first[i] or k < #q.path then q.look:at(cf, if first[i] then nil else q.size) end
			else table.insert(parts, q.look); table.insert(cfs, stage.origin * cf); local c = math.floor((if q.life then (t - q.late) / q.life else math.min(t, 1)) * 12); if q.c ~= c then q.c = c; q.look.Color = U.neon(hot:Lerp(cold, c / 12)) end end
			first[i] = true
		end
		if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
	end
	function set:hide() stage.shown[self] = nil; for i, q in list do first[i] = nil; if o.looks then q.look:hide() else q.look.CFrame = stage.HIDE end end end
	return set
end

---------------------------------------------------------------- bands: trails, cloth, ropes of light
-- a soft glowing band through points, for energy and light. o = { width = studs or function(u), color = one or a list, alpha = number or function(u), tex = "energy" | "band" | nil (plain), add = 0..1, lit = 0..1 (1 = takes the light of the map, for cloth), bright }
-- band:set(points, strength 0..1)
function Fx.band(stage, count, o)
	local p = Instance.new("Part"); p.Name = "Band"; p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = true, false, false, false, 1, V(.05, .05, .05); p.CFrame = stage.origin; p.Parent = stage.folder; local at, beams = {}, {}
	local width = if type(o.width) == "function" then o.width else function() return o.width or 1 end; local cs = colours(o.color or WHITE).Keypoints
	local function col(u) for i = 1, #cs - 1 do local a, b = cs[i], cs[i + 1]; if u <= b.Time then return a.Value:Lerp(b.Value, (u - a.Time) / math.max(b.Time - a.Time, 1e-4)) end end return cs[#cs].Value end
	local alpha = if type(o.alpha) == "function" then o.alpha else function() return o.alpha or 1 end
	for i = 1, count do at[i] = Instance.new("Attachment"); at[i].Parent = p end
	for i = 1, count - 1 do
		local b, u0, u1 = Instance.new("Beam"), (i - 1) / (count - 1), i / (count - 1); b.Attachment0, b.Attachment1 = at[i], at[i + 1]; b.FaceCamera = o.flat ~= true; b.Width0, b.Width1 = width(u0), width(u1); b.Color = ColorSequence.new(col(u0), col(u1)); b.Segments = 6; b.LightInfluence, b.LightEmission, b.Brightness = o.lit or 0, o.add or 0, o.bright or 1
		if o.tex then b.TextureContent = Paint.get(o.tex); b.TextureMode = Enum.TextureMode.Stretch; b.TextureSpeed = 0 end; b.Enabled = false; b.Parent = p; beams[i] = b
	end
	local band = { shownAs = -1 }
	function band:set(points, strength)
		strength = strength or 1; if strength <= .01 then return self:hide() end; stage.shown[self] = true
		for i = 1, count do local a, b = points[math.max(i - 1, 1)], points[math.min(i + 1, count)]; local d = b - a; local x = if d.Magnitude > 1e-4 then d.Unit else V(1, 0, 0); local up = if math.abs(x.Y) > .98 then V(0, 0, 1) else V(0, 1, 0); local z = x:Cross(up).Unit; at[i].CFrame = CFrame.fromMatrix(points[i], x, z:Cross(x), z) end
		for i, b in beams do local l = (points[i + 1] - points[i]).Magnitude; b.CurveSize0, b.CurveSize1 = l * .33, l * .33; b.Enabled = l > 1e-3 end
		local q = math.floor(strength * 40 + .5); if q ~= self.shownAs then self.shownAs = q; for i, b in beams do b.Transparency = NumberSequence.new(1 - math.clamp(alpha((i - 1) / (count - 1)) * strength, 0, 1), 1 - math.clamp(alpha(i / (count - 1)) * strength, 0, 1)) end end
	end
	function band:hide() if stage.shown[self] then stage.shown[self] = nil; for _, b in beams do b.Enabled = false end end end
	return band
end
-- real cloth: capes, scarves, flags, long hair. One mesh that bends every frame, no seams. Use at most four in one scene
-- o = { ropes = { rope, rope, ... } from Motion:rope, side by side (2 to 5; one rope works too, then width = studs, taper = 0..1), top, bottom = colours, fold = how deep the folds are 0..1, folds = how many between two ropes, material }
-- cloth:show(t)
function Fx.cloth(stage, o)
	local AS = game:GetService("AssetService"); local ropes = o.ropes; local single = #ropes == 1; local rows = #ropes[1]:at(0); local fine = if single then 4 else 5; local cols = if single then 5 else (#ropes - 1) * fine + 1; local R = o.reach or 24; local depth, folds, wide = o.fold or .5, o.folds or 1.5, (o.width or 1) / 2
	local em = require(script.Parent.Mesh).blank(); local ids, nrm, col = {}, {}, {}
	for _, c in { V(R, R, R), V(-R, -R, -R) } do em:AddTriangle(em:AddVertex(c), em:AddVertex(c + V(.001, 0, 0)), em:AddVertex(c + V(0, .001, 0))) end -- two specks that keep the size of the mesh the same
	local function wave(c, r) return (c - 1) / fine * folds * 2 * math.pi + math.sin(r * .55) * .5 + c * .13 end
	local a, b = o.top or WHITE, o.bottom or o.top or WHITE
	for r = 1, rows do ids[r], nrm[r], col[r] = {}, {}, {}; for c = 1, cols do local down = (r - 1) / (rows - 1); ids[r][c] = em:AddVertex(V(c * .1, -r * .1, 0)); nrm[r][c] = em:AddNormal(V(0, 0, 1)); col[r][c] = em:AddColor(U.dim(a:Lerp(b, down), 1 - depth * (.3 + .7 * down) * (.5 - .5 * math.cos(wave(c, r))) * .75), 1) end end
	local function face(r1, c1, r2, c2, r3, c3) local f = em:AddTriangle(ids[r1][c1], ids[r2][c2], ids[r3][c3]); em:SetFaceColors(f, { col[r1][c1], col[r2][c2], col[r3][c3] }); em:SetFaceNormals(f, { nrm[r1][c1], nrm[r2][c2], nrm[r3][c3] }) end
	for r = 1, rows - 1 do for c = 1, cols - 1 do face(r, c, r + 1, c, r + 1, c + 1); face(r, c, r + 1, c + 1, r, c + 1) end end
	local part = AS:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box }); part.Name = "Cloth"; part.Material = o.material or Enum.Material.SmoothPlastic; part.DoubleSided = true; part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false; stage:keep(part); table.insert(stage.junk, em)
	local cloth, at = {}, {}; for r = 1, rows do at[r] = {} end
	function cloth:show(t)
		stage.shown[self] = true; local pts = {}; for i, r in ropes do pts[i] = r:at(t) end; local mid = pts[math.ceil(#pts / 2)][1]; local across = if single then ropes[1].side(t) else nil
		for r = 1, rows do
			local r0, r1 = math.max(r - 1, 1), math.min(r + 1, rows); local down = (r - 1) / (rows - 1); local along = pts[1][r1] - pts[1][r0]
			for c = 1, cols do
				local p, side; if single then side = across - along * (across:Dot(along) / math.max(along:Dot(along), 1e-4)); side = if side.Magnitude > 1e-3 then side.Unit else V(1, 0, 0); p = pts[1][r] + side * ((c - 1) / (cols - 1) * 2 - 1) * wide * (1 - (o.taper or 0) * down) else local x = (c - 1) / fine; local i = math.min(math.floor(x) + 1, #pts - 1); p = pts[i][r]:Lerp(pts[i + 1][r], x - i + 1); side = pts[i + 1][r] - pts[i][r] end
				local n = side:Cross(along); if n.Magnitude > 1e-5 then p += n.Unit * math.cos(wave(c, r)) * depth * .3 * down ^ .8 end; at[r][c] = p; em:SetPosition(ids[r][c], p - mid)
			end
		end
		for r = 1, rows do for c = 1, cols do local n = (at[r][math.min(c + 1, cols)] - at[r][math.max(c - 1, 1)]):Cross(at[math.max(r - 1, 1)][c] - at[math.min(r + 1, rows)][c]); if n.Magnitude > 1e-6 then em:SetNormal(nrm[r][c], n.Unit) end end end
		part.CFrame = stage.origin * CF(mid)
	end
	function cloth:hide() if stage.shown[self] then stage.shown[self] = nil; part.CFrame = stage.HIDE end end
	return cloth
end
-- a surface that bends in every frame: water, sand, a wave, a flag, a sheet of light. One mesh. Keep it under about 1,400 corners and use one or two at a time
-- o = { cols, rows, reach = studs from its middle to the furthest corner it ever has, color, material, shadow, flip }. Its light side looks up when u runs to +X and v to +Z; when it looks wrong or black, set flip = true
-- surface:show(place, colour)   place = function(u, v) return Vector3 end, u across and v along, both 0..1   colour = function(u, v, normal) return Color3 end, or nil when it stays the same
function Fx.surface(stage, o)
	local cols, rows, R = o.cols or 24, o.rows or 16, o.reach or 60; local em = require(script.Parent.Mesh).blank(); local ids, nrm, col, at = {}, {}, {}, {}; local glows = o.material == Enum.Material.Neon
	for _, c in { V(R, R, R), V(-R, -R, -R) } do em:AddTriangle(em:AddVertex(c), em:AddVertex(c + V(.001, 0, 0)), em:AddVertex(c + V(0, .001, 0))) end -- two specks that keep the size of the mesh the same
	local function see(c) return if glows then U.neon(c) else c end
	for r = 1, rows do ids[r], nrm[r], col[r], at[r] = {}, {}, {}, {}; for c = 1, cols do ids[r][c] = em:AddVertex(V(c * .1, r * .1, 0)); nrm[r][c] = em:AddNormal(V(0, 1, 0)); col[r][c] = em:AddColor(see(o.color or WHITE), 1) end end
	local function face(r1, c1, r2, c2, r3, c3) local f = em:AddTriangle(ids[r1][c1], ids[r2][c2], ids[r3][c3]); em:SetFaceColors(f, { col[r1][c1], col[r2][c2], col[r3][c3] }); em:SetFaceNormals(f, { nrm[r1][c1], nrm[r2][c2], nrm[r3][c3] }) end
	for r = 1, rows - 1 do for c = 1, cols - 1 do face(r, c, r + 1, c, r + 1, c + 1); face(r, c, r + 1, c + 1, r, c + 1) end end
	local part = game:GetService("AssetService"):CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box }); part.Name = "Surface"; part.Material = o.material or Enum.Material.SmoothPlastic; part.DoubleSided = true; part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, o.shadow or false; stage:keep(part); table.insert(stage.junk, em)
	local s = {}
	function s:show(place, colour)
		stage.shown[self] = true; local mid = place(.5, .5)
		for r = 1, rows do for c = 1, cols do local p = place((c - 1) / (cols - 1), (r - 1) / (rows - 1)); at[r][c] = p; em:SetPosition(ids[r][c], p - mid) end end
		for r = 1, rows do for c = 1, cols do
			local n = (at[math.min(r + 1, rows)][c] - at[math.max(r - 1, 1)][c]):Cross(at[r][math.min(c + 1, cols)] - at[r][math.max(c - 1, 1)]); n = if n.Magnitude > 1e-6 then (if o.flip then -n.Unit else n.Unit) else V(0, 1, 0); em:SetNormal(nrm[r][c], n)
			if colour then em:SetColor(col[r][c], see(colour((c - 1) / (cols - 1), (r - 1) / (rows - 1), n))) end
		end end
		part.CFrame = stage.origin * CF(mid)
	end
	function s:hide() if stage.shown[self] then stage.shown[self] = nil; part.CFrame = stage.HIDE end end
	return s
end
-- a trail behind anything whose place is a function of time, such as function(t) return motion:tip("ra", t, 3) end. o = like band, plus points, time = length in seconds, since = when it may begin
-- trail:show(t, strength)
function Fx.trail(stage, where, o)
	local n = o.points or 12; o = table.clone(o); local w = o.width; if type(w) ~= "function" then o.width = function(u) return (w or 1) * (1 - u) ^ .8 end end; if not o.alpha then o.alpha = function(u) return (1 - u) ^ 1.2 end end
	local band = Fx.band(stage, n, o); local trail = { band = band }
	function trail:show(t, strength) local pts = {}; for i = 1, n do pts[i] = where(math.max(t - (i - 1) / (n - 1) * (o.time or .3), o.since or 0)) end; band:set(pts, strength) end
	function trail:hide() band:hide() end
	return trail
end
-- the sheet a blade leaves in the air: one mesh with a sharp outline, black at the back, colour in the middle, nearly white at the edge, thin to a point at its tail. blade = anything with point(t, u)
-- o = { time = seconds it reaches back (.1 light, .16 heavy), from = where on the blade it begins 0..1, hot, main, dark = colours, since }. slash:show(t, strength): give strength only around the hits, U.win(t, hit - .07, hit + .2, .03, .12). Then the blow is one clean stroke and not a ribbon that hangs on the sword all the time
function Fx.slash(stage, blade, o)
	o = o or {}; local n = o.points or 22; local hot, main, dark = o.hot or rgb(255, 250, 240), o.main or rgb(120, 190, 255), o.dark or rgb(4, 6, 10); local sheet = Fx.surface(stage, { cols = n, rows = 6, reach = o.reach or 16, material = Enum.Material.Neon }); local slash, coloured = {}, false
	local EDGE = { 0, .3, .62, .86, .97, 1 }; local C = { dark, dark, main, hot, hot, main }
	function slash:show(t, strength)
		strength = strength or 1; if strength <= .02 then return self:hide() end; local back = (o.time or .13) * strength; local a = o.from or .3
		sheet:show(function(u, v) local q = math.max(t - back * u, o.since or -1e9); local e = EDGE[math.floor(v * 5 + .5) + 1]; local inner = a + (1 - a) * (u ^ 1.3 * .97 + (1 - strength) * .5 * (1 - u)); return blade:point(q, math.min(inner, 1.02) + (1.03 - math.min(inner, 1.02)) * e) end,
			if coloured then nil else function(u, v) local i = math.floor(v * 5 + .5) + 1; return C[i]:Lerp(dark, U.smooth(u * 1.15 - .15) * (if i > 3 then .75 else .9)) end); coloured = true
	end
	function slash:hide() sheet:hide() end
	return slash
end
return Fx
