# mapfile

Reads the `.map` files that editors of Quake's levels write, such as TrenchBroom, and writes them. It takes the text and gives the entities, their brushes, and the line that each is on.

```text
let map = mapfile.Map.from_bytes(text)?     // fails with a line and what's wrong there
map.entities[0].keys.get("wad")             // the first entity is the world
map.entities[0].brushes[0].sides[0].texture
map.to_bytes(.Quake)                        // the text of it again
map.convert(.Valve, sizes)                  // the same map with its textures in another format
```

A brush is the space behind all of its sides. Here is the start of one, a floor, in Valve's format:

```text
{
"classname" "worldspawn"
{
( 0 0 0 ) ( 0 1 0 ) ( 1 0 0 ) brick [ 1 0 0 16 ] [ 0 -1 0 0 ] 0 1 1
└───────── points ──────────┘ name  └─ across ─┘ └── down ──┘ │ └─┴ scale
```

The three points lie on the side's plane, clockwise as seen from outside. The numbers in square brackets are the directions in which the texture's columns and rows go, and how many texels it's moved along each. Quake's own format has `16 0` there instead, and leaves the directions to the compiler. The number before the scale is an angle, which only Quake's own format needs.

| File | |
|---|---|
| [map.blood](map.blood) | The map, its entities and their brushes |
| [side.blood](side.blood) | One side: its points, and how its texture lies on it |
| [lie.blood](lie.blood) | Where each texel lies, whichever way a side says it |
| [convert.blood](convert.blood) | Puts a map into another format |
| [layers.blood](layers.blood) | Leaves out what TrenchBroom's layers say isn't for the level |
| [write.blood](write.blood) | Writes a map |
| [reader.blood](reader.blood) | Words, numbers and strings, and what's wrong with a map |

It gives the numbers as they are written, and doesn't say whether a brush makes sense. Only text that isn't a map is refused.

Strings are read as in a level, so `\"` is a quote and `\n` ends a line. A path in Windows' style can have those by accident: `C:\textures\new.wad` comes out with a tab and a line's end in it, and whoever opens the file has to turn them back.

If somebody forgets a closing quote, the string goes on over the end of its line, up to the next quote. `torn` has the line of the first such string in an entity.

It reads Quake's own format and Valve's, version 220. The sides of Quake II's maps have three more numbers after the scale, which say what fills the brush, how the side looks and how brightly it shines: `surface` has them. In the format of Quake III's newer editors, with `brushDef`, a texture lies by its own size. `sized` works out the directions once you know that. Curved patches are refused, since none of these games has any.

TrenchBroom writes the game into a comment at the top, and `game_named` finds it there. For one that isn't among these four, such as a mod with a name of its own, `strange_game` has the name, and the format in the next line can still say that it's like Quake II. `to_bytes` writes that comment too. Each side goes out in the format that it has, and a number has as many digits as it takes to read the same one again. Quake II's three numbers only go into a map for that game.

`convert` puts all sides into one format: `.Standard`, `.Valve` or `.Primitives`. Its answer is the lines of the sides whose textures can't lie there as they did. That only happens in Quake's own format, whose rows and columns always have a right angle between them, as seen along the axis that the side faces most.

## Differences

- **QuArK's comments are only comments.** That editor could write `//TX1` or `//TX2` behind a side, for a texture that's slanted. ericw-tools reads them. Here such a side has the angle and the scale that stand before them.
- **A slanted texture gets the nearest angle and scale.** In shib5, the largest map that this was tried with, 8,037 sides have one, which moves the texture on 8,383 of the level's 209,111 faces. ericw-tools 2.0.0-alpha11 moves it on 110,236 of them.

## How it's tested

A test makes up sides at random in each format, converts them to the others, and compares the texels at three points of each. Six maps from ericw-tools and from mods were converted to all three formats, and each made a level with the same textures in the same places as the first map, but for the sides that `convert` names.
