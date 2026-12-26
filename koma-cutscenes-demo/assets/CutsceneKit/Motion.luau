--!nocheck
-- Acting. You give the key poses and the actions, Motion makes a body with weight out of them: it winds up, overshoots, settles, and its arms and head arrive later than its chest.
-- Everything is worked out once while loading, so any moment can still be frozen: motion:at(t).
local Kit = script.Parent
local U = require(Kit.Util)
local Motion = {}; Motion.__index = Motion
local V, CF, rad = Vector3.new, CFrame.new, math.rad

-- One pose. All parts are optional, angles in degrees:
--   at = point on the ground between the feet   face = heading (0 looks along -Z, 90 to the left)   down = how far the hips sink
--   lean = chest back (+) or forward (-)   roll = chest to the side   twist = chest turns while the legs stay
--   h, ra, la, rl, ll = { lift forward, turn, spread } for head, right arm, left arm, right leg, left leg
--   ho, rao, lao, rlo, llo = { right, up, back } in studs: that limb leaves its socket. This is how R6 bends knees and shoulders it does not have:
--   a leg that slides up into the body reads as a bent knee, an arm that slides forward as a reach. Walking 0.2 to 0.7, running 0.6 to 1, a hit 0.8 to 1.5, standing 0.1
local BODY = { "face", "lean", "roll", "twist", "down" }
local LIMB = { "h", "ra", "la", "rl", "ll" }
local OUT = { "ho", "rao", "lao", "rlo", "llo" }
local N = 38 -- 3 position, 5 body, 15 angles of limbs, 15 studs out of the socket. The stretch of the four limbs follows as numbers 39 to 42
local PIVOT = { h = V(0, 1, 0), ra = V(1, .5, 0), la = V(-1, .5, 0), rl = V(1, -1, 0), ll = V(-1, -1, 0) }
local OFF = { h = V(0, .5, 0), ra = V(.5, -.5, 0), la = V(-.5, -.5, 0), rl = V(-.5, -1, 0), ll = V(.5, -1, 0) }
local INDEX = { face = 4, lean = 5, roll = 6, twist = 7, down = 8, h = 9, ra = 12, la = 15, rl = 18, ll = 21 }

-- Good key poses are uneven: weight on one leg, shoulders against hips, the head somewhere else than the chest. Add your own, these are only a start
Motion.POSES = {
	stand = { lean = -1, twist = 6, roll = 1, h = { 2, -8, 0 }, ra = { 4, 0, 5 }, la = { -3, 0, -6 }, rl = { 4, 0, 4 }, ll = { -5, 0, -4 } },
	tired = { lean = -12, roll = 3, down = .12, h = { -22, 6, 0 }, ra = { 14, 0, 3 }, la = { 9, 0, -3 }, rl = { 14, 0, 5 }, ll = { 0, 0, -5 } },
	proud = { lean = 6, twist = -10, h = { 8, 12, 0 }, ra = { -10, 0, 12 }, la = { -8, 0, -14 }, rl = { -8, 0, 7 }, ll = { 6, 0, -7 } },
	wary = { lean = -9, twist = 24, down = .2, h = { -2, -26, 0 }, ra = { 26, 0, 12 }, la = { 38, 0, -8 }, rl = { -18, 0, 8 }, ll = { 24, 0, -6 } },
	crouch = { lean = -38, down = .95, twist = 12, h = { 30, -10, 0 }, ra = { -18, 0, 24 }, la = { 58, 0, -14 }, rl = { 50, 0, 10 }, ll = { 4, 0, -8 }, rao = { 0, 0, .2 }, lao = { 0, 0, -.3 }, rlo = { .1, .85, -.5 }, llo = { -.1, .75, .3 } },
	kneel = { lean = -22, down = 1.15, roll = 3, h = { -14, 0, 0 }, ra = { 44, 0, 6 }, la = { -30, 0, -26 }, rl = { 34, 0, 8 }, ll = { -46, 0, -7 }, rlo = { .1, 1.05, -.9 }, llo = { 0, .35, .2 } },
	windup = { lean = 14, twist = -38, roll = -6, down = .3, h = { -4, 30, 0 }, ra = { 205, 0, 18 }, la = { 72, 0, -14 }, rl = { -34, 0, 10 }, ll = { 14, 0, -8 }, rao = { .1, .25, .45 }, lao = { 0, .05, -.35 }, llo = { -.05, .3, -.4 } },
	strike = { lean = -30, twist = 42, roll = 8, down = .55, h = { 12, -30, 0 }, ra = { 82, -20, -24 }, la = { -52, 0, -30 }, rl = { 42, 0, 6 }, ll = { -16, 0, -8 }, rao = { -.25, .05, -.75 }, lao = { .1, .05, .2 }, rlo = { 0, .5, -.6 }, llo = { 0, 0, .35 } },
	follow = { lean = -40, twist = 64, roll = 12, down = .7, h = { 24, -40, 0 }, ra = { 8, 0, -44 }, la = { -70, 0, -38 }, rl = { 54, 0, 6 }, ll = { -8, 0, -8 }, rao = { -.3, -.1, -.45 }, lao = { .1, .1, .25 }, rlo = { 0, .65, -.6 }, llo = { 0, 0, .4 } },
	pull = { lean = 26, down = .5, twist = 6, h = { -14, 0, 0 }, ra = { 84, 0, -8 }, la = { 84, 0, 8 }, rl = { 38, 0, 8 }, ll = { 10, 0, -8 }, rao = { -.1, 0, -.7 }, lao = { .1, 0, -.6 } },
	push = { lean = -32, down = .5, h = { 20, 0, 0 }, ra = { 104, 0, -6 }, la = { 104, 0, 6 }, rl = { 48, 0, 7 }, ll = { -14, 0, -7 }, rao = { -.1, 0, -.55 }, lao = { .1, 0, -.6 }, rlo = { 0, .45, -.45 }, llo = { 0, 0, .3 } },
	shield = { lean = 12, twist = 22, down = .3, h = { -16, 20, 0 }, ra = { 118, 0, -34 }, la = { 58, 0, 16 }, rl = { -24, 0, 6 }, ll = { 26, 0, -7 }, rao = { -.35, 0, -.4 }, lao = { .2, 0, -.3 } },
	hurt = { lean = -30, roll = -10, twist = 16, down = .3, h = { -24, 14, 0 }, ra = { 30, 0, -40 }, la = { -14, 0, -24 }, rl = { 34, 0, 6 }, ll = { 14, 0, -10 }, rao = { -.4, -.15, -.35 }, lao = { 0, -.2, 0 }, rlo = { 0, .3, -.25 } },
	thrown = { lean = 40, twist = 14, roll = -12, h = { -30, 0, 0 }, ra = { 112, 0, 34 }, la = { 88, 0, -46 }, rl = { 46, 0, 14 }, ll = { 18, 0, -20 }, rao = { .1, .1, -.6 }, lao = { -.1, 0, -.5 }, rlo = { 0, .3, -.5 }, llo = { 0, .1, -.3 } },
	adrift = { lean = 10, roll = 8, h = { 16, -10, 0 }, ra = { -18, 0, 52 }, la = { 24, 0, -34 }, rl = { -16, 0, 8 }, ll = { 20, 0, -12 }, rao = { .1, .15, .1 }, lao = { -.1, .1, -.15 }, rlo = { 0, .15, .1 }, llo = { 0, .5, -.3 } },
	leap = { lean = -16, twist = 18, h = { 14, 0, 0 }, ra = { 150, 0, 16 }, la = { -40, 0, -34 }, rl = { -46, 0, 8 }, ll = { 34, 0, -6 }, rao = { 0, .35, -.3 }, lao = { 0, .1, .3 }, rlo = { 0, .1, .2 }, llo = { 0, .9, -.5 } },
	armed = { lean = -7, twist = -18, roll = 1, down = .28, h = { 4, 15, 0 }, ra = { 34, 0, 12 }, la = { 20, 0, -13 }, rl = { -16, 0, 7 }, ll = { 18, 0, -6 }, rao = { 0, 0, -.12 }, lao = { 0, 0, -.1 } },
	dive = { lean = -86, h = { 34, 0, 0 }, ra = { 172, 0, 10 }, la = { 10, 0, -12 }, rl = { -10, 0, 4 }, ll = { 6, 0, -6 } },
	triumph = { lean = 12, twist = -14, h = { 20, 8, 0 }, ra = { 170, 0, 12 }, la = { -18, 0, -22 }, rl = { -10, 0, 9 }, ll = { 12, 0, -8 } },
}
-- how each part of the body follows: { speed, bounce (1 = none, .4 = a lot), wind-up (negative = goes the other way first), seconds late }
Motion.WEIGHT = { at = { 9, 1, 0, 0 }, body = { 3.4, .62, -.15, 0 }, h = { 3.8, .5, -.25, .05 }, ra = { 3.6, .48, -.35, .025 }, la = { 3.4, .48, -.3, .04 }, rl = { 5, .8, 0, 0 }, ll = { 5, .8, 0, 0 } }

local EASE = { smooth = U.smooth, smoother = U.smoother, out = U.outCubic, outExpo = U.outExpo, ["in"] = U.inCubic, inExpo = U.inExpo, line = function(u) return math.clamp(u, 0, 1) end, snap = U.inCubic, burst = U.outCubic, exact = function() return 1 end, cut = function(u) return if u >= 0 then 1 else 0 end }

local function short(x) return (x + 180) % 360 - 180 end -- the same turn the short way round
-- pose -> 23 numbers. A named pose sets everything except place and heading. A table changes only what it names: { pose = "stand", at = ..., ra = ... }
local function flat(p, base, t)
	if type(p) == "function" then p = p(t) end
	local o = table.clone(base); local name = if type(p) == "string" then p else p.pose
	local function put(q, whole)
		if q.at then o[1], o[2], o[3] = q.at.X, q.at.Y, q.at.Z end
		for i, k in BODY do if q[k] then o[3 + i] = q[k] elseif whole and k ~= "face" then o[3 + i] = 0 end end
		for i, k in LIMB do local r, b = q[k] or (whole and {}), 6 + i * 3; if r then o[b], o[b + 1], o[b + 2] = r[1] or 0, r[2] or 0, r[3] or 0 end end
		for i, k in OUT do local r, b = q[k] or (whole and {}), 21 + i * 3; if r then o[b], o[b + 1], o[b + 2] = r[1] or 0, r[2] or 0, r[3] or 0 end end
	end
	if name then put(Motion.POSES[name] or error("no pose called " .. tostring(name)), true) end
	if type(p) == "table" then put(p, false) end
	return o
end
Motion.flat, Motion.N = flat, N
local ZERO = table.create(N, 0)

-- o = {
--   from, to       = the time it covers
--   start          = first pose
--   keys           = { { time, pose, seconds, ease }, ... }  at "time" he begins to move into "pose". pose = name, table or function(t) (see Acts)
--                    ease = smooth, smoother, out, outExpo, in, inExpo, line, cut (he is there at once: for a new shot), or
--                    snap: a hit. No weight on the way: he is in the pose exactly at time + seconds, the biggest jump is the last frame, then the body swings through. Use 0.05 to 0.08 seconds
--                    burst: being hit. The same the other way round: the first frame is the biggest jump. Give it the time of the hit
--                    exact: for a function that already has weight and timing in it. For these seconds he does precisely what it says
--   add            = { function(t) return { lean = .., h = { .. } } end, ... }  small things on top: breathing, trembling
--   hits           = { { time, { lean = 300, h = { 200 } } }, ... }  a push in degrees per second. The body swings out by itself
--   plant          = { { from, to, "rl", point or function(t) }, ... }  this foot stays on this point. The hips sink as far as the legs need, and if the pose wants them lower ("down"), the legs slide into the body: bent knees
--                    without a point the foot stays where it is at "from". steps = { { at = time, time = .2, by = Vector3 or to = Vector3, lift = .3 }, ... } in the row: then it steps from there
--   hold           = { { from, to, "ra", point or function(t) }, ... }  this hand points at something. Only the arm turns, the body does not come closer: the point must be about 1.5 to 2 studs from the shoulder
--                    exact = true in the row: the hand really lies on it (up to 0.9 studs out of the socket), for the second hand on a handle. The function gets (t, torso, parts that are done) and may return a second number 0..1: how firmly
--   stretch        = studs a limb gets longer per 1000 degrees a second, for the few frames in which it is very fast. Default .25, at most .45, 0 = never
--   ground         = true, or { { from, to }, ... }: the lowest foot always stands on the ground of "at". Acts.jump, flip and knockback switch it off by themselves while he is in the air
--   weight         = { ra = { 6, .4, -.5, 0 } }  changes Motion.WEIGHT for this motion. Heavier = lower first number
-- }
function Motion.new(o)
	local self = setmetatable({ from = o.from or 0, to = o.to or 10, rate = 60, plant = o.plant or {}, hold = o.hold or {}, ground = if o.ground == true then { { -1e9, 1e9 } } else o.ground or {}, air = {} }, Motion)
	local keys = {}; for _, k in o.keys or {} do if type(k) ~= "table" then continue end; if type(k[1]) == "table" then for _, q in k do table.insert(keys, q) end else table.insert(keys, k) end end -- Acts give whole lists of keys
	table.sort(keys, function(a, b) return a[1] < b[1] end); self.plant = table.clone(self.plant); for _, k in keys do if k.air then table.insert(self.air, k.air) end; for _, p in k.plant or {} do table.insert(self.plant, p) end end; table.sort(self.plant, function(a, b) return a[1] < b[1] end)
	local start = flat(o.start or "stand", ZERO, self.from)
	-- the state a key leaves behind for the next one, for everything the next one does not name
	local left = { [0] = start }
	local function after(i) if not left[i] then local nxt = keys[i + 1]; left[i] = flat(keys[i][2], after(i - 1), if nxt then nxt[1] + (nxt[3] or .3) else self.to) end return left[i] end
	-- where the body should be at time t, without weight. Keys that are over are skipped, functions keep running
	local function target(t)
		local first = 0; for i = #keys, 1, -1 do local k = keys[i]; if t >= k[1] + (k[3] or .3) then first = i break end end
		local cur = if first == 0 then table.clone(start) else flat(keys[first][2], after(first - 1), t)
		for i = first + 1, #keys do
			local k = keys[i]; if t < k[1] then break end
			local u = (EASE[k[4] or "smooth"] or U.smooth)((t - k[1]) / math.max(k[3] or .3, 1e-3)); local goal = flat(k[2], cur, t)
			local m = table.create(N); for c = 1, N do m[c] = cur[c] + (goal[c] - cur[c]) * u end; cur = m
		end
		return cur
	end
	local cuts = {}; for _, k in keys do if k[4] == "cut" then table.insert(cuts, k[1]) end end
	local W = table.clone(Motion.WEIGHT); for k, w in o.weight or {} do W[k] = w end
	local spec = {}; for c = 1, N do spec[c] = if c <= 3 then W.at elseif c <= 8 then W.body elseif c <= 23 then W[LIMB[(c - 9) // 3 + 1]] else (function() local w = W[LIMB[(c - 24) // 3 + 1]]; return { w[1] * 1.3, .85, 0, w[4] } end)() end
	local snaps = {}; for _, k in keys do if k[4] == "snap" or k[4] == "burst" or k[4] == "exact" then table.insert(snaps, { a = k[1], b = k[1] + (k[3] or .06), exact = k[4] == "exact" }) end end
	local delays = {}; for c = 1, N do delays[spec[c][4] or 0] = true end
	local sub = 4; local h = 1 / (self.rate * sub); local y, v, last = table.clone(target(self.from)), table.create(N, 0), {}
	local K = {}; for c = 1, N do local f, z, r = spec[c][1], spec[c][2], spec[c][3]; local k1, k2 = z / (math.pi * f), 1 / (2 * math.pi * f) ^ 2; K[c] = { k1, math.max(k2, h * h * .5 + h * k1 * .5, h * k1), r * z / (2 * math.pi * f) } end
	local hits = {}; for i, q in o.hits or {} do hits[i] = { q[1], flat(q[2], ZERO, 0), false } end
	local hard = {}; local frames = {}; local count = math.ceil((self.to - self.from) * self.rate) + 1
	for i = 1, count do
		frames[i] = table.clone(y); if i == count then break end
		local t0 = self.from + (i - 1) / self.rate; local goal = {}
		local t1 = t0 + 1 / self.rate; local late, snap = 1, nil -- around a snap nothing comes late, or the hand would miss the moment of the hit
		for _, s in snaps do if t1 > s.a + 1e-4 and t0 < s.b - 1e-4 then snap, late = s, 0 elseif t1 >= s.b then late = math.min(late, (t1 - s.b) / .12) end end
		for d in delays do goal[d] = target(math.max(self.from, t1 - d * late)) end
		if o.add then local sum = table.create(N, 0); for _, fn in o.add do local e = flat(fn(t0), ZERO, t0); for c = 1, N do sum[c] += e[c] end end; for _, g in goal do for c = 1, N do g[c] += sum[c] end end end
		local cut = false; for _, c in cuts do if t0 < c and t0 + 1 / self.rate >= c or c <= self.from and i == 1 then cut = true; hard[i + 1] = true end end -- "cut" = he is simply there, no swing into it
		for _, q in hits do if not q[3] and t0 + 1 / self.rate > q[1] then q[3] = true; for c = 1, N do v[c] += q[2][c] end end end
		for c = 1, N do
			local x = goal[spec[c][4] or 0][c]; local px = last[c] or x; local xd = (x - px) * self.rate; last[c] = x; local k = K[c]; local yc, vc = y[c], v[c]
			if cut then yc, vc, xd = x, 0, 0 end
			if snap and not cut then
				if not snap.miss then snap.miss, snap.was = {}, table.clone(y); local begin = target(snap.a); for q = 1, N do snap.miss[q] = y[q] - begin[q] end; if snap.exact then for q = 4, 6 do snap.miss[q] = short(snap.miss[q]) end end end
				if snap.exact then local u = U.smooth((t1 - snap.a) / math.min(.25, snap.b - snap.a)); local was = y[c]; y[c] = x + snap.miss[c] * (1 - u); local d = y[c] - was; if c >= 4 and c <= 6 then d = short(d) end; v[c] = d * self.rate; continue end
				local u = math.clamp((t1 - snap.a) / (snap.b - snap.a), 0, 1); y[c] = x + snap.miss[c] * (1 - u)
				v[c] = if u < 1 or c <= 3 then 0 else (x - snap.was[c]) * 1.2 * spec[c][1] -- arrives, then swings about a tenth too far
				continue
			end
			for _ = 1, sub do yc += h * vc; vc += h * (x + k[3] * xd - yc - k[1] * vc) / k[2] end
			y[c], v[c] = yc, vc
		end
	end
	local k = o.stretch or .25; for i, f in frames do local p = frames[math.max(i - 1, 1)]; for n = 1, 4 do local b = 9 + n * 3; local fast = math.max(math.abs(f[b] - p[b]), math.abs(f[b + 2] - p[b + 2])) * self.rate; f[N + n] = math.min(math.max(0, fast - 500) / 1000 * k, .45) * (if hard[i] then 0 else 1) end end
	self.frames = frames
	local rows = self.plant; for i, p in rows do if p[4] == nil then -- a foot that stays where it is, and steps from there
		self.plant = table.move(rows, 1, i - 1, 1, {}); self.memo = nil; local t0 = math.max(self.from, p[1] - 1 / 60); local c = self:at(t0)[p[3]] * V(0, -1, 0); local here = V(c.X, self:sample(t0)[2], c.Z)
		rows[i] = { p[1], p[2], p[3], function(t)
			local q = here; for _, s in p.steps or {} do if t > s.at then local u = math.clamp((t - s.at) / (s.time or .2), 0, 1); local e = U.smooth(u); q = q:Lerp(s.to or q + s.by, e) + V(0, (s.lift or .3) * math.sin(math.pi * e), 0) end end; return q end, ramp = .004 }
	end end; self.plant, self.memo = rows, nil; return self
end

-- all numbers at time t
function Motion:sample(t)
	local x = math.clamp((t - self.from) * self.rate, 0, #self.frames - 1); local i = math.min(math.floor(x) + 1, #self.frames - 1); i = math.max(i, 1); local u = x - (i - 1)
	local a, b = self.frames[i], self.frames[i + 1] or self.frames[i]; local o = table.create(N + 4); for c = 1, N + 4 do local d = b[c] - a[c]; if c >= 4 and c <= 6 and math.abs(d) > 180 then d = short(d) end; o[c] = a[c] + d * u end; return o
end
local function aim(dir) -- turns a limb that hangs down so that it points along dir
	local down = V(0, -1, 0); local axis = down:Cross(dir); if axis.Magnitude < 1e-4 then return if dir.Y < 0 then CF() else CFrame.Angles(math.pi, 0, 0) end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(math.clamp(down:Dot(dir), -1, 1)))
end
-- where every part of the body is: { Torso, h, ra, la, rl, ll } as CFrames on the stage
function Motion:at(t)
	if self.memo == t then return self.solved end
	local s = self:sample(t); local rot = CFrame.Angles(0, rad(s[4]), 0) * CFrame.Angles(0, rad(s[7]), 0) * CFrame.Angles(rad(s[5]), 0, 0) * CFrame.Angles(0, 0, rad(s[6]))
	local pos = V(s[1], s[2] + 3 - s[8], s[3]); local feet, stood = {}, { rl = 0, ll = 0 }
	for _, p in self.plant do
		local from, to = if p[1] <= self.from then -1e9 else p[1], if p[2] >= self.to then 1e9 else p[2]; local w = U.win(t, from, to, p.ramp or .1, p.out or .12)
		if w > 0 then local q, was = if type(p[4]) == "function" then p[4](t) else p[4], feet[p[3]]; feet[p[3]] = if was then { was[1]:Lerp(q, w), math.max(was[2], w) } else { q, w }; stood[p[3]] = math.max(stood[p[3]], U.win(t, from, to, .14, .12)) end
	end
	local ground = 0; for _, g in self.ground do ground = math.max(ground, U.win(t, if g[1] <= self.from then -1e9 else g[1], if g[2] >= self.to then 1e9 else g[2], .08, .08)) end; for _, a in self.air do ground *= 1 - U.win(t, a[1] - .02, a[2] + .02, .1, .03) end
	local function leg(k, body) local b = INDEX[k]; return body * CF(PIVOT[k] + V(s[b + 15], s[b + 16], s[b + 17])) * CFrame.Angles(0, -rad(s[7]), 0) * CFrame.Angles(0, 0, rad(s[b + 2])) * CFrame.Angles(rad(s[b]), 0, 0) * CFrame.Angles(0, rad(s[b + 1]), 0) * CF(OFF[k]) end
	local function sole(c) local low = math.huge; for x = -.5, .5 do for z = -.5, .5 do low = math.min(low, (c * V(x, -1, z)).Y) end end return low end
	if ground > 0 then -- the lowest corner of both feet comes to the ground. As far as his feet are planted, their points decide instead
		local body = CF(pos) * rot; pos += V(0, (s[2] - math.min(sole(leg("rl", body)), sole(leg("ll", body)))) * ground * (1 - math.min(stood.rl, stood.ll)), 0) end
	if next(feet) then -- sink until both legs reach their points. Lower than that is allowed, then the knees bend
		for _ = 1, 2 do
			local sink = math.huge
			for k, f in feet do local hip = CF(pos) * rot * V(if k == "rl" then .5 else -.5, -1, 0); local flat2 = V(hip.X - f[1].X, 0, hip.Z - f[1].Z).Magnitude; local want = f[1].Y + math.sqrt(math.max(.3, 4 - math.min(flat2, 1.75) ^ 2)); local d = want - hip.Y; if d > 0 then d = math.max(0, d - 1.15) end; sink = math.min(sink, d * f[2]) end
			pos += V(0, math.max(sink, -.7), 0)
		end
	end
	local torso = CF(pos) * rot; local out = { Torso = torso }
	for i, k in LIMB do
		local b = 6 + i * 3; local socket = V(s[b + 15], s[b + 16], s[b + 17]); local r = CFrame.Angles(0, 0, rad(s[b + 2])) * CFrame.Angles(rad(s[b]), 0, 0) * CFrame.Angles(0, rad(s[b + 1]), 0)
		if k == "rl" or k == "ll" then r = CFrame.Angles(0, -rad(s[7]), 0) * r end -- legs do not follow the twist of the chest
		local f = feet[k]; if f then r = r:Lerp(aim((torso:PointToObjectSpace(f[1]) - PIVOT[k] - socket + V(if k == "rl" then .5 else -.5, 0, 0)).Unit), f[2]) end
		local free = 1; if f then free = 1 - f[2] end; local lies, firm -- a planted foot and a hand that holds something keep their length
		for _, q in self.hold do if q[3] == k then local w = U.win(t, q[1], q[2], q.fade or .12, q.fade or .12); if w > 0 then
			local point, share = q[4], 1; if type(point) == "function" then point, share = q[4](t, torso, out) end; w *= share or 1; free = math.min(free, 1 - w)
			if typeof(point) == "CFrame" then r = r:Lerp(point, w) else -- a CFrame = the turn of the arm itself, inside the chest
				r = r:Lerp(aim((torso:PointToObjectSpace(point) - PIVOT[k] - socket - V(if k == "ra" then .5 elseif k == "la" then -.5 else 0, 0, 0)).Unit), w); if q.exact then lies, firm = point, w end end end end end
		local c = torso * CF(PIVOT[k] + socket) * r * CF(OFF[k] - V(0, (if i > 1 then s[N + i - 1] else 0) * free, 0))
		if f then -- the sole is exactly on its point; what is too long of the leg disappears in the hips
			local foot = c * V(0, -1, 0); local d = V(f[1].X - foot.X, f[1].Y - sole(c), f[1].Z - foot.Z); if d.Magnitude > 1.4 then d = d.Unit * 1.4 end; c += d * f[2] end
		if i >= 4 and next(feet) and ground > 0 then c += V(0, math.max(0, s[2] - sole(c)) * ground, 0) end -- no leg goes through the floor
		if lies then local d = lies - c * V(0, -.85, 0); if d.Magnitude > .9 then d = d.Unit * .9 end; c += d * firm end
		out[k] = c
	end
	self.memo, self.solved = t, out; return out
end
-- end of a limb (hand, foot, top of the head) at any time: for trails, light, things he carries. beyond = studs past the end, such as the tip of a sword
function Motion:tip(limb, t, beyond) local c = self:at(t)[limb]; return c * V(0, if limb == "h" then .6 + (beyond or 0) else -1 - (beyond or 0), 0) end
function Motion:chest(t) return self:at(t).Torso.Position end

-- Cloth, hair, chains, tails: a rope that hangs on the body and is dragged along. o = { on = "Torso" | "ra" | ..., offset = Vector3 on that part, length, points, gravity, wind = function(t, u) return Vector3 end, stiff = 0..1, drag }
-- rope:at(t) gives its points on the stage. Draw them with Fx.cloth (a cape = 3 ropes with different offset) or Fx.band (light)
function Motion:rope(o)
	local n, dt, sub = o.points or 9, 1 / self.rate, 2; local seg = (o.length or 3) / (n - 1); local frames = {}; local g = V(0, -(o.gravity or 40), 0); local drag = o.drag or 2.2
	local function root(t) return self:at(t)[o.on or "Torso"] * CF(o.offset or V(0, .8, .5)) end
	local r = root(self.from); local rest = o.rest or V(0, -.6, .8); local p, q = {}, {}; for i = 1, n do p[i] = r * (rest.Unit * seg * (i - 1)); q[i] = p[i] end
	local solid = o.solid ~= false and (o.on or "Torso") == "Torso"; local body -- cloth stays behind the body and does not fall over the head. solid = false turns that off
	local function step(t) for s = 1, sub do
		local h = dt / sub; r = root(t + s * h); body = r * CF(o.offset or V(0, .8, .5)):Inverse(); local jump = r.Position - p[1]; if jump.Magnitude > 12 then for i = 1, n do p[i] += jump; q[i] += jump end end; p[1] = r.Position
		for i = 2, n do local vel = (p[i] - q[i]) * math.exp(-drag * h); q[i] = p[i]; p[i] += vel + (g + (if o.wind then o.wind(t, (i - 1) / (n - 1)) else Vector3.zero)) * h * h end
		if o.stiff then for i = 2, n do p[i] = p[i]:Lerp(r * (rest.Unit * seg * (i - 1)), o.stiff * (1 - (i - 1) / n) * h * 30) end end
		for _ = 1, 6 do for i = 2, n do
			local d = p[i] - p[i - 1]; local l = d.Magnitude; if l > 1e-5 then local fix = d * (1 - seg / l); if i == 2 then p[i] -= fix else p[i] -= fix * .5; p[i - 1] += fix * .5 end end
			if solid then local l = body:PointToObjectSpace(p[i]); local back = if l.Y < 1.05 then .58 else .4; if l.Y > -2.9 and l.Y < 3 and math.abs(l.X) < 1.7 and l.Z < back and l.Z > -2.4 then p[i] = body * V(l.X, l.Y, back) end end
			if o.floor and p[i].Y < o.floor then p[i] = V(p[i].X, o.floor, p[i].Z) end
		end; p[1] = r.Position end
	end end
	for _ = 1, 40 do step(self.from) end -- let it hang before the first frame
	for i = 1, #self.frames do frames[i] = table.clone(p); step(self.from + (i - 1) * dt) end
	local rope, motion = {}, self
	function rope.side(t) return motion:at(t)[o.on or "Torso"].RightVector end
	function rope:at(t) local x = math.clamp((t - motion.from) * motion.rate, 0, #frames - 1); local i = math.min(math.floor(x) + 1, #frames - 1); local u = x - (i - 1); local out = {}; for k = 1, n do out[k] = frames[i][k]:Lerp(frames[i + 1][k], u) end; return out end
	return rope
end
-- one performer after another: Motion.mix(walk, strike, 3.2, 3.5) is walk until 3.2, strike from 3.5 on, and flows between them. Everything that has at(t) works: a Motion or another mix
local HOLDS = { w = "ra", w2 = "la", saya = "Torso" }
function Motion.mix(a, b, t0, t1)
	local m = { from = math.min(a.from, t0), to = math.max(b.to, t1), rate = 60 }; m.frames = table.create(math.ceil((m.to - m.from) * 60) + 1, true)
	function m:at(t)
		if t <= t0 then return a:at(t) elseif t >= t1 then return b:at(t) end; if self.memo == t then return self.solved end
		local u, x, y = U.smooth((t - t0) / (t1 - t0)), a:at(t), b:at(t); local o = { Torso = x.Torso:Lerp(y.Torso, u) }
		for _, k in LIMB do o[k] = o.Torso * x.Torso:ToObjectSpace(x[k]):Lerp(y.Torso:ToObjectSpace(y[k]), u) end
		for k, hand in HOLDS do local p, q = x[k] and x[hand]:ToObjectSpace(x[k]), y[k] and y[hand]:ToObjectSpace(y[k]); if p or q then o[k] = o[hand] * (if p and q then p:Lerp(q, u) else p or q) end end -- what he carries
		self.memo, self.solved = t, o; return o
	end
	return setmetatable(m, Motion)
end
return Motion
