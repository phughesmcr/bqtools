# decompile

Turns a finished level back into a map that an editor can open and a compiler can make a level of again, for Quake, Hexen II, Half-Life and Quake II. It takes the level as [bsp](../bsp/README.md) has it, and gives a map as [mapfile](../mapfile/README.md) writes it. It touches no file. [bqlevel](../../docs/reference/bqlevel.md#back-to-a-map) is a command around it.

```text
let made = decompile.decompile(level)?      // fails if the level's tree or its entities are damaged
made.source                                 // whether the level still had its brushes
made.map.to_bytes(level.game)               // the text of a `.map` file
```

It works on every core, so it needs `std.tasks.Tasks`.

## Where the brushes come from

A level for Quake II has all its brushes. For the other games, `bqbsp --brush-list` and ericw-tools' `-wrbrushes` put them into the block `BRUSHLIST`. Then the map has the brushes that the level was made of, in the same order, but for those that filled nothing.

Other levels have only their tree. It cuts space into leaves without dents, and each solid or liquid leaf becomes a brush. So one wall comes back as many: Quake's e1m1 has 1,767. Where a leaf shows two textures on one side, it's cut once more along the edge between them.

The faces say which texture a side has, and how it lies there. A side that nobody sees gets `skip`, or `*waterskip` and the like for liquids.

The brushes of a thing that turns go where they are in the game, and get one more, with the texture `origin`, that marks the point it turns about.

## What is lost

- Walls of clip brushes that nobody sees, unless the level has a brush list. A model that is nothing else, such as some triggers, becomes one clip brush as large as it is.
- What was detail, and which brushes were a group.
- What can be seen but not touched, unless it's a model of its own.
- Models that several things share. Each gets brushes of its own.
- Keys that only a compiler reads, if it took them out.

A level made of the map isn't byte for byte the old one, but looks and plays the same. Rooms that nobody can get to and nothing is in are filled.

The author of a level has the rights to it, also to a map that comes out of it.

## Differences

From `bsputil --decompile` of ericw-tools:

- **The first texture of a brush decides what fills it**, as in a compiler. A wall with a side that looks like a teleporter stays a wall here, and doesn't become water.
- **Three corners on whole numbers stand for a slanted side**, if they lie on the same plane. Otherwise the points have all their digits.
- **There are no switches**: it takes the brushes if the level has them, and the leaves if not. ericw-tools can also leave out the textures, or take the trees for players.
