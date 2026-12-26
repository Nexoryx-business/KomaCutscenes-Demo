--!nocheck
--!native
--!optimize 2
-- Textures drawn in code: soft cards, sparks, and flipbooks of 16 drawings for smoke, fire, impacts and electricity. No uploads and no ids.
-- They work on cards (Stage:card), particles, beams and trails (Fx). Add your own: Paint.DRAW.name = function() return Paint.image(...) end or Paint.flipbook(...)
local AssetService = game:GetService("AssetService")
local Paint = { cache = {} }
local sqrt, abs, max, min, clamp, floor, sin, cos, pi, atan2, mnoise = math.sqrt, math.abs, math.max, math.min, math.clamp, math.floor, math.sin, math.cos, math.pi, math.atan2, math.noise

local function finish(img) -- the finished copy is lighter than the editable one
	local content = Content.fromObject(img); local ok, result, plain = pcall(function() return AssetService:CreateDataModelContentAsync(content) end)
	if ok and typeof(plain) == "Content" then img:Destroy(); return plain elseif ok and typeof(result) == "Content" then img:Destroy(); return result end
	return content
end
-- a player's game has little memory for things made in code, and meshes are made at the same time: wait until there is room again
local function canvas(w, h)
	for _ = 1, 400 do local ok, img = pcall(function() return AssetService:CreateEditableImage({ Size = Vector2.new(w, h) }) end); if ok and img then return img end; task.wait(.05) end
	error("no memory left for new images")
end
local function draw(w, h, fn)
	local img = canvas(w, h)
	local b = buffer.create(w * h * 4)
	for y = 0, h - 1 do for x = 0, w - 1 do local l, a = fn(x, y); local i = (y * w + x) * 4; local g = clamp(l, 0, 1) * 255; buffer.writeu8(b, i, g); buffer.writeu8(b, i + 1, g); buffer.writeu8(b, i + 2, g); buffer.writeu8(b, i + 3, clamp(a, 0, 1) * 255) end end
	img:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), b); return img
end
-- fn(u, v) with u, v from -1 to 1 (v grows downwards) returns brightness 0..1 and alpha 0..1. White picture, coloured later
function Paint.image(w, h, fn) return finish(draw(w, h, function(x, y) return fn((x + .5) / w * 2 - 1, (y + .5) / h * 2 - 1) end)) end
-- 4 x 4 drawings in one picture. fn(u, v, k, i): k runs 0..1 over the life of the particle, i = number of the drawing. Roblox wants exactly 1024 pixels, so it is drawn at 512 and enlarged
function Paint.flipbook(fn)
	local small = draw(512, 512, function(x, y) local i = floor(y / 128) * 4 + floor(x / 128); local u, v = ((x % 128) + .5) / 64 - 1, ((y % 128) + .5) / 64 - 1; local l, a = fn(u, v, i / 15, i); return l, a * clamp((1 - max(abs(u), abs(v))) * 9, 0, 1) end)
	local big = canvas(1024, 1024)
	big:DrawImageTransformed(Vector2.new(512, 512), Vector2.new(2, 2), 0, small, { CombineType = Enum.ImageCombineType.Overwrite }); small:Destroy(); return finish(big)
end
local function fbm(x, y, z) return mnoise(x, y, z) + .5 * mnoise(x * 2.1 + 5, y * 2.1, z * 1.7) + .25 * mnoise(x * 4.3, y * 4.3 + 9, z * 2.6) end
Paint.fbm = fbm
local function hash(a, b) local s = sin(a * 127.1 + (b or 0) * 311.7) * 43758.5453; return s - floor(s) end
Paint.hash = hash

local D = {}; Paint.DRAW = D
---------------------------------------------------------------- single pictures
D.glow = function() return Paint.image(128, 128, function(u, v) return 1, max(0, 1 - sqrt(u * u + v * v)) ^ 2.2 end) end
D.core = function() return Paint.image(128, 128, function(u, v) return 1, clamp((1 - sqrt(u * u + v * v)) * 3.2, 0, 1) ^ 1.4 end) end
D.smoke = function() return Paint.image(128, 128, function(u, v) local r = sqrt(u * u + v * v); local n = fbm(u * 1.6 + 8, v * 1.6, 0); return .75 + n * .5, clamp((1 - r + n * .75) * 1.7, 0, 1) * clamp((1 - r) * 4, 0, 1) end) end
D.streak = function() return Paint.image(256, 32, function(u, v) return 1, max(0, 1 - abs(u)) ^ 1.3 * max(0, 1 - abs(v)) ^ 2 end) end
D.vignette = function() return Paint.image(128, 72, function(u, v) return 0, clamp((u * u * .55 + v * v * .55 - .35) * 1.1, 0, .85) end) end
-- long sharp splinter, stands upright: for sparks that fly along their direction
D.needle = function() return Paint.image(64, 128, function(u, v) local w = max(0, 1 - abs(v)) ^ .9 * (.5 + .5 * v) * .34; return 1, clamp((w - abs(u)) * 16, 0, 1) end) end
-- star with four thin points, the upright ones longer
D.glint = function() return Paint.image(128, 128, function(u, v) local x, y = abs(u), abs(v); local a = max(max(0, 1 - y) ^ 2.2 * clamp(1 - x * 26 * (.35 + y), 0, 1), max(0, 1 - x * 1.5) ^ 2.2 * clamp(1 - y * 30 * (.35 + x), 0, 1)); return 1, max(a, max(0, 1 - sqrt(u * u + v * v) * 5) ^ 1.3) end) end
-- shockwave: hard outer edge, torn inside, not equally thick everywhere
D.ring = function() return Paint.image(256, 256, function(u, v) local r, a = sqrt(u * u + v * v), atan2(v, u); local n = fbm(cos(a) * 2.2, sin(a) * 2.2, 3); local w = .1 + .1 * n; local q = (r - (.9 - w)) / w; return 1, clamp((.93 + .03 * n - r) * 34, 0, 1) * clamp(q, 0, 1) ^ 1.7 * clamp(.75 + n, .15, 1) end) end
-- small piece with corners: ash, paper, embers
D.flake = function() return Paint.image(64, 64, function(u, v) local d = min(.62 - u * .95 - v * .3, .5 + u * .8 - v * .62, .7 + v * .95 + u * .12, .74 + u * .1 - v * .99, .58 + u * .5 + v * .85); return (if u * .8 + v * .5 > .06 then .62 else 1), clamp(d * 14, 0, 1) end) end -- a splinter with a light and a dark side
-- line across a beam: hot in the middle, soft outside, and uneven along its length
D.energy = function() return Paint.image(256, 64, function(u, v) local n = fbm(u * 5, v * 1.2, 2); local y = abs(v + n * .28); return 1, clamp((.2 + .12 * n - y) * 9, 0, 1) + .55 * max(0, 1 - y * 1.25) ^ 2.4 end) end
-- cloth, bands and torn strips along a beam
D.band = function() return Paint.image(256, 64, function(u, v) local n = fbm(u * 9, v * 2, 1); return .72 + .34 * mnoise(u * 2, v * 3.1, 4) - .2 * abs(v), clamp((.9 + n * .16 - abs(v)) * 14, 0, 1) end) end
---------------------------------------------------------------- flipbooks
-- smoke that opens, turns inside out and tears apart. Lit from above
D.puff = function() return Paint.flipbook(function(u, v, k) local r = sqrt(u * u + v * v); local n = fbm(u * 2.2 + 7, v * 2.2 + k * .5, k * 1.4); local d = .36 + .46 * k ^ .5 - r + n * .5; return .52 - v * .34 + n * .7, clamp(d * 5, 0, 1) * clamp((1.12 - k) * 1.7 + n * 1.3, 0, 1) end) end
-- the same as a drawing: hard edges, two shades, holes that eat it up. For dark ink and anime smoke
D.ink = function() return Paint.flipbook(function(u, v, k) local r = sqrt(u * u + v * v); local n = fbm(u * 2 + 3, v * 2, k * 1.2); local d = .42 + .42 * k ^ .45 - r + n * .42; local hole = fbm(u * 3 + 20, v * 3, k * 2) + 1.15 - k * 1.75; return if n * .8 - v * .5 > .06 then 1 else .55, clamp(d * 26, 0, 1) * clamp(hole * 20, 0, 1) end) end
-- a tongue of fire: wide and hot below, torn off at the top
D.fire = function() return Paint.flipbook(function(u, v, k) local y = (1 - v) / 2; local n = fbm(u * 2.4, v * 1.7 + k * 3.2, k * 1.1); local w = (.62 * (1 - y) ^ .75) * min(1, y * 5 + .35) * (1 - .35 * k); local d = w - abs(u + n * .5 * y) + n * .3 * y; return clamp(.35 + d * 2.6 - y * .25, 0, 1), clamp(d * 9, 0, 1) * clamp((1.08 - k) * 3 - y * k * 2 + n, 0, 1) end) end
-- the first instant of a hit: uneven spikes that jump out and break up from the inside
D.hit = function() return Paint.flipbook(function(u, v, k) local r, a = sqrt(u * u + v * v), atan2(v, u) / pi; local s, best = 0, 0; for j = 1, 13 do local c = (j + hash(j, 1) * .7) / 13 * 2 - 1; local d = abs((a - c + 1) % 2 - 1) * pi * r; local len = (.4 + .58 * hash(j, 2)) * (1 - (1 - min(1, k * 3 + .35)) ^ 2); local w = (.035 + .05 * hash(j, 3)) * (1 - r / len) * (1 - k * .75); s = max(s, clamp((w - d) * 60, 0, 1)) end; best = clamp((.3 * (1 - k * 2.2) - r) * 20, 0, 1); return 1, max(s * clamp((r - k * .85 + .1) * 14, 0, 1), best) end) end
-- electric arc, a new one in every drawing: show it with fps = 15 to 24
D.arc = function() return Paint.flipbook(function(u, v, k, i) local function path(y, s) return .55 * (mnoise(y * 2.1, i * 3.7 + s, 1) + .5 * mnoise(y * 5.3, i * 2.9 + s, 2) + .3 * mnoise(y * 12, i * 5.1 + s, 3)) * (1 - y * y) end; local d = abs(u - path(v, 0)); local a = clamp((.03 - d) * 45, 0, 1) + .5 * max(0, 1 - d * 6) ^ 3; if v > -.2 then local e = abs(u - path(v, 0) - (v + .2) * .6 * (hash(i) - .5) * 2 - path(v, 9) * .2); a = max(a, clamp((.018 - e) * 55, 0, 1)) end; return 1, a * clamp((1 - abs(v)) * 6, 0, 1) end) end
-- low dust that rolls along the ground
D.dust = function() return Paint.flipbook(function(u, v, k) local n = fbm(u * 2.6 + k, v * 3, k * 1.3 + 5); local y = (v - .15) * 1.5; local r = sqrt(u * u + y * y); return .55 - v * .3 + n * .5, clamp((.4 + .4 * k ^ .5 - r + n * .45) * 3.4, 0, 1) * clamp((1.1 - k) * 1.5, 0, 1) * .85 end) end
Paint.FLIP = { puff = true, ink = true, fire = true, hit = true, arc = true, dust = true }

local drawing = false -- one picture at a time
function Paint.get(name)
	while Paint.cache[name] == false do task.wait() end; if Paint.cache[name] then return Paint.cache[name] end
	Paint.cache[name] = false; while drawing do task.wait() end; drawing = true; local ok, r = pcall(D[name] or function() error("no texture called " .. tostring(name)) end); drawing = false; Paint.cache[name] = if ok then r else nil; if not ok then error(r, 0) end; return r
end
return Paint
