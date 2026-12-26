--!nocheck
-- Finished animations on the clock of the cutscene. Nothing gets uploaded and no Animator runs, so every moment can be frozen.
-- They lie in Cutscene/Clips: Clip.new(ctx.clips.fw_ChargedPunch, { at = 2 }). A clip is used like a Motion: actor:play, tip, chest, rope, Motion.mix
local Motion = require(script.Parent.Motion)
local Clip = setmetatable({}, { __index = Motion }); Clip.__index = Clip
local CF = CFrame.new
local code -- text to numbers
local function decode(text)
	if not code then code = table.create(256, 0); for i = 1, 64 do code[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i)] = i - 1 end end
	local n = #text; local out = buffer.create(n // 4 * 3); local p = 0
	for i = 1, n, 4 do local a, b, c, d = string.byte(text, i, i + 3); local v = code[a] * 262144 + code[b] * 4096 + code[c] * 64 + code[d]; buffer.writeu8(out, p, v // 65536); buffer.writeu8(out, p + 1, v // 256 % 256); buffer.writeu8(out, p + 2, v % 256); p += 3 end
	return out
end
local store = setmetatable({}, { __mode = "k" }) -- a move that is used twice is unpacked once
-- o = {
--   at     = when it starts, speed = 1, loop = true or false (default: as saved)
--   ground = CFrame of the point between the feet (he looks along -Z), or function(t) for somebody who walks: clips stay on the spot, the way is yours
--   to     = until when, needed for loops. trim = { from, to } inside the clip, in seconds
--   mirror = true swaps left and right
-- }
function Clip.new(source, o)
	o = o or {}; local data = if typeof(source) == "Instance" then require(source) else source; local n, parts = #data.parts, data.parts; local keys = store[data]
	if not keys then
		local b = decode(data.d); keys = {}; for _, p in parts do keys[p] = table.create(data.frames) end
		for f = 0, data.frames - 1 do for i, p in parts do
			local a = (f * n + i - 1) * 14; local function r(k) return buffer.readi16(b, a + k * 2) end; local qx, qy, qz, qw = r(3), r(4), r(5), r(6); local l = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)
			keys[p][f + 1] = CF(r(0) / data.scale, r(1) / data.scale, r(2) / data.scale, qx / l, qy / l, qz / l, qw / l)
		end end; store[data] = keys
	end
	local first, last = 0, (data.frames - 1) / data.fps; if o.trim then first, last = o.trim[1], o.trim[2] end
	local self = setmetatable({ baked = keys, fps = data.fps, count = data.frames, name = data.name, first = first, length = math.max(last - first, 1 / 60), start = o.at or 0, speed = o.speed or 1, ground = o.ground or CF(), mirror = o.mirror, rate = 60 }, Clip)
	if o.loop == nil then self.loop = data.loop else self.loop = o.loop end
	self.from = self.start; self.to = o.to or self.start + self.length / self.speed; self.frames = table.create(math.ceil((self.to - self.from) * 60) + 1, true)
	self.marks = {}; for _, m in data.marks do table.insert(self.marks, { self.start + (m[1] - first) / self.speed, m[2], m[3] }) end
	return self
end
local function flip(c) local x, y, z, a, b, d, e, f, g, h, i, j = c:GetComponents(); return CF(-x, y, z, a, -b, -d, -e, f, g, -h, i, j) end
local OTHER = { ra = "la", la = "ra", rl = "ll", ll = "rl" }
function Clip:at(t)
	if self.memo == t then return self.solved end
	local s = math.max(0, t - self.start) * self.speed; s = if self.loop then s % self.length else math.min(s, self.length); s += self.first
	local g = (if type(self.ground) == "function" then self.ground(t) else self.ground) * CF(0, 3, 0); local out = {}
	local x = s * self.fps; local i = math.clamp(x // 1, 0, self.count - 1); local u = x - i; local j = math.min(i + 1, self.count - 1)
	for k, list in self.baked do local c = if u < 1e-3 then list[i + 1] else list[i + 1]:Lerp(list[j + 1], u); if self.mirror then out[OTHER[k] or k] = g * flip(c) else out[k] = g * c end end
	self.memo, self.solved = t, out; return out
end
-- the moment of a mark: clip:mark("Hit") or clip:mark("Hit", 2) for the second one. Flash, shake and sound belong exactly there
function Clip:mark(name, n) local k = 0; for _, m in self.marks do if m[2] == name then k += 1; if k == (n or 1) then return m[1] end end end; return nil end
return Clip
