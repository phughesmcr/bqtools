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

## Effects of a mod

A `Cloud` plays what a file of a mod describes: see [effects](../effects/README.md). Its particles have pictures.

```text
let cloud = particles.Cloud.new(book, seed)
cloud.set_off(effect, particles.Call.at(place, velocity, 1.0), around)   // a program calls an effect
cloud.advance(seconds, around)                                           // time passes
cloud.follow(effect, mut wake, place, seconds, around)                   // a thing with an effect goes on
cloud.each(eye) { sprite => … }                                          // four corners, a cell of the book, a colour
cloud.each_light { lamp => … }
cloud.take_marks { mark => … }                                           // what has come on walls since the last time
```

`around` says where walls and water are: whoever has a level implements `Surroundings` for it. `light_place(place, around)` says where the light of an explosion there is best: 2 units off a wall that it's right on, as that would stay dark otherwise. The lights of a `Cloud` that go along with nothing are there already. Each particle looks ahead in steps of a twentieth of a second of its own age, and only if its effect makes a difference between walls, water and air. So this doesn't depend on the frames either, and costs the same however many there are.

A thing that flies or burns has a `Wake`. It counts how far and how long the thing has gone, and the particles for each unit and each second are always the same ones.

Particles can set off effects themselves: where they meet a wall, now and then, or all along their way. All of that belongs to a particle's own age too.

There can be 8192 of these at once too, besides the others.

## Differences

- **The number of frames a second changes nothing.** A particle keeps how it started, and its age says where it is. Quake and FTEQW move it a little in every frame, so a spark flies further on a slow computer.
- **The same seed gives the same particles.**
- **Smoke and the parts of an explosion live until their last colour has faded.** FTEQW keeps them for 2 and 5 seconds, though nobody sees them by then.
- **A mod's effects do the same at any speed.** DarkPlaces moves them in every frame, and has more of them come from a thing on a faster computer.
- **Of an effect with a third of a particle, one comes in three calls on average.** DarkPlaces has it come in every third. An effect from FTEQW's files brings a whole one each time, as it does there.
- **What lies on the floor stays there or slides.** In DarkPlaces it hops a little in every frame.
- **A particle can fade before it's gone.** `vigour` says how much of it is left. In Quake they are there in full until they vanish.
- **Hexen II's snow keeps its size, falls straight, and is gone when it's down.** In the original its flakes sway, some are larger, and they lie on the floor for a moment.
