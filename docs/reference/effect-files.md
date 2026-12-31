[All pages](../README.md) / Reference

# Effect files

What `effectinfo.txt` can say, and what bqplay takes of it. The format is DarkPlaces'. [Change an explosion while you play](../modding/effects.md) is the way in, and [horde's file](../../examples/horde/effectinfo.txt) a whole one to copy.

```text
// Two kinds of particles that come together.
effect my_spark
countabsolute 30
type spark
picture streak
color 0xFFF0C0 0xFF7A18
velocityjitter 300 300 300

effect my_spark
countabsolute 1
type static
picture flare
size 40 40
alpha 256 256 1200
```

A line `effect NAME` starts a kind of particle, and each line after it says one thing about it. Several with the same name come together. The order of the lines after `effect` makes no difference, and `//` starts a remark.

- **Sizes and distances** are in Quake's units, and a player is 56 of them high. The size of a particle goes from its middle to its edge.
- **Two numbers** are the least and the most, and chance decides between them.
- **Three numbers** are x, y and z. z is up.
- **Colours** are written as `0xRRGGBB`.

**A word in bold is our own.** DarkPlaces and FTEQW don't know it, name it in the console and read on. An effect for all engines needs a `tex` and a sheet of pictures, and can have a `picture` besides, after the `tex`, for bqplay.

## Where an effect shows

| Name | |
|---|---|
| `TE_EXPLOSION`, `TE_GUNSHOT`, `TE_SPIKE`, `TE_SUPERSPIKE`, `TE_TELEPORT`, `TE_BLOOD`, `TE_LAVASPLASH`, `TE_TAREXPLOSION`, `TE_WIZSPIKE`, `TE_KNIGHTSPIKE` | In place of Quake's own. The game's code needs no change |
| `TR_ROCKET`, `TR_GRENADE`, `TR_BLOOD`, `TR_SLIGHTBLOOD`, `TR_WIZSPIKE`, `TR_KNIGHTSPIKE`, `TR_VORESPIKE` | Behind what flies |
| Any other | Where the game's code asks for it, with [`particleeffectnum` and `pointparticles`](../modding/effects.md#5-a-name-of-your-own) |

If a file has only `TE_EXPLOSION`, all the others stay as they are. An explosion or a rocket whose effect has no light keeps Quake's.

`maps/NAME_effectinfo.txt` counts for one level only, besides the other.

## How many

| Word | |
|---|---|
| `countabsolute N` | So many at each call |
| `count N` | So many for each one that the call asks for. `pointparticles` says how many that is |
| `trailspacing N` | Behind something that flies: one after so many units |

## What it looks like

| Word | |
|---|---|
| **`picture NAME`** | One of [our own pictures](#pictures), without a file |
| `tex FIRST END` | One of the pictures in the game's sheet, from `FIRST` to before `END` |
| `type KIND` | How it stands and shines: see [below](#kinds) |
| `blend alpha`, `add` or `invmod` | It covers what's behind it, adds light to it, or takes light away. A type sets this too, so write it after that |
| `orientation billboard`, `spark`, `oriented` or `beam` | It faces the player, is drawn out along its way, lies flat, or goes from one place to another |
| `color A B` | A colour between these two |
| `size MIN MAX` | |
| `sizeincrease N` | It grows by so much a second |
| `stretchfactor N` | So many times as long. That is for sparks above all |
| `alpha MIN MAX FADE` | 256 is solid, and it loses `FADE` a second. At 0 it's gone, so `alpha 256 256 512` is there for half a second |
| `time MIN MAX` | It lives for so many seconds at most, even if it hasn't faded by then |
| `rotate MIN MAX SPINMIN SPINMAX` | How far it's turned, and by how much more after each second, in degrees |
| **`lit`** | It's as bright as the place where it is, as smoke should be. Without this it's as bright in the dark |
| **`soft`** | It gets narrower beside a wall, so that this doesn't cut it off in a straight line. That's for a few large ones, such as smoke, as it takes more time to work out |
| **`wait MIN MAX`** | It comes so many seconds after the call |
| **`later PART COLOUR ALPHA SIZE`** | By this part of its life, from 0 to 1, it has this colour, and so many times the solidity and the size that it would have. There can be several |

## How it moves

| Word | |
|---|---|
| `originoffset X Y Z` | It starts so far from where the effect is |
| `relativeoriginoffset F R U` | The same, but forwards, to the right and up as the effect goes |
| `originjitter X Y Z` | And up to so much further, by chance |
| `velocityoffset X Y Z` | Its speed, in units a second |
| `relativevelocityoffset F R U` | The same, as the effect goes |
| `velocityjitter X Y Z` | And up to so much more, by chance |
| `velocitymultiplier N` | It takes along so much of the velocity that the call gives |
| `gravity N` | 1 falls as a player does, 0 not at all, and below 0 it rises |
| `airfriction N` | It loses this part of its speed in a second. Below 0 it gets faster |
| `liquidfriction N` | The same under water |
| `bounce N` | At a wall: 0 goes through, below 0 ends there, 1 slides on along it, and 2 comes back at full speed |
| `underwater`, `notunderwater` | It only comes there |

## Light and marks

| Word | |
|---|---|
| `lightradius N` | A light that reaches so far |
| `lightradiusfade N` | It shrinks by so much a second |
| `lighttime N` | It's there for so many seconds at most |
| `lightcolor R G B` | 1 is bright, and more is brighter |
| `type decal` | A mark on the nearest wall that isn't further than the first number of `originjitter`. The player says how many marks stay, and for how long, with `cl_decals_max` and `cl_decals_time` |
| **`stainpicture NAME`** | The particle leaves a mark where it meets a wall, with one of our pictures. It needs a `bounce` that isn't 0 |
| `staintex FIRST END` | The same with pictures of the sheet |
| `stainsize MIN MAX`, `stainalpha MIN MAX`, `staincolor A B` | How large and how strong the mark is. `0x808080` leaves it the colour of the particle, darker makes it darker |
| `stainless` | It leaves none. That's for `type blood`, which does by itself |

## Kinds

| `type` | |
|---|---|
| `alphastatic` | It covers what's behind it: smoke, dust, drops |
| `static` | It adds light: fire, glints |
| `spark` | A line along its way, which adds light |
| `decal` | A mark on a wall |
| `blood` | It takes light away, falls, and leaves a stain. Its colour is what it takes: `0x00FFFF` is red |
| `beam` | A line from one place to another |
| `snow`, `rain` | They end in water, and snow sways |
| `bubble` | It ends where the water does |
| `smoke`, `entityparticle`, `raindecal` | The same as `static`, as `alphastatic`, and flat |

## Pictures

| **`picture`** | |
|---|---|
| `smoke` | A round cloud, white, for `color` to dye |
| `fire` | A ball of fire in colours of its own. It shines, so it also glows into what's around it |
| `flare` | A soft light |
| `spot` | A soft dot |
| `streak` | A line that is thin at both ends, for sparks |
| `drop` | A drop in the air |
| `scorch`, `hole`, `splash` | What burns, bullets and blood leave on a wall |

Those of a game are on one sheet, `particles/particlefont.tga` or `.png`, of 8 by 8 pictures, counted in rows from 0 at the upper left. A list `particles/particlefont.txt` can say where each one is instead: its number, then left, top, right and bottom, from 0 to 1.

## Mistakes

A line that makes no sense is left out, and the console names it with its file and number. While [the effects are live](../modding/effects.md), it shows in the corner, and the effects stay as they were until it's gone.

A word in place of a number counts as 0, as in DarkPlaces, and nothing says so: `count forty` shows no particles.

`lightcorona`, `lightcubemapnum` and `forcenearest` are read, and show nothing. With `lightshadow 0`, a light casts no shadows. It still stops at walls.

bqplay also reads FTEQW's `particles/NAME.cfg`. [effects](../../pkg/effects/README.md#differences) says what's left out of those.
