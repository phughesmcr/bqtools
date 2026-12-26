# bqvis

`bqvis` works out which parts of a level can be seen from which, on every core, and writes that into the level. Without it, a game draws and sends everything, which is slow in a large level. It works for Quake, Hexen II, Half-Life and Quake II, and takes the place of the `vis` tools of id and of ericw-tools. [vis](../../pkg/vis/README.md) says how it works and what it does differently.

From the root of the repository:

```bash
blood build bqvis.main
./bqvis e1m1.bsp
```

| Command | What it does |
|---|---|
| `bqvis LEVEL` | Works out what can be seen from where, and puts it into the level |
| `bqvis LEVEL -o OUT` | Writes it somewhere else. `LEVEL` can be `PAK:MEMBER` |
| `bqvis check LEVEL` | Looks for mistakes in what a level says already, whichever tool made it |

| Option | |
|---|---|
| `--portals FILE` | The `.prt` file with the openings between the level's leaves. Without this, it's the one beside the level that has the same name |
| `--opaque-liquids` | Takes water, slime and lava for walls. This is for levels without a `.prt` file |
| `--fast` | Works it out roughly, in seconds, which is enough while you're still building. Nothing is hidden by mistake, but there's more to draw |
| `--sight-distance UNITS` | Hides what's farther away. That's for levels whose fog hides it anyway, since otherwise there's a hole in the distance. With 0 there's no end |
| `--memory GB` | How much memory it may take: 4 GB by default |
| `--silent SOUND` | `water`, `sky` or `lava`: seeing it doesn't mean hearing it. It can be repeated |
| `--only-sounds` | Keeps what the level says can be seen, and only works out again what can be heard |

The options of ericw's `vis` work too, [as far as there's need for them](../bqbsp/README.md#old-profiles-and-scripts): `-fast`, `-visdist`, `-phsonly` and `-noambient`.

If there's no `.prt` file, the openings come from the level itself. That doesn't work for a level with fences or other textures that have holes, whose names start with `{`. Water is clear then. The games' own levels were mostly made with opaque water, and `--opaque-liquids` keeps it that way, with less to draw.

A level with a hole has a `.pts` file with the way to the hole, and no `.prt` file. `bqvis` leaves it as it is, with exit status 1, and engines draw everything until the hole is closed.

You can stop with Ctrl-C at any time and still have the old level. Every five minutes `bqvis` writes what it has found so far into a file beside the level, whose name ends in `.bqvis`. The same command goes on from there. If you can't wait for that, give `--fast`: that takes what the file has, and is rough only about the rest. Work that takes long says how far it is:

```text
bqvis: 5120 of 25272 ways through openings, 6 s
```

The level also learns where water and sky can be heard, which is wherever they can be seen. Brushes with the key `_noambient` are silent: the `.texinfo.json` file beside the level says which those are. Quake II's levels learn instead from where to where any sound can be heard.

## Checking a level

`check` draws straight lines through a level at random. If one gets from one leaf to another, the level has to say that they see each other. If it doesn't, players there see a hole in the world, or a monster that appears out of nothing. It works for a level from any tool, and needs no `.prt` file.

It found some in levels that were sold: in 11 of the 17 levels of Dissolution of Eternity, and in 1 of the 18 of Scourge of Armagon. There were none in the 38 of Quake itself. With your own copy of the game:

```text
$ ./bqvis check rogue/pak0.pak:maps/r1m2.bsp
leaf 1167 doesn't see leaf 1175, but the line from '-1331 1832 25' to '1501 2508 609' goes through both
leaf 1163 doesn't see leaf 1175, but the line from '-1331 1832 25' to '1501 2508 609' goes through both
leaf 1159 doesn't see leaf 1175, but the line from '-1349 1820 21' to '2427 3091 815' goes through both
leaf 1122 doesn't see leaf 1104, but the line from '-223 1730 66' to '1441 1714 417' goes through both
leaf 1104 doesn't see leaf 1122, but the line from '-223 1730 66' to '1441 1714 417' goes through both
bqvis: rogue/pak0.pak:maps/r1m2.bsp: places that the level hides from each other: 5, with 200000 lines
```

It ends with exit status 1 if it found something. It counts every pair of leaves once, and lists the first ten. To look for more, `--lines 20000000` draws more lines, and `--seed 2` others. Lines stop at water, slime and lava, since many levels were made to show nothing through them. `--clear-liquids` lets them through. Use it for Hexen II's own levels, which have clear water.

A level can also hide things on purpose, with ericw-tools' `func_illusionary_visblocker`. The level doesn't say where one is, so `check` takes what it hides for mistakes.

`bqvis` can mend such a level:

```bash
./bqvis rogue/pak0.pak:maps/r1m2.bsp --opaque-liquids -o rogue/maps/r1m2.bsp
```
