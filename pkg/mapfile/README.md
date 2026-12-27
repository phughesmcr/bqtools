# mapfile

Reads and writes the `.map` files of Quake's level editors, such as TrenchBroom. It takes the text and gives the entities, their brushes, and the line that each is on.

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

The three points lie on the side's plane, clockwise as seen from outside. The numbers in square brackets are the directions of the texture's columns and rows, and how many texels it's moved along each. Quake's own format has `16 0` there, and leaves the directions to the compiler. The number before the scale is an angle, which only Quake's own format needs.

It reads these formats:

- Quake's own, and Valve's, version 220.
- Quake II's, with three more numbers after the scale: what fills the brush, how the side looks and how brightly it shines. They are in `surface`, and are only written into a map for that game.
- `brushDef`, of Quake III's newer editors. There a texture lies by its own size, so `sized` works out the directions once you know that. Curved patches are refused.

`game_named` gives the game that TrenchBroom writes into a comment at the top, and `strange_game` a name that isn't one of the four games. `to_bytes` writes that comment too, each side in the format that it has, and each number with as many digits as it takes to read the same one again.

`convert` puts all sides into one format: `.Standard`, `.Valve` or `.Primitives`. It returns the lines of the sides whose textures can't lie there as they did. That only happens in Quake's own format, where rows and columns always have a right angle between them.

`Map` and its parts will also get the places in the text that they were read from. Code that lists all fields of one has to change then, so make them with the package's functions where there is one, such as `from_bytes`.

Only text that isn't a map is refused. Nothing says whether a brush makes sense. Two things to look out for:

- Strings are read as in a level, so `\"` is a quote and `\n` ends a line. `C:\textures\new.wad` comes out with a tab and a line's end in it, and the program that opens the file has to turn them back.
- A string without a closing quote goes on up to the next quote. `torn` has the line of the first such string in an entity.

## Differences

- **QuArK's comments are only comments.** That editor could write `//TX1` or `//TX2` behind a side, for a slanted texture, and ericw-tools reads them. Here such a side has the angle and the scale that stand before them.
- **A slanted texture gets the nearest angle and scale** in Quake's own format. In shib5 that moves the texture on 8,383 of 209,111 faces. ericw-tools 2.0.0-alpha11 moves it on 110,236.
