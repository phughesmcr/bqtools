# decompile

Turns a finished level back into a map that an editor can open and a compiler can make a level of again. It does this for Quake, Hexen II, Half-Life and Quake II. This never touches a file. You bring the level, as [bsp](../bsp/README.md) has it, and get a map, as [mapfile](../mapfile/README.md) writes it.

```text
let made = decompile.decompile(level)?      // fails if the level's tree or its entities are damaged
made.source                                 // whether the level still had its brushes
made.map.to_bytes(level.game)               // the text of a `.map` file
```

It works on every core, so it needs `std.tasks.Tasks`.

| File | |
|---|---|
| [level.blood](level.blood) | The whole map: its entities, and which solids belong to them |
| [tree.blood](tree.blood) | The solids of a model, from its brushes or from its tree |
| [solid.blood](solid.blood) | Solids, and how to cut them |
| [faces.blood](faces.blood) | What one sees on their sides |
| [side.blood](side.blood) | Solids as brushes, with points and textures |
| [names.blood](names.blood) | The textures that say what fills a brush |
| [testing/](testing/round_trip_tests.blood) | Makes levels of maps, maps of those, and levels again, and compares them |

## Where the brushes come from

A level for Quake II has all its brushes. For the other games, some compilers put them into the block `BRUSHLIST`: `bqbsp --brush-list` does, and so does `-wrbrushes` of ericw-tools. Then a map has the same brushes as the one that the level was made of, in the same order, but for those that filled nothing.

Other levels have only their tree. It cuts space into leaves without dents, and each leaf that something fills becomes a brush. One wall is many of them then: Quake's e1m1 comes back as 1,767. Where a leaf shows two textures on one side, it's cut once more along the edge between them.

The faces say which texture a side has, and how it lies there. A side that nobody sees gets `skip`, or `*waterskip` and the like for liquids. The compiler needs to know what fills a brush, and takes it from the first texture that says so. So that side comes first.

A thing that turns has its model around the point that it turns about. Its brushes go where they are in the game, and get one more, with the texture `origin`, that marks the point.

## What is lost

- Walls of clip brushes that nobody sees, unless the level has a brush list. The trees for players have them, but grown by a player's size. A model that is nothing else, such as some triggers, becomes one clip brush as large as it is.
- What was detail, and which brushes were a group.
- What one sees but nothing collides with, unless it's a model of its own. The tree has nothing there but air.
- Models that several things share. Each gets brushes of its own.
- Keys that only a compiler reads, if it took them out.

A level of the map isn't byte for byte the old one, but looks and feels the same. All 38 levels of Quake were made into maps, compiled again with [bqbsp](../../apps/bqbsp/README.md) and compared at random places. Of 617,440 places on the walls of the new levels, 23 had another texture in the old one, or none, or it lay elsewhere there. The other way round, 8,483 of 664,920 places are gone. Those that were looked into are in rooms that no thing is in and that nobody can get to: the compiler fills them, and with a thing in there they stay.

Whoever made the level has the rights to it. A map that comes out of it is still their work.

## Differences

This follows `bsputil --decompile` of ericw-tools.

- **What fills a brush.** It decides what a brush is by its first texture, as a compiler does. A wall with a side that looks like a teleporter stays a wall here, and doesn't become water.
- **Points.** Three corners on whole numbers stand for a slanted side, if they lie on the same plane. Else the points have all their digits.
- **One way for all levels.** There are no switches: brushes if the level has them, and leaves if not. ericw-tools can also leave out the textures, or take the trees for players.
