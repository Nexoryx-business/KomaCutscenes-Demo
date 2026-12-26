# Effects

One effect is never one layer. Something with a hard outline in the middle (mesh), light, sparks, smoke, dark ink, pieces, and a trace that stays. Different starts, sizes and speeds.

## The explosion

```lua
self.blast = Blast.new(ctx, stage, { at = A.hit, pos = V(0, 16, 44), view = V(1, -4, -60), size = .42, main = P.main, second = P.second, hot = P.hot, floor = 0, charge = 1.6 })
self.blast:update(t)   -- every frame, from the start of the scene
```

- `view` points from the explosion to the camera of that moment. The star opens towards it.
- `size`: 1 = blades of 150 studs, .4 = as big as a house, .15 to .2 = around a person. The camera stands at least 90 x size studs away.
- `charge`: seconds in which it gathers. The last tenth of a second is dark on purpose. `late = 0` leaves out the small explosions afterwards, `debris` is the number of pieces.
- To it belong: a shake (`{ A.hit, 1.1, .16 }`), a flash of 2 to 3 frames in `T.Screen` (`flash = U.decay(t, A.hit, .03) * .8`, 0 before), and somebody who is thrown by it.

**Make it yours.** Change what is in the middle, what flies away and what stays. A few ways: pieces of the thing that broke (`Fx.pieces` with your own mesh in `looks`), a wall of glass or ice behind it (`S.shatter`), a crack that runs over the ground to the person (`S.crack`), the sky that changes its colour with it, everything that falls back a second later.

## The finished effects

Look at `effects/preview.jpg` first: every effect with its name.

`self.hit = Fx.library(stage, ctx.library.spark_burst, { hue = P.main, bright = 3 })`, then every frame `self.hit:burst(t, at, cframe, scale)` for something that happens once, or `self.hit:stream(t, from, to, cframe, amount, scale)` for something that runs.

| Name | Studs | Use |
|---|---|---|
| `flash_big` | 40 | the hot frame of the hit |
| `flash_small` | 9 | a glint on a small hit |
| `blast_core` | 50 | body of an explosion |
| `blast_shock` | 60 | rings racing out |
| `blast_smoke` | 50 | dark smoke with black ink in it |
| `ground_burst` | 60 | dust, chips and cracks on a floor |
| `spark_burst` | 14 | sharp sparks from an edge or a fist |
| `embers` | 40 | runs: glowing pixels that rise |
| `charge_in` | 12 | runs: energy pulled into one point |
| `crackle` | 6 | runs: small electric arcs |
| `speed_lines` `warp` `glitch` | 70+, 9, 8 | speed, bent space, broken picture |
| `shock_flash` `star_flash` `white_impact` `spiked_hit` | 12, 50, 45, 32 | hits |
| `shard_explosion` `nebula_burst` `sun_burst` `firework` | 53, 14, 9, 70 | bursts |
| `slash_curve` `slash_dark` `slash_long` `thin_cut` `spin_wave` | 15, 25, 24, 25, 70 | cuts and swings |
| `arc_ball` `blade_sphere` `molten_orb` `gold_clash` | 28, 62, 40, 31 | something round full of power |
| `burning_cracks` `lava_floor` `fire_rings` `fire_tornado` | 20, 23, 60, 70 | ground and fire |
| `lightning_strike` `light_needle` `star_fountain` `rage` | 26, 24, 9, 36 | strike, beam, sparkle, anger around a person |

Too big, too small, or you want to change one or build your own: `effects/NOTES.md` first, then only `effects/notes/<name>.md` of the effect you need.

The sizes are rough: freeze the effect once and set `scale`. The second half still has the colours of its makers, so give it your `hue`. Two or three effects in one moment are enough.

`hue` turns all colours to yours; black, white and brightness stay. Give two effects of the same moment two different colours if they belong to two different things.

## Layers of the kit

`Fx.stack(stage, { { "smoke", big = 12, color = { P.main, P.deep } }, { "ink", at = .05, color = black }, { "spark", n = 40, color = { P.hot, P.second } } })` plays with the same `burst` and `stream`. Kinds: `smoke ink fire dust spark ember glint hit ring arc glow line mote warp`. All options stand above the function in `Fx.luau`.

## Colours and contrast

- Every colour has an owner and is only used for it. Then the viewer understands without thinking who did what.
- White is for the hottest point only. If everything is white, nothing is bright.
- Put dark things into the light: black smoke in front of the flash, black blades between glowing ones, the person as a black shape.
- The picture turns around only in the big hit. A calm scene stays calm, that is what makes the hit big.

## Looks cheap if

round soft balls of light, one colour for everything, the same burst three times, particles without a mesh, everything starting in the same frame, everything ending in the same frame.
