--!nocheck
-- The only module that touches Lighting, post effects and the screen layers. Puts everything back at the end.
local Lighting, Players = game:GetService("Lighting"), game:GetService("Players")
local U, Paint = require(script.Parent.Util), require(script.Parent.Paint)
local Look = {}; Look.__index = Look
-- every look starts from this; a cutscene only writes what differs
local BASE = { ambient = Color3.new(), brightness = 0, clock = 0, exposure = 0, bloom = .6, bloomSize = 24, bloomThreshold = 1.1, contrast = .1, saturation = 0, lift = 0, tint = Color3.new(1, 1, 1), blur = 0, vignette = .5, latitude = 0, fog = 100000, fogColor = Color3.new() }
Look.BASE = BASE
-- where the sun stands: a look may have sun = Vector3 (the direction from the stage TO the sun) instead of clock and latitude. Measured in Studio, exact to four digits
function Look.sun(dir) local d = dir.Unit; return 12 - math.deg(math.atan2(d.X, d.Y)) / 15, math.clamp(math.deg(math.asin(d.Z)) + 23.5, -90, 90) end
-- def.Looks = { { time, look, blend seconds }, ... }   def.Screen = function(t) return { black = 0..1, flash = 0..1, flashColor = Color3, bars = height share 0..0.2 } end
function Look.new(def)
	local self = setmetatable({ rows = {}, screen = def.Screen, saved = {}, parked = {}, made = {} }, Look)
	for i, r in def.Looks do local l = table.clone(BASE); for k, v in r[2] do if k == "sun" then l.clock, l.latitude = Look.sun(v) elseif BASE[k] == nil then error("unknown look value: " .. k) else l[k] = v end end; self.rows[i] = { r[1], l, r[3] or 0 } end
	for _, k in { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "GeographicLatitude", "ExposureCompensation", "FogEnd", "FogStart", "FogColor", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows" } do self.saved[k] = Lighting[k] end; Lighting.GlobalShadows = true
	-- "Soft" light has no direction: a lamp then lights both sides of a body. Realistic light gives real edges and shadows
	for k, v in { LightingStyle = Enum.LightingStyle.Realistic, PrioritizeLightingQuality = true } do pcall(function() local was = (Lighting :: any)[k]; (Lighting :: any)[k] = v; self.saved[k] = was end) end -- only Studio may write these. In a game the place file sets them
	for _, d in Lighting:GetChildren() do if d:IsA("PostEffect") or d:IsA("Atmosphere") or d:IsA("Sky") or d:IsA("Clouds") then table.insert(self.parked, d); d.Parent = nil end end
	local function mk(class) local i = Instance.new(class); i.Name = "Cutscene" .. class; i.Parent = Lighting; table.insert(self.made, i); return i end
	-- with a sun the day comes, and with it a blue sky. The stage is black unless the cutscene brings its own Sky
	if def.Sky then local s = def.Sky:Clone(); s.Parent = Lighting; table.insert(self.made, s) else local s = mk("Sky"); for _, k in { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" } do s[k] = "rbxasset://textures/blackBkg_square.png" end; s.CelestialBodiesShown, s.StarCount = false, 0 end
	self.bloom, self.cc, self.blur = mk("BloomEffect"), mk("ColorCorrectionEffect"), mk("BlurEffect")
	local p = Players.LocalPlayer; local g = Instance.new("ScreenGui"); g.Name = "CutsceneScreen"; g.IgnoreGuiInset, g.DisplayOrder, g.ResetOnSpawn = true, 900, false; g.Parent = p and p:FindFirstChildOfClass("PlayerGui") or game:GetService("StarterGui"); table.insert(self.made, g)
	local function layer(z, size, pos) local f = Instance.new("Frame"); f.BorderSizePixel, f.BackgroundColor3, f.ZIndex, f.Size, f.Position, f.BackgroundTransparency = 0, Color3.new(), z, size or UDim2.fromScale(1, 1), pos or UDim2.new(), 1; f.Parent = g; return f end
	local v = Instance.new("ImageLabel"); v.BackgroundTransparency, v.Size, v.ZIndex, v.ImageContent = 1, UDim2.fromScale(1, 1), 1, Paint.get("vignette"); v.Parent = g; self.vig = v
	self.flash, self.black, self.top, self.bottom = layer(5), layer(6), layer(7), layer(7); self.top.BackgroundTransparency, self.bottom.BackgroundTransparency = 0, 0; self.bottom.AnchorPoint, self.bottom.Position = Vector2.new(0, 1), UDim2.fromScale(0, 1)
	return self
end
function Look:update(t)
	local i = 1; while self.rows[i + 1] and self.rows[i + 1][1] <= t do i += 1 end
	local row, l = self.rows[i], self.rows[i][2]; local u = if row[3] > 0 and i > 1 then U.smooth((t - row[1]) / row[3]) else 1
	if u < 1 then local a, b = self.rows[i - 1][2], l; l = {}; for k, v in b do l[k] = if typeof(v) == "Color3" then a[k]:Lerp(v, u) else a[k] + (v - a[k]) * u end end
	Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness, Lighting.ClockTime, Lighting.ExposureCompensation, Lighting.FogEnd, Lighting.FogStart, Lighting.FogColor = l.ambient, l.ambient, l.brightness, l.clock, l.exposure, l.fog, 0, l.fogColor
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.GeographicLatitude = 0, 0, l.latitude -- clock and latitude together set where the sun stands
	self.bloom.Intensity, self.bloom.Size, self.bloom.Threshold = l.bloom, l.bloomSize, l.bloomThreshold; self.cc.Contrast, self.cc.Saturation, self.cc.Brightness, self.cc.TintColor = l.contrast, l.saturation, l.lift, l.tint; self.blur.Size = l.blur; self.vig.ImageTransparency = 1 - l.vignette
	local s = if self.screen then self.screen(t) else {}
	self.flash.BackgroundTransparency = 1 - (s.flash or 0); self.flash.BackgroundColor3 = s.flashColor or Color3.new(1, 1, 1); self.black.BackgroundTransparency = 1 - (s.black or 0); if s.blur then self.blur.Size = s.blur end
	self.top.Size = UDim2.fromScale(1, s.bars or 0); self.bottom.Size = self.top.Size
end
function Look:destroy() for k, v in self.saved do pcall(function() (Lighting :: any)[k] = v end) end; for _, m in self.made do m:Destroy() end; for _, d in self.parked do d.Parent = Lighting end end
return Look
