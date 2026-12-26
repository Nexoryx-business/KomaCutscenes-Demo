-- Ready silhouettes. Each returns a Mesh builder; combine them with :add(). Flat shapes face +Z unless said otherwise.
local U, Mesh = require(script.Parent.Util), require(script.Parent.Mesh)
local S = {}
local V, sin, cos, pi = Vector3.new, math.sin, math.cos, math.pi
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

-- band along points. width(u) in studs, core and edge colours; the edge fades to "edge" so it glows without blur
function S.ribbon(points, width, core, edge, normal)
	local m, n = Mesh.new(), #points; normal = normal or V(0, 0, 1); local a, b, c, ce, cc = {}, {}, {}, {}, {}
	for i = 1, n do
		local dir = (points[math.min(i + 1, n)] - points[math.max(i - 1, 1)]); dir = if dir.Magnitude > 1e-4 then dir.Unit else V(1, 0, 0)
		local side = normal:Cross(dir); side = if side.Magnitude > 1e-4 then side.Unit else V(0, 1, 0)
		local u = (i - 1) / math.max(n - 1, 1); local w = (if type(width) == "function" then width(u) else width) / 2
		a[i], b[i], c[i] = points[i] + side * w, points[i], points[i] - side * w; ce[i] = if type(edge) == "function" then edge(u) else edge; cc[i] = if type(core) == "function" then core(u) else core
	end
	return m:band(a, b, ce, cc):band(b, c, cc, ce)
end
-- lightning: sharp corners, uneven width, side branches. o = { from, to, seed, width, jag, points, branches, core, edge, normal }
function S.bolt(o)
	local m = Mesh.new(); local n = o.points or 9; local d = o.to - o.from; local len = d.Magnitude; local nrm = o.normal or V(0, 0, 1)
	local side = nrm:Cross(d); side = if side.Magnitude > 1e-4 then side.Unit else V(1, 0, 0); local pts = {}
	for i = 1, n do
		local u = (i - 1) / (n - 1); local j = if i == 1 or i == n then 0 else U.shash(o.seed, i) * (o.jag or .12) * len
		pts[i] = o.from + d * math.clamp(u + (if i > 1 and i < n then U.shash(o.seed, i, 5) * .35 / n else 0), 0, 1) + side * j
	end
	local w = o.width or len * .02
	m:add(S.ribbon(pts, function(u) return w * (.45 + U.hash(o.seed, math.floor(u * n * 2), 9)) * math.min(1, (1 - u) * 5 + .15) end, o.core or WHITE, o.edge or WHITE, nrm))
	for k = 1, o.branches or 2 do
		local i = 2 + math.floor(U.hash(o.seed, k, 21) * (n - 3)); local dir = (d.Unit + side * (if U.hash(o.seed, k, 22) < .5 then -1 else 1) * (.6 + U.hash(o.seed, k, 23))).Unit
		m:add(S.bolt({ from = pts[i], to = pts[i] + dir * len * (.14 + .2 * U.hash(o.seed, k, 24)), seed = o.seed * 7.3 + k, width = w * .5, jag = .16, points = 5, branches = 0, core = o.core, edge = o.edge, normal = nrm }))
	end
	return m
end
-- broken ring, thick in front and thin behind. o = { radius, width, gaps, seed, core, edge, squash }
function S.ring(o)
	local m, seg, gaps = Mesh.new(), o.segments or 96, o.gaps or 2; local seed = o.seed or 1; local arc = 2 * pi / math.max(gaps, 1)
	for g = 1, math.max(gaps, 1) do
		local from = (g - 1) * arc + U.shash(seed, g) * arc * .15; local span = if gaps == 0 then 2 * pi else arc * (.62 + .3 * U.hash(seed, g, 2)); local pts = {}; local n = math.max(8, math.floor(seg * span / (2 * pi)))
		local r = o.radius * (1 + U.shash(seed, g, 3) * (o.wobble or .03))
		for i = 0, n do local a = from + span * i / n; pts[i + 1] = V(cos(a) * r, sin(a) * r * (o.squash or 1), 0) end
		m:add(S.ribbon(pts, function(u) return o.width * (if gaps == 0 then 1 else sin(pi * math.clamp(u, .02, .98)) ^ .6) * (.75 + .5 * U.hash(seed, g, math.floor(u * 9))) end, o.core, o.edge))
	end
	return m
end
-- flat star of spikes for hits and flashes
function S.burst(o)
	local m, seed = Mesh.new(), o.seed or 1
	for i = 1, o.count or 24 do
		local a = (i + U.shash(seed, i) * .45) / (o.count or 24) * 2 * pi; local r1 = o.outer * (.45 + .55 * U.hash(seed, i, 2) ^ 1.6); local r0 = o.inner * (.7 + .5 * U.hash(seed, i, 3)); local w = o.width * (.4 + U.hash(seed, i, 4)); local d, s = V(cos(a), sin(a), 0), V(-sin(a), cos(a), 0)
		m:tri(d * r0 + s * w, d * r0 - s * w, d * r1, o.core, o.core, o.edge)
	end
	return m
end
-- one broken piece with flat facets and its own tones
function S.shard(o)
	local m, seed, size = Mesh.new(), o.seed or 1, o.size or 1; local n = 4 + math.floor(U.hash(seed, 1) * 3); local rim = {}
	for i = 1, n do local a = i / n * 2 * pi + U.shash(seed, i, 2) * .4; local r = size * (.35 + .4 * U.hash(seed, i, 3)); rim[i] = V(cos(a) * r, sin(a) * r * .8, U.shash(seed, i, 4) * size * .12) end
	local top, bot = V(U.shash(seed, 8) * size * .3, size * (.7 + .8 * U.hash(seed, 9)), size * .16), V(U.shash(seed, 10) * size * .2, -size * (.4 + .5 * U.hash(seed, 11)), -size * .14)
	for i = 1, n do local a, b = rim[i], rim[i % n + 1]; local k = .35 + .65 * U.hash(seed, i, 6); m:tri(a, b, top, U.dim(o.color, k)); m:tri(b, a, bot, U.dim(o.color, k * .6)) end
	return m
end
-- ball. color(dir) gives the colour for a direction
function S.sphere(radius, segments, color)
	local m, n = Mesh.new(), segments or 24; local f = if type(color) == "function" then color else function() return color end
	local function at(i, j) local a, b = i / n * pi, j / (n * 2) * 2 * pi; return V(sin(a) * cos(b), cos(a), sin(a) * sin(b)) end
	for i = 0, n - 1 do for j = 0, n * 2 - 1 do local a, b, c, d = at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1); m:quad(a * radius, b * radius, c * radius, d * radius, f(a), f(b), f(c), f(d)) end end
	return m
end
-- background without any light: a big ball around the stage. ramp = colours from below to above, clouds = strength 0..1, stars = count
function S.sky(radius, ramp, clouds, stars, seed)
	local sd = seed or 1
	local m = S.sphere(radius, 40, function(d)
		local h = (d.Y + 1) / 2 + (clouds or 0) * .3 * (math.noise(d.X * 1.7 + sd, d.Y * 2.6, d.Z * 1.7) + .5 * math.noise(d.X * 4, d.Y * 6 + sd, d.Z * 4)); local x = math.clamp(h, 0, 1) * (#ramp - 1) + 1; local i = math.min(math.floor(x), #ramp - 1)
		return ramp[i]:Lerp(ramp[i + 1], x - i)
	end)
	for i = 1, stars or 0 do
		local d = U.unit(sd * 31 + i); local s = radius * (.0012 + .0035 * U.hash(i, sd) ^ 3); local x = d:Cross(V(.3, 1, .2)).Unit; local y = d:Cross(x); local p = d * radius * .97
		m:quad(p + x * s, p + y * s, p - x * s, p - y * s, U.dim(WHITE, .5 + .5 * U.hash(i, 5)))
	end
	return m
end
-- long lines around the Z axis: speed, tunnels, falling. Leaves the middle free
function S.streaks(o)
	local m, seed = Mesh.new(), o.seed or 1
	for i = 1, o.count do
		local a = U.hash(seed, i) * 2 * pi; local r = U.lerp(o.inner, o.outer, U.hash(seed, i, 2) ^ .7); local z = U.shash(seed, i, 3) * o.depth / 2; local l = o.length * (.4 + U.hash(seed, i, 4)); local w = o.width * (.4 + 1.2 * U.hash(seed, i, 5) ^ 2); local c = V(cos(a) * r, sin(a) * r, z); local s = V(-sin(a), cos(a), 0) * w
		local k = U.dim(o.core, .3 + .7 * U.hash(seed, i, 6)); m:tri(c + s, c - s, c + V(0, 0, l), k, k, BLACK); m:tri(c - s, c + s, c - V(0, 0, l * .25), k, k, k)
	end
	return m
end
-- jagged tear: a dark inside with bright edges that branch. only = "inside" or "edges" gives one of the two, to light or move them separately
function S.crack(o)
	local m, seed, len = Mesh.new(), o.seed or 1, o.length; local n = o.points or 14; local l, r, mid = {}, {}, {}
	for i = 0, n do
		local u = i / n; local y = (u - .5) * len; local x = U.shash(seed, i) * len * .045 + U.noise(u * 3, seed) * len * .06; local w = o.open * sin(pi * u) ^ .8 * (.6 + .6 * U.hash(seed, i, 2)) / 2
		l[i + 1], r[i + 1], mid[i + 1] = V(x - w, y + U.shash(seed, i, 3) * len * .012, 0), V(x + w, y + U.shash(seed, i, 4) * len * .012, 0), V(x, y, 0)
	end
	local inside = {}; for i = 1, n + 1 do inside[i] = o.inside or BLACK end
	if o.only ~= "edges" then m:band(l, r, inside, inside) end; if o.only == "inside" then return m end
	local w = function(u) return (o.line or len * .012) * (.4 + sin(pi * u)) end
	m:add(S.ribbon(l, w, o.core, o.edge), CFrame.new(0, 0, .05)); m:add(S.ribbon(r, w, o.core, o.edge), CFrame.new(0, 0, .05))
	for k = 1, o.branches or 8 do
		local i = 2 + math.floor(U.hash(seed, k, 7) * (n - 2)); local s = if k % 2 == 0 then 1 else -1; local from = if s > 0 then r[i] else l[i]
		m:add(S.bolt({ from = from, to = from + V(s * (.5 + U.hash(seed, k, 8)), U.shash(seed, k, 9) * .9, 0) * len * .16, seed = seed * 13 + k, width = (o.line or len * .012) * .8, jag = .14, points = 6, branches = 1, core = o.core, edge = o.edge }), CFrame.new(0, 0, .04))
	end
	return m
end

------------------------------------------------------------------ solid things. Give them form with :shade({ ... }) at the end, or a material
local function gray(o) return o and o.color or Color3.fromRGB(150, 150, 156) end
-- one face that looks away from the point "from"
local function out(m, a, b, c, from, col) if (b - a):Cross(c - a):Dot((a + b + c) / 3 - from) < 0 then b, c = c, b end; m:tri(a, b, c, col) end
S.out = out
-- block with cut edges, so that light catches them. size = Vector3. o = { bevel, rough = how crooked, seed, color }
function S.box(size, o)
	o = o or {}; local m, h, b, sd, r, col = Mesh.new(), size / 2, math.min(o.bevel or math.min(size.X, size.Y, size.Z) * .08, math.min(size.X, size.Y, size.Z) * .45), o.seed or 1, o.rough or 0, gray(o); local P = {}; local O = Vector3.zero
	for i = 0, 7 do
		local s = V(i % 2 * 2 - 1, i // 2 % 2 * 2 - 1, i // 4 * 2 - 1); local c = V(s.X * h.X + U.shash(sd, i, 1) * r, s.Y * h.Y + U.shash(sd, i, 2) * r, s.Z * h.Z + U.shash(sd, i, 3) * r)
		P[i] = { c - V(0, s.Y, s.Z) * b, c - V(s.X, 0, s.Z) * b, c - V(s.X, s.Y, 0) * b }; out(m, P[i][1], P[i][2], P[i][3], O, col)
	end
	for ax, bits in { { 1, 2, 4 }, { 2, 1, 4 }, { 4, 1, 2 } } do local d, e, f = bits[1], bits[2], bits[3]
		for side = 0, 1 do local k = side * d; local a, b2, c, d2 = P[k][ax], P[k + e][ax], P[k + e + f][ax], P[k + f][ax]; out(m, a, b2, c, O, col); out(m, a, c, d2, O, col) end
		local o1, o2 = if ax == 1 then 2 else 1, if ax == 3 then 2 else 3 -- edges along this axis join the two other faces
		for u = 0, 1 do for v = 0, 1 do local k = u * e + v * f; out(m, P[k][o1], P[k + d][o1], P[k + d][o2], O, col); out(m, P[k][o1], P[k + d][o2], P[k][o2], O, col) end end
	end
	return m
end
-- rock with broken flat faces. size = number or Vector3. o = { seed, cuts = 9..24 (more = rounder), detail = 1..3, color }
function S.rock(size, o)
	o = o or {}; local m, sd, st = Mesh.new(), o.seed or 1, (if typeof(size) == "Vector3" then size else V(size, size, size)) / 2; local cuts = {}; for i = 1, o.cuts or 14 do cuts[i] = { U.unit(sd * 17.3 + i), .68 + .3 * U.hash(sd, i, 5) } end; local n = 5 * 2 ^ ((o.detail or 2) - 1); local cache = {}
	local function at(i, j) j %= n * 2; local key = i * 1000 + j; if not cache[key] then local a, b = i / n * pi, (j + (i % 2) * .5) / n * pi; local d = V(sin(a) * cos(b), cos(a), sin(a) * sin(b)); local r = 1.15; for _, q in cuts do local k = d:Dot(q[1]); if k > .05 then r = math.min(r, q[2] / k) end end; cache[key] = d * (r + .03 * U.noise(d.X * 5 + d.Y * 7, sd)) * st end; return cache[key] end
	for i = 0, n - 1 do for j = 0, n * 2 - 1 do if i > 0 then out(m, at(i, j), at(i, j + 1), at(i + 1, j + i % 2), Vector3.zero, gray(o)) end; if i < n - 1 then out(m, at(i, j + (1 - i % 2)), at(i + 1, j), at(i + 1, j + 1), Vector3.zero, gray(o)) end end end
	return m
end
-- turned on a lathe: pillars, vases, bells, lamps, towers, planets with edges. profile = { { radius, height }, ... } from bottom to top. o = { sides, color or function(u, angle), twist, uneven, seed }
function S.lathe(profile, o)
	o = o or {}; local m, n = Mesh.new(), o.sides or 20; local lowest, top = profile[1][2], profile[#profile][2]; local function at(i, j) local q = profile[i]; local a = (j / n + (o.twist or 0) * (q[2] - lowest) / math.max(top - lowest, 1e-3)) * 2 * pi; local r = q[1] * (1 + (o.uneven or 0) * U.shash(o.seed or 1, i, j % n)); return V(cos(a) * r, q[2], sin(a) * r) end
	for i = 1, #profile - 1 do for j = 0, n - 1 do
		local a, b, c, d = at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1); local col = if type(o.color) == "function" then o.color((i - .5) / (#profile - 1), j / n) else gray(o)
		m:tri(a, b, c, col); m:tri(a, c, d, col) -- looks outwards while the profile runs upwards, inwards while it runs down: so a cup gets an inside
	end end
	return m
end
-- triangles for any outline without holes
local function fill(p)
	local n, idx, tris, area = #p, {}, {}, 0; for i = 1, n do local a, b = p[i], p[i % n + 1]; area += a.X * b.Y - b.X * a.Y end; for i = 1, n do idx[i] = if area > 0 then i else n + 1 - i end
	local function cross(a, b, c) return (b.X - a.X) * (c.Y - a.Y) - (b.Y - a.Y) * (c.X - a.X) end; local guard = 0
	while #idx > 3 and guard < 4000 do guard += 1; local done = false
		for i = 1, #idx do local ia, ib, ic = idx[(i - 2) % #idx + 1], idx[i], idx[i % #idx + 1]; local a, b, c = p[ia], p[ib], p[ic]
			if cross(a, b, c) > 1e-9 then local free = true; for _, k in idx do if k ~= ia and k ~= ib and k ~= ic then local q = p[k]; if cross(a, b, q) >= 0 and cross(b, c, q) >= 0 and cross(c, a, q) >= 0 then free = false break end end end; if free then table.insert(tris, { ia, ib, ic }); table.remove(idx, i); done = true break end end end
		if not done then table.remove(idx, 1) end end
	if #idx == 3 then table.insert(tris, { idx[1], idx[2], idx[3] }) end; return tris, area > 0
end
-- a flat outline with thickness: blades, symbols, crowns, broken stars, letters, gears. points = { Vector2, ... } in order. o = { depth, bevel = how far the front is smaller, color, side = colour of the rim, raise = studs the middle stands out, with a ridge to every corner (only for outlines whose corners all see the middle, such as stars) }
function S.extrude(points, o)
	o = o or {}; local m, n, d, bv = Mesh.new(), #points, (o.depth or .4) / 2, o.bevel or 0; local tris, left = fill(points); local inner = {}
	for i = 1, n do local a, b, c = points[(i - 2) % n + 1], points[i], points[i % n + 1]; local e1, e2 = (b - a), (c - b); e1 = if e1.Magnitude > 1e-6 then e1.Unit else Vector2.xAxis; e2 = if e2.Magnitude > 1e-6 then e2.Unit else e1; local nr = Vector2.new(-e1.Y - e2.Y, e1.X + e2.X); nr = if nr.Magnitude > 1e-3 then nr.Unit else Vector2.new(-e1.Y, e1.X); if not left then nr = -nr end; inner[i] = b + nr * bv / math.max(.45, math.abs(nr:Dot(Vector2.new(-e1.Y, e1.X)))) end
	local col, side = gray(o), o.side or gray(o); local edge = if bv > 0 then d * .35 else d
	for s = 1, -1, -2 do
		if o.raise then local mid = Vector2.zero; for _, p in inner do mid += p / n end; for i = 1, n do local a, b = inner[i], inner[i % n + 1]; local A, B, C = V(mid.X, mid.Y, (d + o.raise) * s), V(a.X, a.Y, d * s), V(b.X, b.Y, d * s); if (s > 0) == left then m:tri(A, B, C, col) else m:tri(A, C, B, col) end end
		else for _, t in tris do local a, b, c = inner[t[1]], inner[t[2]], inner[t[3]]; local A, B, C = V(a.X, a.Y, d * s), V(b.X, b.Y, d * s), V(c.X, c.Y, d * s); if s > 0 then m:tri(A, B, C, col) else m:tri(A, C, B, col) end end end
		if bv > 0 then for i = 1, n do local j = i % n + 1; local a, b, c, e = V(points[i].X, points[i].Y, edge * s), V(points[j].X, points[j].Y, edge * s), V(inner[j].X, inner[j].Y, d * s), V(inner[i].X, inner[i].Y, d * s); if (s > 0) == left then m:tri(a, b, c, col); m:tri(a, c, e, col) else m:tri(a, c, b, col); m:tri(a, e, c, col) end end end
	end
	for i = 1, n do local j = i % n + 1; local a, b, c, e = V(points[i].X, points[i].Y, -edge), V(points[j].X, points[j].Y, -edge), V(points[j].X, points[j].Y, edge), V(points[i].X, points[i].Y, edge); if left then m:tri(a, b, c, side); m:tri(a, c, e, side) else m:tri(a, c, b, side); m:tri(a, e, c, side) end end
	return m
end
-- pipe, root, cable, branch, tentacle through points. radius = number or function(u). o = { sides, color or function(u) }
function S.tube(points, radius, o)
	o = o or {}; local m, n, k = Mesh.new(), #points, o.sides or 7; local rings, side = {}, nil
	for i = 1, n do local d = (points[math.min(i + 1, n)] - points[math.max(i - 1, 1)]).Unit; if not side then side = d:Cross(if math.abs(d.Y) < .9 then V(0, 1, 0) else V(1, 0, 0)).Unit else side = (side - d * side:Dot(d)).Unit end; local up = side:Cross(d); local u = (i - 1) / (n - 1); local r = if type(radius) == "function" then radius(u) else radius; rings[i] = {}; for j = 1, k do local a = j / k * 2 * pi; rings[i][j] = points[i] + (side * cos(a) + up * sin(a)) * r end end
	for i = 1, n - 1 do local mid = (points[i] + points[i + 1]) / 2; local col = if type(o.color) == "function" then o.color((i - .5) / (n - 1)) else gray(o); for j = 1, k do local j2 = j % k + 1; out(m, rings[i][j], rings[i][j2], rings[i + 1][j2], mid, col); out(m, rings[i][j], rings[i + 1][j2], rings[i + 1][j], mid, col) end end
	for e, i in { 1, n } do local col = if type(o.color) == "function" then o.color(e - 1) else gray(o); for j = 1, k do out(m, rings[i][j], rings[i][j % k + 1], points[i], points[if e == 1 then 2 else n - 1], col) end end
	return m
end
-- cut a polygon with a line, keep the side where nx * x + ny * y + c >= 0
local function clip(poly, nx, ny, c)
	local res, n = {}, #poly; for i = 1, n do local p, q = poly[i], poly[i % n + 1]; local a, b = p.X * nx + p.Y * ny + c, q.X * nx + q.Y * ny + c; if a >= 0 then table.insert(res, p) end; if (a >= 0) ~= (b >= 0) then table.insert(res, p:Lerp(q, a / (a - b))) end end; return res
end
local function jag(poly, seed, amount) -- broken edges instead of straight ones. Both neighbours get the same edge
	local res, n = {}, #poly; for i = 1, n do local p, q = poly[i], poly[i % n + 1]; table.insert(res, p); local l = (q - p).Magnitude; if amount > 0 and l > 1e-3 then local mid = (p + q) / 2; local a, b = if p.X < q.X or (p.X == q.X and p.Y < q.Y) then p else q, if p.X < q.X or (p.X == q.X and p.Y < q.Y) then q else p; local d = (b - a).Unit; for k = 1, 2 do local u = if (p - a).Magnitude < 1e-6 then k / 3 else 1 - k / 3; local key = if u < .5 then 1 else 2; table.insert(res, a:Lerp(b, key / 3) + Vector2.new(-d.Y, d.X) * U.shash(math.floor(mid.X * 50), math.floor(mid.Y * 50), seed + key) * l * amount) end end end; return res
end
-- a wall of glass, ice, sky or stone that breaks. Gives a list { mesh, centre, distance from the middle of the hit }, so every piece can move by itself: at(CF(piece.centre) * your movement)
-- o = { width, height, count, hit = Vector2 (small pieces near it), thick, gap, rough = jagged edges 0..0.2, seed, color or function(centre), side = colour of the broken edge }
function S.shatter(o)
	local seeds, sd = {}, o.seed or 1; local w, h, hit = o.width / 2, o.height / 2, o.hit or Vector2.zero; local far = math.sqrt(w * w + h * h)
	for i = 1, o.count do if i <= o.count * .6 then local a, r = U.hash(sd, i) * 2 * pi, far * U.hash(sd, i, 2) ^ 1.9; seeds[i] = hit + Vector2.new(cos(a) * r, sin(a) * r) else seeds[i] = Vector2.new(U.shash(sd, i, 3) * w, U.shash(sd, i, 4) * h) end; seeds[i] = Vector2.new(math.clamp(seeds[i].X, -w, w), math.clamp(seeds[i].Y, -h, h)) end
	local list = {}
	for i, s in seeds do
		local poly = { Vector2.new(-w, -h), Vector2.new(w, -h), Vector2.new(w, h), Vector2.new(-w, h) }
		for j, q in seeds do if i ~= j then local d = s - q; if d.Magnitude > 1e-4 then local mid = (s + q) / 2; poly = clip(poly, d.X, d.Y, -(mid.X * d.X + mid.Y * d.Y)); if #poly < 3 then break end end end end
		if #poly >= 3 then
			local c = Vector2.zero; for _, p in poly do c += p end; c /= #poly; poly = jag(poly, sd, o.rough or .06); local pts = {}; for k, p in poly do local v = p - c; pts[k] = v * math.max(0, 1 - (o.gap or .04) / math.max(v.Magnitude, .05)) end
			table.insert(list, { mesh = S.extrude(pts, { depth = o.thick or .5, color = if type(o.color) == "function" then o.color(V(c.X, c.Y, 0)) else o.color, side = o.side }), centre = V(c.X, c.Y, 0), distance = (c - hit).Magnitude })
		end
	end
	return list
end
-- a ball made of broken plates: planets, eggs, shells, masks, orbs. Gives a list { mesh, centre, dir }. o = { radius, count, thick, gap, rough, seed, color or function(dir), side = colour of the broken edge, inside }
function S.plates(o)
	local R, sd, n, list, seeds = o.radius, o.seed or 1, o.count, {}, {}
	for i = 1, n do local y = 1 - (i - .5) / n * 2; local a = i * 2.39996 + U.shash(sd, i) * .7; local r = math.sqrt(1 - y * y); seeds[i] = (V(cos(a) * r, y, sin(a) * r) + U.unit(sd * 5 + i) * (o.uneven or .55) / math.sqrt(n)).Unit end
	for i, d in seeds do
		local x = d:Cross(if math.abs(d.Y) < .9 then V(0, 1, 0) else V(1, 0, 0)).Unit; local y = d:Cross(x); local big = if n < 14 then 2.4 else 7 / math.sqrt(n); local poly = { Vector2.new(-big, -big), Vector2.new(big, -big), Vector2.new(big, big), Vector2.new(-big, big) }
		for j, q in seeds do if i ~= j and d:Dot(q) > (if n < 14 then -.9 else .1) then local e = d - q; poly = clip(poly, x:Dot(e), y:Dot(e), d:Dot(e)); if #poly < 3 then break end end end
		if #poly >= 3 then
			local m, c, rim = Mesh.new(), d * R, {}; local mid2 = Vector2.zero; for _, p in poly do mid2 += p end; mid2 /= #poly; local cut = {}
			for k, p in poly do local q = poly[k % #poly + 1]; for s = 0, 2 do table.insert(cut, p:Lerp(q, s / 3)) end end
			for k, p in cut do local dir = (d + x * p.X + y * p.Y).Unit; local w = 1 - (o.gap or .02) * (1 + U.hash(math.floor(dir.X * 90), math.floor(dir.Y * 90), math.floor(dir.Z * 90)) * 14 * (o.rough or .1)); local pp = mid2 + (p - mid2) * w; rim[k] = (d + x * pp.X + y * pp.Y).Unit end
			local cd = (d + x * mid2.X + y * mid2.Y).Unit; local th, side, ins = o.thick or R * .06, o.side or gray(o), o.inside or o.side or gray(o); local f = if type(o.color) == "function" then o.color else function() return gray(o) end; local rise = 1 + (o.raise or .012) * U.hash(sd, i, 9)
			for k = 1, #rim do
				local a, b = rim[k], rim[k % #rim + 1]; local ha, hb = (a + cd).Unit, (b + cd).Unit; local ro = R * rise
				m:tri(cd * ro - c, ha * ro - c, hb * ro - c, f(cd), f(ha), f(hb)); m:tri(ha * ro - c, a * ro - c, b * ro - c, f(ha), f(a), f(b)); m:tri(ha * ro - c, b * ro - c, hb * ro - c, f(ha), f(b), f(hb))
				local a2, b2 = a * (R - th), b * (R - th); m:tri(a * ro - c, a2 - c, b2 - c, side, ins, ins); m:tri(a * ro - c, b2 - c, b * ro - c, side, ins, side); m:tri(cd * (R - th) - c, b2 - c, a2 - c, ins)
			end
			table.insert(list, { mesh = m, centre = c, dir = d })
		end
	end
	return list
end
-- ground from heights. o = { size = studs, cells, height = function(x, z), color or function(point, normal), round = true for a disc }
function S.ground(o)
	local m, n, s = Mesh.new(), o.cells or 40, o.size; local cache = {}
	local function at(i, j) local k = i * 1000 + j; if not cache[k] then local x, z = (i / n - .5) * s, (j / n - .5) * s; local e = s / n * .32; if i > 0 and i < n and j > 0 and j < n then x += U.shash(i, j, 1) * e; z += U.shash(i, j, 2) * e end; if o.round then local r = math.sqrt(x * x + z * z); local a = math.max(math.abs(x), math.abs(z)); if r > 1e-3 then x, z = x * a / r, z * a / r end end; cache[k] = V(x, if o.height then o.height(x, z) else 0, z) end; return cache[k] end
	for i = 0, n - 1 do for j = 0, n - 1 do local a, b, c, d = at(i, j), at(i, j + 1), at(i + 1, j + 1), at(i + 1, j); local function put(p, q, r) local nr = (q - p):Cross(r - p).Unit; m:tri(p, q, r, if type(o.color) == "function" then o.color((p + q + r) / 3, nr) else gray(o)) end; if (i + j) % 2 == 0 then put(a, b, c); put(a, c, d) else put(a, b, d); put(b, c, d) end end end
	return m
end
return S
