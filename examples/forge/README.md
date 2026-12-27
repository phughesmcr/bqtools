# Forge

Draws, casts and voices [horde](../horde/README.md), so that it can be played without Quake. A small program writes every texture, model and sound of it, each from a rule. Nothing is taken from another game.

[make.sh](../horde/make.sh) runs it as a part of making the game. To see only what comes out of it, from the repository's root:

```bash
blood run forge.main -- examples/forge/castings art
```

With `light` at the end it leaves out what a web page can do without: the skins inside the models, half the fineness of the guns' reliefs, and the relief and gloss of each skin after the first.

| In `art` | What it is |
|---|---|
| `wad` | The textures as the engine of 1996 has them, for [bqpack](../../docs/reference/bqpack.md) to make a WAD of |
| `textures` | The same twice as fine, with pictures of their relief, their gloss and what glows, for engines of today |
| `gfx/env` | The evening sky, as six pictures |
| `progs` | Models, and finer skins for what is cast, with their relief, their gloss and what glows |
| `sound` | Sounds |

Change a rule, and run `make.sh` again.

## How a wall is made

A rule such as `brick` gets a place on the wall and answers with a `Clay`: which material is there, how light it is, and how far it stands out. All else follows from the last. Edges are worn, dirt lies in the joints, and the relief is the slope from one pixel to the next. The colours come from [a few ramps](ramps.blood) picked out of Quake's palette, so everything looks as if it belonged together, and the first engine shows the same as ours.

## How a body is made

Its parts are cast in [Blender](https://www.blender.org) by [cast.py](castings/cast.py), which makes each one twice: coarse for the game, and fine with round edges and rivets. What light and wear do to the fine one goes into one picture, and which way it faces into another. The shapes are in [automata.py](castings/automata.py), [founder.py](castings/founder.py) and [guns.py](castings/guns.py), and [part.py](castings/part.py) has what they are made with. What comes out is in `castings` too, so making the game takes no Blender. To cast one again after a change:

```bash
blender --background --factory-startup --python examples/forge/castings/cast.py -- examples/forge/castings stoker
```

The rest is done here. Forge paints that picture with the ramps, mirrors the limbs, and moves them by rule: a foot stays where it has come down, and the leg bends so that it can.

| File | What's in it |
|---|---|
| [main.blood](main.blood) | Everything in turn. Start here |
| [ramps.blood](ramps.blood) | The colours of all that's made, but for the sky |
| [textures.blood](textures.blood) | Which textures there are |
| [masonry.blood](masonry.blood), [ironwork.blood](ironwork.blood) | The rules for brick and stone, and for metal |
| [letters.blood](letters.blood) | The letters on the sign |
| [noise.blood](noise.blood) | Chance that is the same each time, for grain, stains and clouds |
| [painting.blood](painting.blood) | From a rule to pictures |
| [png.blood](png.blood) | Small files for them, as few have more than 256 colours |
| [sky.blood](sky.blood), [colours.blood](colours.blood) | The evening over the foundry, in any colours that there are |
| [castings.blood](castings.blood) | Reads what `cast.py` made |
| [skins.blood](skins.blood) | Paints it, with rust, soot and wear where they belong |
| [skeleton.blood](skeleton.blood) | How parts hold on to each other, and how they fall |
| [automata.blood](automata.blood) | The automata, put together from their parts |
| [postures.blood](postures.blood) | How each of them stands, walks, strikes and falls apart |
| [founder.blood](founder.blood) | The player |
| [guns.blood](guns.blood) | The guns, what they shoot, and what lies about |
| [bodies.blood](bodies.blood) | The list of all models |
| [mdl.blood](mdl.blood) | The file of a model |
| [sounds.blood](sounds.blood) | Every sound, as a few layers: tones that slide, noise, and metal that rings |

To use your own instead, put them into the folder `horde` that `make.sh` made: any `.mdl` or `.wav` with the same name will do.
