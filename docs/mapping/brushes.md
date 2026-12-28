[All pages](../README.md) / Mapping

# What a brush becomes

What textures, classes and keys do to a brush when [bqbsp](../reference/bqbsp.md) makes a level of a map.

The texture of its sides says what a brush is. The first side whose texture says anything decides, but one `{...` is enough to make a solid brush a fence. [Half-Life and Quake II](#in-other-games) differ.

| Texture | |
|---|---|
| `sky...` | Sky |
| `*lava...`, `*slime...`, any other `*...` | Lava, slime, water |
| `clip` | Stops players and monsters, and can't be seen |
| `hint` | Fills nothing. Space is divided along its sides, except those with `hintskip` or `skip` |
| `origin` | Fills nothing. Its middle is the point that a thing turns around |
| `skip` | Says nothing. A brush with only this is solid |
| `{...` | A fence: solid, and one sees through the holes in its picture |
| anything else | Solid |

Where brushes overlap, solid comes first, then sky, lava, slime and water.

## Classes that join the world

Brushes of these become a part of the world:

| Class | |
|---|---|
| `func_group` | As if they were the world's own |
| `func_detail`, `func_detail_wall` | Detail: they don't divide the level into places |
| `func_detail_fence` | Detail, and solid brushes are fences whatever their texture is |
| `func_detail_illusionary` | Detail that nothing collides with. Liquids stay liquids |
| `func_illusionary_visblocker` | Nothing collides with them, and what's behind them needn't be drawn: fog, or a waterfall |

Any other entity with brushes is a part of its own, in which liquids and sky are solid, but not in Quake II. With an `origin` brush, it can turn around the middle of that brush.

## Keys

These change what an entity's brushes do, or those of the world:

| Key | |
|---|---|
| `_mirrorinside` | Liquids of the world and the brushes of a `func_illusionary_visblocker` are seen from the inside too. With `1`, so are fences, what nothing collides with and all that moves, and with `0` nothing is |
| `_noclipfaces` | With `1`, fences that touch keep the sides between them |
| `_chop_order` | Where two brushes overlap, the one with the higher number is seen. It's 0 without this key |
| `_chop` | With `0`, the same as `_chop_order` with `1` |
| `_hulls` | Which trees the brushes are in, as bits: 1 for what's seen, 2 for the first one to collide with, 4 for the second and so on. With `0` they are in all |
| `_litwater`, `_splitturb` | With `1`, liquids have light, and with `0` they have none, whatever the rest of the level does |

What an editor notes for itself, under keys such as `_tb_layer`, isn't in the level. Keys such as `_phong` or `_minlight` are [for the light](surfaces.md).

## Mistakes

A bad brush doesn't stop the work. One without an inside, or that never ends, is left out, with a warning that has its line.

## In other games

- **Half-Life** starts the name of a liquid with `!`, and its water can flow: `!cur_90` pushes to the north. `null` is a side that isn't drawn.
- **Quake II** doesn't look at names. Each side has numbers that say what fills the brush, how it looks and how brightly it shines. If the map leaves them out, [the texture's own file](textures.md#quake-iis-textures) has them.
- **A `func_areaportal`** in Quake II is a door between two areas. Its brush has to fill a doorway, so that it touches one area on each side. Otherwise there's a warning with its line.
- **Hexen II** is as Quake here.

## Texts in a map

`\n` starts a new line, and between two `\b` the letters are red: `"message" "press the \bred\b button"`. Half-Life's letters have no other colour, so there it stays as it is. If a closing quote is missing, the text goes on over the end of its line, and there's a warning with that line.

## Go on

- [Work on a large map](large-maps.md): leave parts out, or bring in brushes from another map
- [Textures for a map](textures.md)
- [What bqbsp does differently](../../pkg/mapc/README.md#differences) from ericw-tools
