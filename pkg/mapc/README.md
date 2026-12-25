# mapc

Works out what the brushes of a map are, on the way to turning them into a level. A brush is the space behind all of its sides. This never touches a file. You bring the map, as [mapfile](../mapfile/README.md) reads it.

```text
let warnings: Vec<mapc.Warning> = []
let parts = mapc.parts_of(map, mut warnings)    // the world, then the doors, lifts and so on
parts[0].solids[0].kind                         // solid, water, sky ...
warnings[0].line                                // what's odd in the map, and where
```

| File | |
|---|---|
| [kind.blood](kind.blood) | What the names of textures say about a brush |
| [plane.blood](plane.blood) | Gives planes numbers, so that equal ones are the same |
| [polygon.blood](polygon.blood) | Flat shapes and boxes |
| [solid.blood](solid.blood) | The shape of a brush, and what can be wrong with it |
| [part.blood](part.blood) | Which brushes are the world, and which are things in it |

## What a brush is

The first of its sides whose texture says anything decides.

| Texture | |
|---|---|
| `sky...` | Sky |
| `*lava...`, `*slime...`, any other `*...` | Lava, slime, water |
| `clip` | Stops players and monsters, and can't be seen |
| `hint` | Fills nothing. Space is divided along its sides, except those with `hintskip` or `skip` |
| `origin` | Left out so far |
| `skip` | Says nothing. A brush with only this is solid |
| anything else | Solid |

Where brushes overlap, solid comes first, then sky, lava, slime and water. Brushes of `func_group` and `func_detail` join the world, and so do those of `func_detail_wall` and `func_detail_fence`. Those of `func_detail_illusionary` do too, and nothing collides with them. Whatever else has brushes is a part of its own, in which liquids and sky are solid.

No brush stops a map from being compiled. One without an inside, or that never ends, is left out, and so is a side whose three points are on one line. A brush whose sides disagree counts as what the first says, as in ericw-tools. Each of these gives a warning with its line. There is one difference: in ericw-tools `skip` counts as solid, so there a brush of water whose first side is `skip` is a wall.
