--!nocheck
-- Builds glowing meshes in code. No uploads, no asset files. Colours sit on the corners, so gradients cost nothing.
-- Give the colours you want to see on screen; U.neon corrects them. A channel at 255 glows.
-- Limits of Roblox: 20,000 triangles and 2048 studs in each direction for one mesh. A published game needs "Allow Mesh / Image APIs" switched on.
local AssetService = game:GetService("AssetService")
local U = require(script.Parent.Util)
local Mesh = {}; Mesh.__index = Mesh
Mesh.MAX = 20000

function Mesh.new() return setmetatable({ p = {}, c = {}, n = 0 }, Mesh) end
function Mesh:tri(a, b, c, ca, cb, cc)
	local p, k, n = self.p, self.c, self.n
	p[n + 1], p[n + 2], p[n + 3] = a, b, c; k[n + 1], k[n + 2], k[n + 3] = ca, cb or ca, cc or ca; self.n = n + 3
	return self
end
function Mesh:quad(a, b, c, d, ca, cb, cc, cd) cb = cb or ca; self:tri(a, b, c, ca, cb, cc or cb); return self:tri(a, c, d, ca, cc or cb, cd or ca) end
-- a band between two lists of points
function Mesh:band(left, right, colL, colR)
	for i = 1, #left - 1 do self:quad(left[i], right[i], right[i + 1], left[i + 1], colL[i], colR[i], colR[i + 1], colL[i + 1]) end
	return self
end
-- copy another builder into this one, moved by cf
function Mesh:add(other, cf)
	for i = 1, other.n, 3 do
		local a, b, c = other.p[i], other.p[i + 1], other.p[i + 2]; if cf then a, b, c = cf * a, cf * b, cf * c end
		self:tri(a, b, c, other.c[i], other.c[i + 1], other.c[i + 2])
	end
	return self
end
function Mesh:triangles() return self.n / 3 end
-- paints light into the colours. Glowing meshes get no light from the map, so this is what gives them form and material. Do it once, after the shape is finished.
-- o = { dir = where the main light comes from, key, fill = strength of light and shadow, color = colour of the light, back = { direction, colour, strength } (a second light from behind), grain = uneven tones 0..1, low, dark = below the height "low" everything gets darker by "dark" }
function Mesh:shade(o)
	o = o or {}; local dir, key, fill = (o.dir or Vector3.new(-.5, .75, .45)).Unit, o.key or .95, o.fill or .22; local lc, grain = o.color or Color3.new(1, 1, 1), o.grain or .12; local bd, bc, bs; if o.back then bd, bc, bs = o.back[1].Unit, o.back[2], o.back[3] or .6 end
	for i = 1, self.n, 3 do
		local a, b, c = self.p[i], self.p[i + 1], self.p[i + 2]; local n = (b - a):Cross(c - a); if n.Magnitude > 1e-9 then n = n.Unit; local g = (a + b + c) / 3
			local k = math.max(0, n:Dot(dir)) * key; local s = 1 + (U.hash(g.X * 3.1, g.Y * 3.7, g.Z * 2.9) - .5) * 2 * grain; if o.low then s *= 1 - (o.dark or .6) * U.smooth((o.low - g.Y) / math.max(math.abs(o.low), .5)) end; local w = if bd then math.max(0, n:Dot(bd)) ^ 1.5 * bs else 0
			for j = i, i + 2 do local q = self.c[j]; self.c[j] = Color3.new(math.min(1, (q.R * (fill + k * lc.R) + (if bd then bc.R * w else 0)) * s), math.min(1, (q.G * (fill + k * lc.G) + (if bd then bc.G * w else 0)) * s), math.min(1, (q.B * (fill + k * lc.B) + (if bd then bc.B * w else 0)) * s)) end
		end
	end
	return self
end
-- gives every triangle a new colour: fn(middle, normal, old colour)
function Mesh:paint(fn) for i = 1, self.n, 3 do local a, b, c = self.p[i], self.p[i + 1], self.p[i + 2]; local n = (b - a):Cross(c - a); local k = fn((a + b + c) / 3, if n.Magnitude > 1e-9 then n.Unit else Vector3.yAxis, self.c[i]); self.c[i], self.c[i + 1], self.c[i + 2] = k, k, k end return self end

-- an empty editable mesh. Waits when the memory for things made in code is used up at the moment
function Mesh.blank()
	for _ = 1, 400 do local ok, em = pcall(function() return AssetService:CreateEditableMesh() end); if ok and em then return em end; task.wait(.05) end
	error("no memory left for new meshes: lower Mesh.AT_ONCE or build fewer")
end
-- turns the builder into a MeshPart. May wait a moment, so call it while loading, never during the show.
-- returns part, centre, main colour: the part belongs at cf * CFrame.new(centre)
-- meshes in the making, counted in triangles. A player's game has much less mesh memory than Studio's edit mode: 12 big ones at once fail there
local busy, count = 0, 0
Mesh.AT_ONCE, Mesh.COUNT = 14000, 6 -- triangles and meshes. Lower both when meshes are missing in Play
-- material = nil: glows and shows exactly your colours. material = Enum.Material.Slate, Metal, Basalt ...: takes the light, shadows and texture of the map
function Mesh:part(name, material)
	local size = self.n / 3 + 300; while count > 0 and (busy + size > Mesh.AT_ONCE or count >= Mesh.COUNT) do task.wait() end; busy += size; count += 1
	local ok, a, b, c = xpcall(Mesh.make, debug.traceback, self, name, material); busy -= size; count -= 1; if not ok then error(a, 0) end; return a, b, c
end
function Mesh:make(name, material)
	local n = self.n; assert(n > 0, "empty mesh: " .. tostring(name)); assert(n / 3 <= Mesh.MAX, tostring(name) .. " has more than 20,000 triangles")
	local lo, hi = self.p[1], self.p[1]; for i = 1, n do lo = lo:Min(self.p[i]); hi = hi:Max(self.p[i]) end
	local centre = (lo + hi) / 2; local size = hi - lo; assert(math.max(size.X, size.Y, size.Z) <= 2048, tostring(name) .. " is wider than 2048 studs, the most Roblox allows: a sky needs a radius of 1000 or less")
	local em = Mesh.blank()
	local ids = {}; local mr, mg, mb, mw = 0, 0, 0, 1e-6 -- main colour, bright corners count more: needed to darken the mesh without changing its hue
	for i = 1, n, math.max(1, n // 3000) do local c = self.c[i]; local w = (c.R + c.G + c.B) ^ 2; mr += c.R * w; mg += c.G * w; mb += c.B * w; mw += w end
	local function colour(c)
		local key = math.floor(c.R * 255 + .5) * 65536 + math.floor(c.G * 255 + .5) * 256 + math.floor(c.B * 255 + .5)
		local id = ids[key]; if not id then id = em:AddColor(if material then c else U.neon(c), 1); ids[key] = id end; return id
	end
	for i = 1, n, 3 do
		local a, b, c = self.p[i], self.p[i + 1], self.p[i + 2]
		if (b - a):Cross(c - a).Magnitude > 1e-7 then
			local f = em:AddTriangle(em:AddVertex(a - centre), em:AddVertex(b - centre), em:AddVertex(c - centre))
			em:SetFaceColors(f, { colour(self.c[i]), colour(self.c[i + 1]), colour(self.c[i + 2]) })
		end
	end
	-- the finished copy is much lighter than the editable one
	local content, frozen = Content.fromObject(em), false
	local ok, result, plain = pcall(function() return AssetService:CreateDataModelContentAsync(content) end)
	if ok and typeof(plain) == "Content" then content = plain; frozen = true elseif ok and typeof(result) == "Content" then content = result; frozen = true end
	local part = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box })
	if frozen then em:Destroy() end
	part.Name = name or "Mesh"; part.Material = material or Enum.Material.Neon; part.Color = Color3.new(1, 1, 1); part.DoubleSided = true
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Locked = true, false, false, false, material ~= nil, true
	return part, centre, Color3.new(mr / mw, mg / mw, mb / mw)
end
return Mesh
