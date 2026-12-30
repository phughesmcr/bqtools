# particles

The sparks, blood, smoke and splashes of a level of Quake, and how they move. It says where each one is by now, and which colour it has. [render](../render/README.md) draws them.

```text
let dust = particles.Particles.new(seed)
dust.explode(place)                                // a rocket goes off
dust.advance(seconds)                              // time passes, and some of them go
dust.each { one => shown.push(render.Particle { place: one.place, colour: one.colour, strength: one.strength }) }
```

A particle also has a `tail`, the way back to where it was a moment ago, and its `vigour`, which goes down to 0 before it's gone. A renderer that draws soft particles can use both.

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

The numbers and the colours are Quake's. There can be 8192 at once, four times as many as in FTEQW, so that several explosions at a time look whole. When there's no room, no more come.

`Particles.for_hexen(seed)` is for Hexen II, whose particles have ways to move of their own, and 256 more colours, which you see through. `burst` takes the number by which a program names a way. There are also `rain`, `snow`, `shake` for an earthquake's dust, `pull_in` for a vortex, and `darken`.

## Differences

- **The number of frames a second changes nothing.** A particle keeps how it started, and its age says where it is. Quake and FTEQW move it a little in every frame, so a spark flies further on a slow computer.
- **The same seed gives the same particles.**
- **Smoke and the parts of an explosion live until their last colour has faded.** FTEQW keeps them for 2 and 5 seconds, though nobody sees them by then.
- **A particle can fade before it's gone.** `vigour` says how much of it is left. In Quake they are there in full until they vanish.
- **Hexen II's snow keeps its size, falls straight, and is gone when it's down.** In the original its flakes sway, some are larger, and they lie on the floor for a moment.
