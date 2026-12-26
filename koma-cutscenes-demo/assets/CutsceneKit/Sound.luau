-- Sound effects on the master clock. A cue without an id is skipped and counted, so a cutscene can be tested before the sounds exist.
local Sound = {}; Sound.__index = Sound
-- cues = { { time, "rbxassetid://..." or "", volume, speed = 1, pre = 0, stop = time or nil, fade = seconds, loop = true, sync = true }, ... }
--   time = the moment of the HIT. pre = seconds inside the file before that hit (a whoosh into a blow): the sound starts that much earlier. scripts/sound.py makes one finished file, then it is not needed
--   sync = for one long file with all effects of the film: it is put right again when the picture had to wait
function Sound.new(cues, speed)
	local folder = Instance.new("Folder"); folder.Name = "CutsceneSound"; folder.Parent = game:GetService("SoundService"); local self = setmetatable({ folder = folder, list = {}, missing = 0 }, Sound); local load = {}
	for i, c in cues or {} do
		if c[2] and c[2] ~= "" then
			local rate = c.speed or 1; local start = c[1] - (c.pre or 0) / rate; local skip = 0; if start < 0 then start, skip = 0, -start * rate end
			local s = Instance.new("Sound"); s.Name = "Cue" .. i; s.SoundId, s.Volume, s.PlaybackSpeed = c[2], c[3] or .5, rate * (speed or 1); s.Looped = c.loop or false; s.Parent = folder; table.insert(load, s)
			table.insert(self.list, { t = start, skip = skip, rate = rate, sync = c.sync, s = s, v = s.Volume, stop = c.stop, fade = c.fade or .15 })
		else self.missing += 1 end
	end
	if #load > 0 then task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(load) end) end) end
	return self
end
function Sound:update(t0, t1)
	for _, c in self.list do
		if c.t > t0 and c.t <= t1 then c.s.Volume = c.v; c.s.TimePosition = c.skip; c.s:Play(); c.at = t1 end
		if c.sync and c.s.IsPlaying and c.s.TimeLength > 0 and t1 - c.at > .3 then
			local want = (t1 - c.t) * c.rate + c.skip; if want < c.s.TimeLength and math.abs(c.s.TimePosition - want) > .06 then c.s.TimePosition = want; c.at = t1 end
		end
		if c.stop and c.s.IsPlaying then c.s.Volume = c.v * math.clamp((c.stop - t1) / c.fade, 0, 1); if t1 >= c.stop then c.s:Stop() end end
	end
end
function Sound:destroy() self.folder:Destroy() end
return Sound
