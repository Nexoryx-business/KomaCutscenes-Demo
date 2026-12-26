--!nocheck
-- One clock runs everything. play() runs the cutscene, seek(t) freezes any moment, stop() puts the world back.
local RunService = game:GetService("RunService")
local Kit = script.Parent
local Stage, Rig, Look, Sound = require(Kit.Stage), require(Kit.CameraRig), require(Kit.Look), require(Kit.Sound)
local Show = {}; Show.__index = Show
local LONGEST = 10 -- the free demo plays up to 10 seconds, the full version has no limit

-- cutscene = Folder with a ModuleScript "Timeline", a Folder "Scenes" and, if meshes were made beforehand, the Folder "Meshes" from scripts/meshes.py. Start from assets/Cutscene
function Show.new(cutscene, character)
	local def = require(cutscene.Timeline); local self = setmetatable({ def = def, t = 0, scenes = {}, origins = {}, active = {}, errors = {}, state = "idle" }, Show)
	if def.Length > LONGEST then warn("[Cutscene] the free demo plays up to 10 seconds, the full version has no limit"); def.Length = LONGEST end
	Stage.library, Stage.meta = cutscene:FindFirstChild("Meshes"), nil
	local folder = Instance.new("Folder"); folder.Name = "CutsceneStage"; folder.Parent = workspace; self.folder = folder
	local mods = cutscene.Scenes:GetChildren(); table.sort(mods, function(a, b) return a.Name < b.Name end)
	self.ctx = { def = def, character = character, show = self, kit = Kit, library = cutscene:FindFirstChild("Library"), clips = cutscene:FindFirstChild("Clips") } -- library = Folder with finished effects for Fx.library, clips = Folder with finished animations for Clip.new
	-- all scenes build side by side: every mesh waits for Roblox, so this is several times faster than one after the other
	local U = require(Kit.Util); for i, m in mods do self.origins[m.Name] = CFrame.new((i - 1) % 4 * 6000, 3000, (i - 1) // 4 * 6000) end -- far apart and high above the map, so scenes never see each other
	for _, m in mods do local ok, scene = pcall(require, m); if ok and scene.At then self.origins[m.Name] = self.origins[scene.At] or error("no scene " .. scene.At) end end -- At = "1_Place": plays in the same place as another scene
	local made = U.all(#mods, function(i)
		local m = mods[i]; local started = os.clock(); local inst
		local ok, err = xpcall(function()
			local scene = require(m); local s = setmetatable({ name = m.Name, from = scene.From, to = scene.To }, { __index = scene })
			s.stage = Stage.new(m.Name, folder, self.origins[m.Name]); s:build(self.ctx, s.stage); inst = s
		end, debug.traceback)
		if not ok then self.errors[m.Name] = err; warn("[Cutscene] " .. m.Name .. " could not be built: " .. err) end
		self.slowest = math.max(self.slowest or 0, os.clock() - started); return inst or false
	end)
	for i = 1, #mods do if made[i] then table.insert(self.scenes, made[i]) end end
	self.look, self.sound = Look.new(def), nil; self.rig = Rig.new(def); return self
end
-- the stage of a scene: cameras use it as their zero point
function Show:origin(name) return self.origins[name] or error("no scene " .. name) end
function Show:step(t, dt)
	self.t = t; self.ctx.t = t; self.ctx.origin = function(n) return self:origin(n) end; self.def.origin = self.ctx.origin
	self.ctx.camera = self.rig:update(t, self.ctx)
	for _, s in self.scenes do
		s.stage.prev = t - dt -- effects that fire once look at this: a jump to another time fires nothing
		if t >= s.from and t < s.to then
			self.active[s] = true; local ok, err = xpcall(s.update, debug.traceback, s, self.ctx, t, dt)
			if not ok and not self.errors[s.name] then self.errors[s.name] = err; warn(string.format("[Cutscene] %s at %.2f s: %s", s.name, t, err)) end
		elseif self.active[s] then self.active[s] = nil; s.stage:hideAll() end
	end
	self.look:update(t)
end
function Show:seek(t) if self.conn then self.conn:Disconnect(); self.conn = nil end; self.state = "frozen"; self:step(t, 0) end
-- run through everything once behind a black screen: the first time something is drawn costs a long frame, and this moves that cost into the loading time
function Show:warm(every)
	for t = 0, self.def.Length - .01, .1 do self:step(t, 0) end -- finds the meshes that change
	for t = 0, self.def.Length - .01, every or .5 do if self.state == "stopped" then return end; self:step(t, 0); RunService.RenderStepped:Wait() end
end
function Show:pace(v) for _, s in self.scenes do s.stage:pace(v) end end
-- like seek, but with particles: plays the last "lead" seconds before t and then freezes everything. Waits until it is there
function Show:hold(t, lead)
	if self.conn then self.conn:Disconnect(); self.conn = nil end; self.state = "frozen"; for _, s in self.scenes do s.stage:hideAll() end; self:pace(1)
	local x = math.max(0, t - (lead or 1.2)); self:step(x, 0)
	while x < t do local d = math.min(RunService.Heartbeat:Wait(), .05, t - x); x += d; self:step(x, d) end; self:pace(0)
end
function Show:play(speed, done)
	for _, s in self.scenes do s.stage:hideAll() end; speed = speed or 1; self:pace(math.min(speed, 1)); if self.conn then self.conn:Disconnect() end; if self.sound then self.sound:destroy() end
	self.sound = Sound.new(self.def.Sounds, speed); self.state = "playing"; self.frames, self.worst, self.started = 0, 0, os.clock(); local t, first = 0, true
	self.conn = RunService.RenderStepped:Connect(function(dt)
		if first then first = false; self:step(0, 0); self.sound:update(-1, 0); self.started = os.clock() return end -- the frame after building is long: do not count it
		local d = math.min(dt, .1) * speed; self.frames += 1; self.worst = math.max(self.worst, dt); local t0 = t; t += d
		if t >= self.def.Length then self:step(self.def.Length - 1e-3, 0); self.conn:Disconnect(); self.conn = nil; self.state = "done"; self.seconds = os.clock() - self.started; if done then task.spawn(done) end return end
		self:step(t, d); self.sound:update(t0, t)
	end)
end
function Show:stop()
	if self.conn then self.conn:Disconnect(); self.conn = nil end; if self.sound then self.sound:destroy(); self.sound = nil end
	self.look:destroy(); self.rig:release(); for _, s in self.scenes do s.stage:destroy() end; self.folder:Destroy(); self.state = "stopped"
end
return Show
