# particles

The sparks, blood, smoke and splashes of a level of Quake, and how they move. It draws nothing: it says where each one is by now, and which colour it has. [render](../render/README.md) draws them.

```text
let dust = particles.Particles.new(seed)
dust.explode(place)                                // a rocket goes off
dust.advance(seconds)                              // time passes, and some of them go
dust.each { place, colour, strength => specks.push(render.Speck { place, colour, strength }) }
```

| File | |
|---|---|
| [particles.blood](particles.blood) | All of them, and the clock |
| [particle.blood](particle.blood) | How one moves and changes its colour |
| [bursts.blood](bursts.blood) | Those that come all at once: hits, explosions, splashes, teleporters |
| [trails.blood](trails.blood) | Those that a rocket, a gib or a spell leaves behind |
| [hexen.blood](hexen.blood) | Those of Hexen II: how they move, their rain and snow, and what its spells leave |

It knows nothing of a server. These are the calls for what one sends:

| | |
|---|---|
| `svc_particle` | `spray(origin, direction, colour, count)`. A count of 255 means `explode`. |
| A hit by a nail or a shot | `spray`, without a direction: colour 0, 10 for a nail and 20 for a super nail or a shot |
| A hit by a wizard or a knight | `spray`, without a direction: colour 20 and 30 of them, or 226 and 20 |
| `TE_EXPLOSION`, `TE_EXPLOSION2` | `explode`, `explode_in` |
| `TE_TAREXPLOSION`, `TE_LAVASPLASH`, `TE_TELEPORT` | `explode_tar`, `splash_lava`, `teleport` |
| Rain, snow, and a program's own particles all over a box | `shower` |
| `EF_BRIGHTFIELD` | `shell`, in every frame |
| Something that flies | `trail`, with what `models.Model.trail` says |

The numbers and the colours are Quake's. There can be 8192 at once, four times as many as in FTEQW, so that a few explosions at a time all look whole. When there's no room, no more come.

`Particles.for_hexen(seed)` is for Hexen II, whose particles have ways to move of their own, and 256 more colours, which you see through. A program names a way by its number, and `burst` takes that. There are also `rain`, `snow`, `shake` for an earthquake's dust, `pull_in` for a vortex, and `darken`.

## Differences

- **A particle keeps how it started, and its age says where it is.** Quake and FTEQW move each one a little in every frame, so a spark flies further on a slow computer. Here it flies the same way at any number of frames a second, and time can go by in one step or in many. To compare, a test moves them in 20000 small steps.
- **The same seed gives the same particles**, so a picture of them can be made again.
- **Smoke lives until its last colour has faded**, and so do the parts of an explosion. FTEQW says 2 and 5 seconds for them, but they are gone long before.
- **Hexen II's snow keeps its size and falls straight**, and is gone when it's down. In the original its flakes sway, some are larger, and they lie on the floor for a moment.
