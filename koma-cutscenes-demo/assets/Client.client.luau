-- Entry point (StarterPlayerScripts). Start: press the key, or player:SetAttribute("CutscenePlay", 1). The number is the speed. nil or X stops it.
local KEY, STOP_KEY, AUTOPLAY = Enum.KeyCode.M, Enum.KeyCode.X, false
local Players, RS, UIS, StarterGui = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("UserInputService"), game:GetService("StarterGui")
local player = Players.LocalPlayer; local Show = require(RS:WaitForChild("CutsceneKit"):WaitForChild("Show")); local cutscene = RS:WaitForChild("Cutscene"); local show, busy, cancel, conns = nil, false, false, {}

local function finish()
	if not show then cancel = busy return end; local s = show; show = nil; s:stop(); for _, c in conns do c:Disconnect() end; conns = {}
	local char = player.Character; local root = char and char:FindFirstChild("HumanoidRootPart"); if root then root.Anchored = false end
	if char then for _, d in char:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 0 end end end
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end); player:SetAttribute("CutscenePlay", nil)
end
local function start(speed)
	if show or busy then return end; busy, cancel = true, false
	local char = player.Character or player.CharacterAdded:Wait(); local root, hum = char:WaitForChild("HumanoidRootPart"), char:WaitForChild("Humanoid")
	local wait = Instance.new("ScreenGui"); wait.IgnoreGuiInset, wait.DisplayOrder = true, 1000; local f = Instance.new("Frame"); f.Size, f.BackgroundColor3, f.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(), 0; f.Parent = wait; wait.Parent = player:WaitForChild("PlayerGui") -- black while building
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end); root.Anchored = true
	local function back() busy, show = false, nil; wait:Destroy(); root.Anchored = false; pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end); player:SetAttribute("CutscenePlay", nil) end
	local t0 = os.clock(); local ok, s = pcall(Show.new, cutscene, char)
	if not ok then warn("[Cutscene] " .. tostring(s)); return back() end
	if cancel or hum.Health <= 0 then s:stop(); return back() end -- stopped, or died, while loading
	show = s; local fine, err = pcall(s.warm, s); if not fine and s.state ~= "stopped" then warn("[Cutscene] warm: " .. tostring(err)) end; busy = false -- draws everything once behind the black screen, so nothing stutters later
	if s.state == "stopped" then wait:Destroy() return end
	if hum.Health <= 0 then s:stop(); return back() end
	local built = os.clock() - t0
	table.insert(conns, hum.Died:Connect(finish)); table.insert(conns, player.CharacterRemoving:Connect(finish))
	table.insert(conns, game:GetService("RunService").RenderStepped:Connect(function() for _, d in char:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1 end end end))
	s:play(speed, function()
		print(string.format("[Cutscene] done: %.1f s, %.1f fps average, longest frame %.0f ms, loading %.1f s, errors %d, sounds without id %d", s.seconds, s.frames / s.seconds, s.worst * 1000, built, (function() local n = 0; for _ in s.errors do n += 1 end return n end)(), s.sound and s.sound.missing or 0)); player:SetAttribute("CutsceneDone", true); finish()
	end); task.delay(.1, function() wait:Destroy() end)
end
UIS.InputBegan:Connect(function(i, typing) if typing then return end; if i.KeyCode == KEY then start(1) elseif i.KeyCode == STOP_KEY then finish() end end)
player:GetAttributeChangedSignal("CutscenePlay"):Connect(function() local v = player:GetAttribute("CutscenePlay"); if v then start(tonumber(v) or 1) else finish() end end)
if AUTOPLAY then task.delay(2, start, 1) end
