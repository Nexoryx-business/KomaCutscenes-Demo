--!nocheck
-- R6 figure that is posed by numbers, so any moment can be shown again. Faceless by default: no face picture on the head.
local Actor = {}; Actor.__index = Actor
local V, CF, rad = Vector3.new, CFrame.new, math.rad
local PIVOT = { Head = V(0, 1, 0), ["Right Arm"] = V(1, .5, 0), ["Left Arm"] = V(-1, .5, 0), ["Right Leg"] = V(1, -1, 0), ["Left Leg"] = V(-1, -1, 0) }
local OFF = { Head = V(0, .5, 0), ["Right Arm"] = V(.5, -.5, 0), ["Left Arm"] = V(-.5, -.5, 0), ["Right Leg"] = V(-.5, -1, 0), ["Left Leg"] = V(.5, -1, 0) }
local KEY = { Head = "h", ["Right Arm"] = "ra", ["Left Arm"] = "la", ["Right Leg"] = "rl", ["Left Leg"] = "ll" }
local SIZE = { Torso = V(2, 2, 1), Head = V(2, 1, 1), ["Right Arm"] = V(1, 2, 1), ["Left Arm"] = V(1, 2, 1), ["Right Leg"] = V(1, 2, 1), ["Left Leg"] = V(1, 2, 1) }
-- degrees { lift forward, turn, spread }. root moves the whole body
Actor.POSES = {
	stand = { h = { 0, 0, 0 }, ra = { 3, 0, 4 }, la = { 3, 0, -4 }, rl = { 0, 0, 2 }, ll = { 0, 0, -2 } },
	guard = { h = { -6, 0, 0 }, ra = { 40, 0, 14 }, la = { 55, 0, -10 }, rl = { -14, 0, 6 }, ll = { 18, 0, -6 }, lean = -8 },
	raise = { h = { 16, 0, 0 }, ra = { 172, 0, 6 }, la = { -14, 0, -20 }, rl = { -8, 0, 8 }, ll = { 10, 0, -8 }, lean = 6 },
	swing = { h = { -12, 10, 0 }, ra = { 62, -30, -16 }, la = { -40, 0, -26 }, rl = { -30, 0, 6 }, ll = { 34, 0, -6 }, lean = -24, turn = 24 },
	brace = { h = { -18, 0, 0 }, ra = { 96, 0, -24 }, la = { 90, 0, 24 }, rl = { -26, 0, 8 }, ll = { 24, 0, -8 }, lean = -16 },
	fall = { h = { 22, 0, 0 }, ra = { 120, 0, 52 }, la = { 104, 0, -60 }, rl = { 28, 0, 18 }, ll = { -22, 0, -16 }, lean = 62 },
	float = { h = { 14, 0, 0 }, ra = { -12, 0, 30 }, la = { -12, 0, -30 }, rl = { -10, 0, 4 }, ll = { 14, 0, -4 }, lean = 4 },
	sit = { h = { -8, 0, 0 }, ra = { 62, 0, -6 }, la = { 62, 0, 6 }, rl = { 88, 0, 4 }, ll = { 88, 0, -4 }, lean = -4, down = 1.35 },
	kneel = { h = { -20, 0, 0 }, ra = { 30, 0, 6 }, la = { 60, 0, -4 }, rl = { -70, 0, 4 }, ll = { 84, 0, -4 }, lean = -14, down = 1.1 },
}
-- o = { character = a player's R6 character to copy, skin, shirt, pants = colours, faceless = true, material = of chest and legs, such as Fabric: dull, so that a low sun does not flash on them }
function Actor.new(stage, o)
	o = o or {}; local self = setmetatable({ stage = stage, limbs = {}, extras = {} }, Actor)
	local model = Instance.new("Model"); model.Name = "Actor"; local hum = Instance.new("Humanoid"); hum.EvaluateStateMachine, hum.RequiresNeck = false, false; hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None; hum.Parent = model
	local src = o.character; if src and not src:FindFirstChild("Torso") then src = nil end -- R15 has no Torso: use the plain figure
	for name, size in SIZE do
		local p
		if src and src:FindFirstChild(name) then p = src[name]:Clone(); for _, d in p:GetDescendants() do if not (d:IsA("Decal") or d:IsA("DataModelMesh")) or (d:IsA("Decal") and name == "Head" and o.faceless ~= false) then d:Destroy() end end
		else
			p = Instance.new("Part"); p.Size = size; p.Color = if name == "Torso" then o.shirt or Color3.fromRGB(40, 42, 50) elseif name:find("Leg") then o.pants or Color3.fromRGB(26, 27, 33) else o.skin or Color3.fromRGB(214, 178, 148)
			if name == "Head" then local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Head; m.Scale = V(1.25, 1.25, 1.25); m.Parent = p end
			p.Material = if name ~= "Head" and not name:find("Arm") then o.material or Enum.Material.SmoothPlastic else Enum.Material.SmoothPlastic; p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		end
		p.Name = name; p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CFrame = true, false, false, false, stage.HIDE; p.Parent = model; self.limbs[name] = p
	end
	if src then for _, c in src:GetChildren() do
		if c:IsA("Clothing") or c:IsA("BodyColors") or c:IsA("CharacterMesh") then c:Clone().Parent = model end
		local h = c:IsA("Accessory") and c:FindFirstChild("Handle"); local w = h and h:FindFirstChild("AccessoryWeld")
		if h then local limb = if w and w.Part1 and SIZE[w.Part1.Name] then w.Part1.Name else "Head"; local k = h:Clone(); for _, d in k:GetDescendants() do if d:IsA("JointInstance") or d:IsA("LuaSourceContainer") then d:Destroy() end end
			k.Anchored, k.CanCollide = true, false; k.Parent = model; table.insert(self.extras, { p = k, limb = limb, off = src[limb].CFrame:ToObjectSpace(h.CFrame) }) end
	end end
	model.Parent = stage.folder; self.model = model; return self
end
-- clothing, armour, hoods, bags: any mesh that sits on one limb and moves with it. cf = place inside the limb (middle = 0, hands and feet at y = -1, he looks along -Z). Leave material out for clothes: Fabric, Leather and the like turn into dark noise on small meshes made in code
-- A bare block figure looks like a test. Give everyone the camera comes close to a costume of at least five pieces, and not the same on both sides
-- builder = a Mesh builder, or the name of a finished mesh (then its material and place in the limb come with it)
function Actor:wear(limb, builder, cf, material)
	local part, centre; if type(builder) == "string" then local o = self.stage:asset(builder); part, centre = o.part, o.centre else part, centre = builder:part("Wear", material or Enum.Material.SmoothPlastic) end; part.CFrame = self.stage.HIDE; part.Parent = self.model; table.insert(self.extras, { p = part, limb = limb, off = (cf or CF()) * CF(centre) }); return part
end
local function mix(a, b, u, k) local x, y = a[k] or { 0, 0, 0 }, b[k] or { 0, 0, 0 }; return x[1] + (y[1] - x[1]) * u, x[2] + (y[2] - x[2]) * u, x[3] + (y[3] - x[3]) * u end
-- one still pose, for figures far away that hardly move. For anyone the viewer looks at use Motion and actor:play
-- ground = CFrame of the point between the feet (looks along -Z). poses by name or table, u = 0..1 from a to b, add = extra degrees per limb
function Actor:pose(ground, a, b, u, add)
	a = if type(a) == "string" then Actor.POSES[a] else a; b = if type(b) == "string" then Actor.POSES[b] else b or a; u = u or 0
	local function n(k) local x, y = a[k] or 0, b[k] or 0; return x + (y - x) * u end
	local torso = ground * CF(0, 3 - n("down"), 0) * CFrame.Angles(0, rad(n("turn")), 0) * CFrame.Angles(rad(n("lean")), 0, 0); self.limbs.Torso.CFrame = self.stage.origin * torso; self.at = torso
	for name, k in KEY do
		local x, y, z = mix(a, b, u, k); if add and add[k] then x += add[k][1]; y += add[k][2]; z += add[k][3] end
		self.limbs[name].CFrame = self.stage.origin * torso * CF(PIVOT[name]) * CFrame.Angles(0, 0, rad(z)) * CFrame.Angles(rad(x), 0, 0) * CFrame.Angles(0, rad(y), 0) * CF(OFF[name])
	end
	for _, e in self.extras do e.p.CFrame = self.limbs[e.limb].CFrame * e.off end
	self.stage.shown[self] = true
end
-- walks from one stage position to another. u = 0..1 of the way (feed it an even value, ease only the last bit so he does not slide). Returns the ground CFrame
function Actor:walk(from, to, u, stride, add)
	local way = to - from; local done = way.Magnitude * math.clamp(u, 0, 1); local swing = math.sin(done / (stride or 5) * 2 * math.pi) * math.min(1, done / 1.5, (way.Magnitude - done) / 1.5 + .001)
	local ground = CFrame.lookAt(from, to) * CF(0, 0, -done); local a = 36 * swing
	self:pose(ground, { h = { 2, -4 * swing, 0 }, ra = { -a * .8, 0, 4 }, la = { a * .8, 0, -4 }, rl = { a, 0, 0 }, ll = { -a, 0, 0 }, lean = -4, turn = 4 * swing, down = 2 * (1 - math.cos(rad(a))) * .85 }, nil, 0, add)
	return ground
end
-- shows the actor in a Motion at time t. This is the normal way to animate him
local FROM = { Head = "h", ["Right Arm"] = "ra", ["Left Arm"] = "la", ["Right Leg"] = "rl", ["Left Leg"] = "ll", Torso = "Torso" }
function Actor:play(motion, t)
	local o, now = self.stage.origin, motion:at(t); self.at = now.Torso
	for name, p in self.limbs do p.CFrame = o * now[FROM[name]] end
	for _, e in self.extras do e.p.CFrame = self.limbs[e.limb].CFrame * e.off end
	self.stage.shown[self] = true
end
-- a second skin that can flicker on over the body: this is how somebody turns into light, ink, ice, code. look = a colour (lines along all edges of the body), or { Torso = "Name of a finished mesh", ["Left Arm"] = ... } made around the middle of the limb
-- In update, after actor:play: skin:show(level 0..1). Lower the light on him at the same time, so that the body goes dark while the skin comes up. skin:show(level, { ["Left Arm"] = .2 }) sets single limbs: let it creep from the hand to the chest
function Actor:skin(look, width)
	local list, stage = {}, self.stage; local Mesh = require(script.Parent.Mesh)
	for name, size in SIZE do
		if typeof(look) == "Color3" then
			local b = Mesh.new(); local h = (if name == "Head" then V(1.3, 1.25, 1.3) else size) / 2 + V(.02, .02, .02); local w = (width or .05) / 2
			local function bar(c, s) for _, n in { V(1, 0, 0), V(0, 1, 0), V(0, 0, 1), V(-1, 0, 0), V(0, -1, 0), V(0, 0, -1) } do local a = V(n.Y, n.Z, n.X); local d = n:Cross(a); b:quad(c + (n + a + d) * s, c + (n - a + d) * s, c + (n - a - d) * s, c + (n + a - d) * s, look) end end
			for i = -1, 1, 2 do for j = -1, 1, 2 do bar(V(0, i * h.Y, j * h.Z), V(h.X, w, w)); bar(V(i * h.X, 0, j * h.Z), V(w, h.Y, w)); bar(V(i * h.X, j * h.Y, 0), V(w, w, h.Z)) end end
			list[name] = stage:mesh(b, "Skin_" .. name, true)
		elseif look[name] then list[name] = stage:asset(look[name], true) end
	end
	local skin, me = { list = list }, self
	function skin:show(level, each) for name, o in list do local k = math.clamp(each and each[name] or level, 0, 1); if k > .02 then o:at(stage.origin:Inverse() * me.limbs[name].CFrame, nil, Color3.new(k, k, k)) else o:hide() end end end
	function skin:hide() for _, o in list do o:hide() end end
	return skin
end
-- glowing copies of where he was a moment ago, for very fast moments. Make them in build: self.echo = actor:echoes(4, colour). In update: self.echo:show(motion, t, strength 0..1, seconds between them)
function Actor:echoes(count, color)
	local list, stage = {}, self.stage; local model = Instance.new("Model"); model.Name = "Echoes"
	for i = 1, count do list[i] = {}; for name, size in SIZE do local p = Instance.new("Part"); p.Size = (if name == "Head" then V(1.2, 1.2, 1.2) else size) * (1.02 - i * .02); p.Shape = if name == "Head" then Enum.PartType.Ball else Enum.PartType.Block; p.Material, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.CFrame = Enum.Material.Neon, true, false, false, false, false, stage.HIDE; p.Transparency = .02; p.Parent = model; list[i][name] = p end end
	model.Parent = stage.folder; local e = {}
	function e:show(motion, t, strength, gap)
		if strength <= .02 then return self:hide() end; stage.shown[self] = true
		for i, set in list do local now = motion:at(t - i * (gap or .045)); local k = strength * (1 - (i - .5) / count) ^ 1.3; for name, p in set do p.CFrame = stage.origin * now[FROM[name]]; p.Color = color; p.Transparency = 1 - k * .55 end end
	end
	function e:hide() if stage.shown[self] then stage.shown[self] = nil; for _, set in list do for _, p in set do p.CFrame = stage.HIDE end end end end
	return e
end
-- stage position of the end of a limb (hand, foot), to attach effects
function Actor:tip(limb) local p = self.limbs[limb]; return self.stage.origin:PointToObjectSpace((p.CFrame * CF(0, if limb == "Head" then .6 else -1.05, 0)).Position) end
function Actor:hide() self.stage.shown[self] = nil; for _, p in self.limbs do p.CFrame = self.stage.HIDE end; for _, e in self.extras do e.p.CFrame = self.stage.HIDE end end
return Actor
