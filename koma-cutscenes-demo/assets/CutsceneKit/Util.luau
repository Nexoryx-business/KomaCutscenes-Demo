--!nocheck
-- Easing, time windows and repeatable noise. Everything is a pure function of its inputs, so any moment of a cutscene can be shown again.
local U = {}
local clamp, floor = math.clamp, math.floor
function U.lerp(a: any, b: any, u: number): any return a + (b - a) * u end
function U.inv(t: number, a: number, b: number): number return clamp((t - a) / (b - a), 0, 1) end
function U.smooth(u: number): number u = clamp(u, 0, 1) return u * u * (3 - 2 * u) end
function U.smoother(u: number): number u = clamp(u, 0, 1) return u * u * u * (u * (u * 6 - 15) + 10) end
function U.outCubic(u: number): number u = clamp(u, 0, 1) return 1 - (1 - u) ^ 3 end
function U.outQuint(u: number): number u = clamp(u, 0, 1) return 1 - (1 - u) ^ 5 end
function U.outExpo(u: number): number u = clamp(u, 0, 1) return u >= 1 and 1 or 1 - 2 ^ (-10 * u) end
function U.inCubic(u: number): number u = clamp(u, 0, 1) return u ^ 3 end
function U.inExpo(u: number): number u = clamp(u, 0, 1) return u <= 0 and 0 or 2 ^ (10 * u - 10) end
function U.outBack(u: number): number u = clamp(u, 0, 1) local v = u - 1 return 1 + 2.7 * v ^ 3 + 1.7 * v ^ 2 end
-- smooth 0..1 between the times a and b
function U.ramp(t: number, a: number, b: number): number return U.smooth((t - a) / (b - a)) end
-- 0 outside a..b, fades in over fi seconds and out over fo seconds
function U.win(t: number, a: number, b: number, fi: number, fo: number): number
	if t <= a or t >= b then return 0 end
	return U.smooth(math.min(if fi > 0 then (t - a) / fi else 1, if fo > 0 then (b - t) / fo else 1, 1))
end
-- starts at 1 at time a and halves every "half" seconds
function U.decay(t: number, a: number, half: number): number return if t < a then 0 else 2 ^ (-(t - a) / half) end
-- slowed time: rows = { { from, to, speed }, ... }, speed .06 = almost still. Returns the function that turns the time of the show into the time of a figure:
-- local his = U.slow({ { 6, 6.4, .06 } }); actor:play(motion, his(t)). Times in the motion after the stop are his own time: his(6.4) and not 6.4
function U.slow(rows: { { number } }): (number) -> number
	return function(t) local out = t; for _, r in rows do if t > r[1] then out -= (math.min(t, r[2]) - r[1]) * (1 - r[3]) end end; return out end
end
-- 0..1, the same for the same numbers
function U.hash(a: number, b: number?, c: number?): number
	local s = math.sin(a * 127.1 + (b or 0) * 311.7 + (c or 0) * 74.7) * 43758.5453
	return s - floor(s)
end
function U.shash(a: number, b: number?, c: number?): number return U.hash(a, b, c) * 2 - 1 end
-- smooth noise -1..1
function U.noise(x: number, seed: number?): number return clamp(math.noise(x, (seed or 0) * 7.31 + 0.5, 0.37) * 2, -1, 1) end
-- drawn animation: hold every picture for 1/rate seconds
function U.step(t: number, rate: number): number return floor(t * rate + 1e-4) end
-- value from rows { time, v1, v2, ... }, smooth between rows, never overshoots
function U.keys(rows: { { number } }, t: number): ...number
	local n = #rows
	if t <= rows[1][1] then return table.unpack(rows[1], 2) end
	if t >= rows[n][1] then return table.unpack(rows[n], 2) end
	local i = 1; while rows[i + 1][1] < t do i += 1 end
	local a, b = rows[i], rows[i + 1]; local u = U.smooth((t - a[1]) / (b[1] - a[1])); local out = {}
	for k = 2, #a do out[k - 1] = a[k] + (b[k] - a[k]) * u end
	return table.unpack(out)
end
-- Neon meshes do not show the colour you give them: 31 of 255 looks black, 128 looks nearly white (measured in Studio 0.751).
-- U.neon turns the colour you want to SEE into the one to give. A channel at 255 also glows, everything below stays flat.
local SEE = { 0, 3, 7, 14, 24, 40, 59, 82, 108, 134, 159, 181, 200, 215, 226, 235, 241, 247, 253, 255 }
local GIVE = { 0, 32, 40, 48, 56, 64, 72, 80, 88, 96, 104, 112, 120, 128, 136, 144, 152, 160, 168, 255 }
local function channel(x: number): number
	x = clamp(x, 0, 1) * 255; local i = 1; while i < #SEE - 1 and SEE[i + 1] < x do i += 1 end
	return (GIVE[i] + (GIVE[i + 1] - GIVE[i]) * clamp((x - SEE[i]) / (SEE[i + 1] - SEE[i]), 0, 1)) / 255
end
function U.neon(c: Color3): Color3
	local r, g, b = channel(c.R), channel(c.G), channel(c.B)
	if c.R > .985 and c.G > c.B and c.G > .5 and c.G < .87 then r = channel(.985) end -- plain gold stays flat: with only red at 255 it would get a red halo. Nearly white gold (FFF1C4) may glow
	return Color3.new(r, g, b)
end
-- the tint that makes a mesh of the main colour "mean" look as bright as "c" says, without shifting its hue (plain darkening turns gold into red)
function U.tint(c: Color3, mean: Color3): Color3
	local top = math.max(mean.R, mean.G, mean.B)
	local function g(x: number, m: number): number if x >= 1 then return 1 end; if x <= .004 then return 0 end; m = math.max(m, .06); return clamp(channel(x * m) / channel(m), 0, 1) end
	local function f(x: number, m: number): number return math.min(g(x, m), g(x, top) * 1.08) end -- not too much, or the nearly white corners turn green
	return Color3.new(f(c.R, mean.R), f(c.G, mean.G), f(c.B, mean.B))
end
function U.dim(c: Color3, b: number): Color3 return Color3.new(c.R * b, c.G * b, c.B * b) end
-- runs fn(1), fn(2) ... fn(n) side by side, waits for all, returns the results. Making a mesh waits about three frames: 40 at once take hardly longer than one
function U.all(n: number, fn: (number) -> any): { any }
	local left, out, problem = n, {}, nil
	for i = 1, n do task.spawn(function() local ok, r = xpcall(fn, debug.traceback, i); if ok then out[i] = r else problem = problem or r end; left -= 1 end) end
	while left > 0 do task.wait() end; if problem then error(problem, 0) end; return out
end
-- repeatable direction on a sphere
function U.unit(seed: number): Vector3
	local z, a = U.shash(seed, 1), U.hash(seed, 2) * math.pi * 2; local r = math.sqrt(math.max(0, 1 - z * z))
	return Vector3.new(r * math.cos(a), z, r * math.sin(a))
end
return U
