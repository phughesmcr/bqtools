# Forge

Draws and voices [horde](../horde/README.md), so that it can be played without Quake. A small program writes every texture, model and sound of it, each from a rule or a table of numbers. Nothing is taken from another game.

[make.sh](../horde/make.sh) runs it as a part of making the game. To see only what comes out of it, from the repository's root:

```bash
blood run forge.main -- art
```

Now `art/textures` has PNGs, `art/progs` models and `art/sound` sounds. Change a number, and run `make.sh` again.

| File | What's in it |
|---|---|
| [textures.blood](textures.blood) | For each texture, a function that says which colour a pixel has |
| [colours.blood](colours.blood) | Colours, and the noise that stone, rust and clouds are made of |
| [bodies.blood](bodies.blood) | The boxes of every monster, weapon and thing, and how they're held in each kind of animation |
| [shapes.blood](shapes.blood) | How a box moves with its limb, and how all of it gets into a `.mdl` |
| [sounds.blood](sounds.blood) | For each sound, two pitches, how long it takes, and how much of it is noise |

To use your own instead, put them into the folder `horde` that `make.sh` made: any `.mdl` or `.wav` with the same name will do. For textures, [bqpack](../../docs/reference/bqpack.md) makes a WAD of a folder of PNGs.
