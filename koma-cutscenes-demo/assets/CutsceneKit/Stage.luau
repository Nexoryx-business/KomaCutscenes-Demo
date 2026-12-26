--!nocheck
-- One stage per scene. Everything made here is hidden by itself when the scene ends, and destroyed when the show stops.
local U, Paint = require(script.Parent.Util), require(script.Parent.Paint)
local Stage = {}; Stage.__index = Stage
local HIDE, WHITE = CFrame.new(0, 100000, 0), Color3.new(1, 1, 1)

-- Roblox hides things it believes are covered by walls. Hollow meshes around the camera (sky, tunnels) count as walls and blank out whole scenes.
-- It never does that to avatars, and an idle Humanoid makes a Model count as one. So every mesh lives in a Model like this.
local function keep(name, parent)
	local m = Instance.new("Model"); m.Name = name; local h = Instance.new("Humanoid"); h.EvaluateStateMachine, h.RequiresNeck, h.BreakJointsOnDeath = false, false, false
	h.DisplayDistanceType, h.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff; h.Parent = m; m.Parent = parent; return m
end
-- for parts and live meshes you make yourself: puts them into such a Model on this stage. Without it Roblox may hide them, or what is behind them
function Stage:keep(part, name) part.CFrame = HIDE; part.Parent = keep(name or part.Name, self.folder); return part end
function Stage.new(name, parent, origin)
	local folder = Instance.new("Folder"); folder.Name = name; folder.Parent = parent
	local self = setmetatable({ folder = folder, origin = origin or CFrame.new(), items = {}, shown = {}, emitters = {}, junk = {}, prev = 0, speed = 1 }, Stage)
	self.solid = keep("Solid", folder); return self
end

local Obj = {}; Obj.__index = Obj
-- a new colour or size makes Roblox rebuild every mesh in the same Model (up to 0.4 s for a full scene). So a mesh that keeps changing moves into a Model of its own
function Obj:changed()
	self.changes = (self.changes or 0) + 1
	if self.changes == 3 and self.part.Parent == self.stage.solid then self.part.Parent = keep(self.part.Name, self.stage.folder) end
end
-- place it: cf is relative to the stage, scale is a number or Vector3 (only for meshes made with live = true), tint multiplies the colour (nil = unchanged, black = gone on a black background), alpha 0..1 = see-through (for fading out in front of a bright sky, where dark would look like a solid thing)
function Obj:at(cf, scale, tint, alpha)
	local c = self.centre
	if scale then
		local s = if typeof(scale) == "Vector3" then scale else Vector3.one * math.max(scale, .001); c = c * s; local size = self.base * s
		if (self.part.Size - size).Magnitude > .002 then self.part.Size = size; self:changed() end
	end
	self.part.CFrame = self.stage.origin * cf * CFrame.new(c); tint = tint or WHITE; if self.tint ~= tint then self.tint = tint; self.part.Color = if self.lit then tint else U.tint(tint, self.mean); self:changed() end
	alpha = alpha or 1; if self.alpha ~= alpha then if self.alpha or alpha ~= 1 then self.part.Transparency = 1 - alpha; self:changed() end; self.alpha = alpha end
	self.stage.shown[self] = true
end
function Obj:hide() if self.stage.shown[self] then self.stage.shown[self] = nil; self.part.CFrame = HIDE end end

-- builder = Mesh builder. live = true when it changes size during the show (such meshes get a Model of their own, otherwise all others redraw too)
-- material: see Mesh:part
function Stage:mesh(builder, name, live, material)
	local part, centre, mean = builder:part(name, material); part.CFrame = HIDE; part.Parent = if live then keep(name, self.folder) else self.solid
	local o = setmetatable({ stage = self, part = part, centre = centre, base = part.Size, mean = mean, lit = material ~= nil }, Obj); table.insert(self.items, o); return o
end
-- the same mesh once more, without building it again: use this for rows, towers, crowds. Copies share memory and load at once
function Stage:copy(obj, name, live)
	local part = obj.part:Clone(); part.CFrame = HIDE; part.Color = WHITE; part.Size = obj.base; part.Parent = if live then keep(name or "Copy", self.folder) else self.solid
	local o = setmetatable({ stage = self, part = part, centre = obj.centre, base = obj.base, mean = obj.mean, lit = obj.lit }, Obj); table.insert(self.items, o); return o
end
-- a mesh made before the show (scripts/meshes.py), by its name. These load at once, so a cutscene may have hundreds of them. obj.info has its family g, number i, size s and the extra fields the maker gave it (such as dir, side, birth)
-- They were saved around their middle and know where they belong: at(CFrame.new()) puts each one back to the place where it was made, so pieces of one thing fit together
Stage.library = nil -- the folder "Meshes" of the cutscene, set by the show
function Stage:asset(name, live)
	local lib = Stage.library or error("this cutscene has no folder Meshes: run scripts/meshes.py"); Stage.meta = Stage.meta or require(lib.Meta); local info = Stage.meta[name] or error("no mesh called " .. tostring(name))
	local part = lib.Parts[name]:Clone(); part.CFrame = HIDE; part.Parent = if live then keep(name, self.folder) else self.solid
	local o = setmetatable({ stage = self, part = part, centre = info.c, base = info.s, mean = info.mean, lit = info.lit, info = info, name = name }, Obj); table.insert(self.items, o); return o
end
-- a whole family at once, in order. count = how many (more than there are: they repeat, give each one another size and turn)
function Stage:family(group, live, count)
	local lib = Stage.library or error("this cutscene has no folder Meshes: run scripts/meshes.py"); Stage.meta = Stage.meta or require(lib.Meta); local names = {}
	for n, m in Stage.meta do if m.g == group then table.insert(names, n) end end; table.sort(names, function(a, b) return Stage.meta[a].i < Stage.meta[b].i end); if #names == 0 then error("no family called " .. tostring(group)) end
	local out = {}; for i = 1, count or #names do out[i] = self:asset(names[(i - 1) % #names + 1], live) end; return out
end
-- builders = list of Mesh builders, or the name of a family of finished meshes. set:show(i, cf, scale, tint) shows one and hides the others: this is how lightning, fire and ribbons "redraw"
function Stage:flip(builders, name, live)
	local set = if type(builders) == "string" then self:family(builders, live) else U.all(#builders, function(i) return self:mesh(builders[i], name .. "_" .. i, live) end)
	local flip = { list = set }
	function flip:show(i, cf, scale, tint) i = (i - 1) % #set + 1; for k, o in set do if k == i then o:at(cf, scale, tint) else o:hide() end end end
	function flip:hide() for _, o in set do o:hide() end end
	return flip
end
-- soft glow that always faces the camera. card:set(position, studs or Vector2, colour, alpha 0..1, degrees, brightness)
function Stage:card(texture, onTop)
	local a = Instance.new("Part"); a.Name = "Card"; a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.Transparency, a.Size, a.CFrame = true, false, false, false, 1, Vector3.one * .05, HIDE
	local b = Instance.new("BillboardGui"); b.LightInfluence, b.AlwaysOnTop, b.ClipsDescendants, b.Enabled, b.MaxDistance, b.Adornee = 0, onTop or false, false, false, math.huge, a
	local i = Instance.new("ImageLabel"); i.BackgroundTransparency, i.Size = 1, UDim2.fromScale(1, 1); i.ImageContent = Paint.get(texture); i.Parent = b; b.Parent = a; a.Parent = self.folder
	local stage, card = self, { gui = b }
	function card:set(pos, size, color, alpha, degrees, bright)
		if alpha <= .002 then return self:hide() end
		b.Enabled = true; stage.shown[self] = true; a.CFrame = stage.origin * CFrame.new(pos); b.Size = if typeof(size) == "Vector2" then UDim2.fromScale(size.X, size.Y) else UDim2.fromScale(size, size)
		i.ImageColor3, i.ImageTransparency, i.Rotation, b.Brightness = color, 1 - math.min(alpha, 1), degrees or 0, bright or 1
	end
	function card:hide() if b.Enabled then b.Enabled = false; stage.shown[self] = nil end end
	return card
end
-- light that falls on lit things (figures, parts, meshes with a material). light:set(position, brightness, colour)
-- with angle (degrees) it is a spotlight: light:set(position, brightness, colour, the point it shines at)
function Stage:light(color, range, shadows, angle)
	local p = Instance.new("Part"); p.Size, p.Transparency, p.Name = Vector3.one * .05, 1, "Light"; local l = Instance.new(if angle then "SpotLight" else "PointLight"); if angle then l.Angle, l.Face = angle, Enum.NormalId.Front end; l.Color, l.Range, l.Shadows, l.Brightness = color, range or 30, shadows or false, 0; l.Parent = p; local o, stage, light = self:prop(p), self, {}
	function light:set(pos, b, c, at) if b <= .01 then return self:hide() end; stage.shown[self] = true; l.Brightness = b; if c then l.Color = c end; o:at(if at then CFrame.lookAt(pos, at) else CFrame.new(pos)) end
	function light:hide() stage.shown[self] = nil; l.Brightness = 0; o:hide() end
	return light
end
-- a normal part or model that belongs to this stage (props). It is moved away when the scene ends
function Stage:prop(inst, cf)
	for _, d in { inst, table.unpack(inst:GetDescendants()) } do if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false end end
	inst.Parent = self.folder; local stage, o = self, {}
	function o:at(c) inst:PivotTo(stage.origin * c); stage.shown[self] = true end
	function o:hide() if stage.shown[self] then stage.shown[self] = nil; inst:PivotTo(HIDE) end end
	if cf then o.home = cf end; inst:PivotTo(HIDE); return o
end
function Stage:hideAll() local list = {}; for o in self.shown do table.insert(list, o) end; for _, o in list do o:hide() end end
function Stage:destroy() for _, j in self.junk do j:Destroy() end; self.junk = {}; self.folder:Destroy() end
-- how fast particles run: 1 normal, 0 frozen. The show sets it
function Stage:pace(v) self.speed = v; for _, e in self.emitters do e.TimeScale = v end end
-- turn a flat shape towards the camera at a stage position
function Stage:facing(pos, camera, roll) return CFrame.new(pos) * (self.origin.Rotation:Inverse() * camera.Rotation) * CFrame.Angles(0, 0, roll or 0) end
Stage.HIDE = HIDE
return Stage
