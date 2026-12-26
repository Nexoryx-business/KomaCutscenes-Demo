--!nocheck
-- One scene. build() makes everything once behind the black screen, update() places everything for the time t and nothing else, so that any moment can be frozen.
local Kit = game:GetService("ReplicatedStorage"):WaitForChild("CutsceneKit")
local U, Fx, Actor, Motion, Acts, S, Blast = require(Kit.Util), require(Kit.Fx), require(Kit.Actor), require(Kit.Motion), require(Kit.Acts), require(Kit.Shapes), require(Kit.Blast)
local T = require(script.Parent.Parent.Timeline); local A, P = T.At, T.Pal; local V, CF = Vector3.new, CFrame.new
local Scene = { From = 0, To = T.Length }   -- a second module for the same place: add At = "1_First"

function Scene:build(ctx, stage)
	-- the ready explosion:         self.blast = Blast.new(ctx, stage, { at = A.hit, pos = V(0, 14, 40), view = V(0, -4, -50), size = .4, main = P.main, second = P.second, hot = P.hot, floor = 0, charge = 1.4 })
	-- layers of a finished effect: self.hit = Fx.library(stage, ctx.library.spark_burst, { hue = P.main, bright = 3 })
	-- shapes made in code:         self.rock = stage:mesh(S.rock(6, { seed = 2, color = P.deep }), "Rock")
	self.hero = Actor.new(stage, { skin = P.figure }); self.key = stage:light(P.hot, 26) -- his own light, or he disappears in the dark
	self.move = Motion.new({ from = 0, to = T.Length, start = "stand", keys = {}, add = { Acts.breathe() } })
end
function Scene:update(ctx, t, dt)
	self.hero:play(self.move, t); self.key:set(self.move:chest(t) + V(7, 5, -9), 2.2)
end
return Scene
