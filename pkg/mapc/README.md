# mapc

Turns the brushes of a map into the trees of a level. A brush is the space behind all of its sides, and an engine can't work with that: it would have to go through all of them to find out what is at one point. A tree answers with a few questions. This never touches a file. You bring the map, as [mapfile](../mapfile/README.md) reads it.

```text
let compiled = mapc.compile(map)                       // uses every core, so it needs `std.tasks.Tasks`
compiled.warnings[0].line                              // what's odd in the map, and where

let world = compiled.parts[0]                          // then the doors, lifts and so on
world.seen.find(bsp.point(0.0, 0.0, 24.0)).contents    // `bsp.EMPTY`, `bsp.SOLID`, `bsp.WATER` ...
world.player.find(bsp.point(0.0, 0.0, 24.0))           // solid where a player can't be
```

It stops there so far. The openings between the leaves, the surfaces and the level itself are still to come.

| File | |
|---|---|
| [kind.blood](kind.blood) | What the names of textures say about a brush |
| [plane.blood](plane.blood) | Gives planes numbers, so that equal ones are the same |
| [polygon.blood](polygon.blood) | Flat shapes and boxes |
| [solid.blood](solid.blood) | The shape of a brush, and what can be wrong with it |
| [part.blood](part.blood) | Which brushes are the world, and which are things in it |
| [volume.blood](volume.blood) | The brushes for each tree, grown for the boxes that collide with them |
| [tree.blood](tree.blood) | A tree, and how to ask it |
| [build.blood](build.blood) | Makes a tree |
| [cell.blood](cell.blood) | The pieces that space is divided into |
| [filling.blood](filling.blood) | What fills a piece, where brushes overlap |
| [choice.blood](choice.blood) | Chooses the plane to divide space along |
| [branch.blood](branch.blood) | Parts of a tree, and how they come together |
| [share.blood](share.blood) | Finds parts of a tree that are the same |
| [compile.blood](compile.blood) | Takes a map through all of this |
| [testing/](testing/random_tests.blood) | Maps made up at random, and [the long way to find out what is at a point](testing/slow_tests.blood) |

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

No brush stops a map from being compiled. One without an inside, or that never ends, is left out, and so is a side whose three points are on one line. A brush whose sides disagree counts as what the first says, as in ericw-tools. Each of these gives a warning with its line.
## A tree

This is a corner of a room from above, with two walls. `A` and `B` are the planes of their sides, and the tree next to it takes at most two questions for any point:

```text
                                            A
          1                               /   \
                                     above     below
  ------------------+------- A          /       \
  ##################|                  1         B
  ##################|                          /   \
  ######## 3 #######|    2                 right    left
  ##################|                        /       \
  ##################|                       2         3
                    B                     empty     solid
```

It starts with all of space, chooses one of the planes in it, and does the same for what's on each side. A piece of space is done when no side of a brush goes through it any more. Then it's a leaf.

- **A brush is there as long as none of its sides says otherwise.** Each cell knows the brushes in it, and of each only the sides that still go through the cell. If the cell is all in front of one side, the brush is gone. If no side is left, the brush fills the cell.
- **It always comes to an end.** Once space is divided along a plane, nobody asks again where that plane is: whatever lies on it is settled by its number, and not by comparing distances that are rounded. Each step uses up a plane, so no map is too hard for it, however thin its brushes are.
- **Detail comes last.** Space is divided along the walls of the level first, and along lamps and trims only when nothing else is left. All that detail divides is then under one node, and can count as one place for whoever works out what can be seen from where.
- **Many cores work on one tree.** The two sides of a plane have nothing to do with each other, so two tasks can make them at the same time, and share out their halves again. Only a cell with fewer than 256 brushes is done by one. That number doesn't depend on the computer, and the halves are put together in a fixed order, so the tree is always the same.
- **Any choice of planes is right, but some give a much smaller tree.** Cutting through a brush means having it twice. So the plane that wins is the one that cuts few brushes and has about as many on one side as on the other.

## Trees to collide with

An engine moves a player as a point. For that, the level has a second tree in which every brush has grown by as much as a player reaches from that point, and a third for big monsters:

```text
  . . . . . . . . . . .
  .                   .
  .   #############   .
  .   ## a brush ##   .     The middle of a player can't come
  .   #############   .     inside of the dots.
  .                   .
  . . . . . . . . . . .
```

For a box along the axes that's easy. A ramp also needs planes that it doesn't have as sides, where the edges of the player's box slide along its own edges. Without them a player would be stopped in the air next to a sharp edge.

Liquids aren't in these trees, as in Quake's own levels.

Engines allow few of these nodes, and many parts of such a tree are the same. So once it's done, a look at all of its nodes finds those that ask the same question and lead to the same places, and keeps one of each. A third to a half of them go. For the largest map tried, shib5 with 32,725 brushes, that takes 0.03 s for 1.2 million nodes. The trees themselves took up to 33 s with one task for each, and take 4 to 12 s now, on a computer with 12 cores and a load of 40.

## Differences

What a mod or a player can notice is as in other compilers. These are different:

- **Clip nodes are shared.** The compilers of id and ericw write every node of these trees by itself. Engines only follow the numbers from one node to the next, so they can't tell.
- **`skip` on the first side of a brush of water** leaves it water. In ericw-tools that makes it a wall.

## How it's tested

The tests make up maps at random, with brushes that are turned, cut, thinner than a unit or on the same planes as others. Then they ask all trees about points near corners and anywhere else, and compare that with an answer that knows nothing of trees: it goes through all brushes, and finds out whether a box touches one by looking for a direction in which they are apart.
