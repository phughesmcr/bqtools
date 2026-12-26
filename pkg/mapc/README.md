# mapc

Turns the brushes of a map into a level: the trees that an engine asks what is where, and the surfaces that it draws. [bqbsp](../../apps/bqbsp/README.md) is the command around it. It never touches a file. You bring the map, as [mapfile](../mapfile/README.md) reads it, and put in the pictures of the textures.

```text
let compiled = mapc.compile(map, .Quake)               // or .Hexen2, .HalfLife, .Quake2. Uses every core, so it needs `std.tasks.Tasks`
compiled.warnings[0].line                              // what's odd in the map, and where

let world = compiled.parts[0]                          // then the doors, lifts and so on
world.seen.find(bsp.point(0.0, 0.0, 24.0)).contents    // `bsp.EMPTY`, `bsp.SOLID`, `bsp.WATER` ...
world.clips[0].find(bsp.point(0.0, 0.0, 24.0))         // solid where a player can't be

mapc.leave_out(mut map, [.Any], .Quake)                // before that: takes out all detail, and what's outside of a `region`
mapc.slips_in(map, .Quake)                             // what's odd about its entities, such as no place to begin

mapc.compile(map, .Quake, mapc.Options { most_texels: 0 }) // cuts no surface, for engines that can do with large ones

compiled.leak                                          // the way out, if the level has a hole
compiled.portals(.Clear)                               // where one can see from room to room, for `vis`

let made = compiled.level(map)                         // made.level is a `bsp.Level`, still without light
made.textures                                          // the names of the pictures that it needs, in order
made.wishes                                            // what is asked of the light, for each of its `tex_infos`
mapc.stuck_in(map, made.level)                         // the starts where a player would be in a wall
```

## What a brush is

The texture of its sides says what a brush is. The first side whose texture says anything decides, but one `{...` is enough to make a solid brush a fence. [Half-Life and Quake II](#the-four-games) differ.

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

Where brushes overlap, solid comes first, then sky, lava, slime and water. Brushes of these classes join the world:

| Class | |
|---|---|
| `func_group` | As if they were the world's own |
| `func_detail`, `func_detail_wall` | Detail: they don't divide the level into places |
| `func_detail_fence` | Detail, and fences whatever their texture is |
| `func_detail_illusionary` | Detail that nothing collides with. Liquids stay liquids |
| `func_illusionary_visblocker` | Nothing collides with them, and what's behind them needn't be drawn: fog, or a waterfall |

Any other entity with brushes is a part of its own, in which liquids and sky are solid. With an `origin` brush, it can turn around the middle of that brush.

Some keys change what an entity's brushes do, or those of the world:

| Key | |
|---|---|
| `_mirrorinside` | Liquids of the world and the brushes of a `func_illusionary_visblocker` are seen from the inside too. With `1`, so are fences, what nothing collides with and all that moves, and with `0` nothing is |
| `_noclipfaces` | With `1`, fences that touch keep the sides between them |
| `_chop_order` | Where two brushes overlap, the one with the higher number is seen. It's 0 without this key |
| `_chop` | With `0`, the same as `_chop_order` with `1` |
| `_hulls` | Which trees the brushes are in, as bits: 1 for what's seen, 2 for the first one to collide with, 4 for the second and so on. With `0` they are in all |
| `_litwater`, `_splitturb` | With `1`, liquids have light, and with `0` they have none, whatever the rest of the level does |

`leave_out` leaves some brushes out, for a level that's still being built:

| | |
|---|---|
| `_omitbrushes` | A key: with `1`, the entity's brushes aren't there |
| `region` | A texture: of the whole map, only what's in the box of a brush with it on all sides is there. Walls close it, and whatever sticks into it stays whole |
| `antiregion` | A texture: the box of such a brush is solid, and what was wholly in it isn't there. There can be many |
| The kinds of detail | Those that the caller names: all of it, or a `func_detail_wall`, `func_detail_fence` or `func_detail_illusionary` |

What an editor notes for itself, under keys such as `_tb_layer`, isn't in the level.

A `misc_external_map` stands for the brushes of another map. The caller reads that map and puts them in: `placement_of` says where they go, by the entity's keys, and `put` gives each brush as it is there.

A bad brush doesn't stop the work. One without an inside, or that never ends, is left out, with a warning that has its line.

## The four games

The levels of Hexen II, Half-Life and Quake II are made in the same way as Quake's, but for these:

- **Things have other sizes.** Quake has two trees to collide with, Half-Life three, and Hexen II five. In Hexen II the last two are as its mission pack has them, for boxes of 16 and of 56 units, and not as in the first release.
- **Half-Life** starts the name of a liquid with `!`, and its water can flow: `!cur_90` pushes to the north. `null` is a side that isn't drawn.
- **Quake II** doesn't look at names. Each side has numbers that say what fills the brush, how it looks and how brightly it shines. If the map leaves them out, the texture's own file has them, and the caller puts them in.

In Quake II, anything collides with the brushes themselves, so a level has all of them, and each leaf knows which ones reach into it. For that, each brush goes down the finished tree, and is cut in two wherever a node divides it:

```text
          A                            leaf   brushes
   +------+-----------+
   |  1   |     2     |                 1     box
   |   +--+--+        |                 2     box, lamp
   |   | box |  lamp  |
   |   +--+--+   o    |
   +------+-----------+
```

A `func_areaportal` is a door between two areas. Its brush has to fill a doorway, so that it touches one area on each side. Otherwise there's a warning with its line. The entity stays in the level, with its number as `style`.

Some engines collide with the brushes in the other games too, if the level has an extra table of them. `brush_list` makes it.

## A tree

A brush is the space behind all of its sides. To find out what is at a point, an engine would have to go through all brushes. A tree answers with a few questions. This is a corner of a room from above, with two walls. `A` and `B` are the planes of their sides:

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

The tree starts with all of space, chooses one of the planes in it, and does the same for what's on each side. A piece of space that no side of a brush goes through any more is a leaf.

- **It always comes to an end.** Once space is divided along a plane, that plane is never asked about again: what lies on it is known by its number, not by a distance that was rounded.
- **Detail comes last.** Space is divided along the walls of the level first. All that detail divides is then under one node, and counts as one place for `vis`.
- **Many cores work on one tree**, and it's the same on any number of them.
- **The choice of planes** decides how large the tree gets. The best plane cuts few walls, and has about as many on one side as on the other.

## What is outside

Nobody sees a level from outside, but the tree has the space there too. So once the tree is done, what can be reached from outside becomes solid:

```text
   . . . . . . . . . . . . .          ##########################
   . . . . . . . . . . . . .          ##########################
   . . ################# . .          ##########################
   . . #       #       # . .          #######       #       ####
   . . #   L           # . .   --\    #######               ####
   . . #       #       # . .   --/    #######       #       ####
   . . ################# . .          ##########################
   . . . . . . . . . . . . .          ##########################

   Water runs in from the corner,     Then all that got wet
   and doesn't reach the light.       counts as solid.
```

If the outside reaches a thing in the level, such as a light or a player, the level has a hole. Then there's a warning with that thing's line, `leak` has the way there, and the outside stays.

- **Detail doesn't keep the outside out**, and nor does water. Sky does.
- **A gap has to be wider than 0.2 units** to be a hole, since editors round the corners of brushes that are turned. id's compiler for Quake II and ericw-tools have the same limit.
- **A thing at `0 0 0`** doesn't count, nor does a light with `_surface`, nor a thing with `_nofill` `1`.

## The second tree

Now it's known which sides of brushes something can come to. The tree is made again, and this time space is only divided along those:

```text
   first                              second

   +----+-----------+----+
   |    |           |    |            ##########################
   +----#############----+            #######+-------+---+######
   |    #       #   #    |            #######|       #   |######
   |    #           #    |            #######|       |   |######
   |    #       #   #    |            #######|       #   |######
   +----#############----+            #######+-------+---+######
   |    |           |    |            ##########################
   +----+-----------+----+
```

In LibreQuake's 54 maps this halves the nodes of what's seen, and leaves a quarter of those to collide with.

## What can be seen through

`portals` finds the places where one leaf touches the next, and one can see from one to the other. [vis](../vis/README.md) needs only those.

```text
   +---------+---+---------+
   |         #   #         |
   |    1    | 2 |    3    |        Two rooms and a doorway: three leaves,
   |         | . |         |        and the two portals between them.
   |         #   #         |
   +---------+---+---------+
```

All leaves under a node that only detail divides are one cluster, with no portals inside. With `.Opaque` there are no portals between water and air.

## What there is to draw

A side of a brush is drawn where it has open space before it and its own brush behind it. The tree has cut these surfaces up, so they are put together again:

```text
   openings            merged              divided             sewn

   +---+-----+--+      +-----------+      +-----+-----+      +-----+-----+
   |   |     |  |      |           |      |     |     |      |     |     |
   |   +-----+--+      |           |      |     |     |      |     |     |
   |   |  |     |      |     +-----+      |     +-----+      |     +-----+
   |   |  |     |      |     |     |      |     |     |      o     |     |
   +---+--+-----+      +-----+-----+      +-----+-----+      +--o--+-----+

   Where a side can    Fewest pieces      No piece is         Corners of others
   be seen             without a dent     over 256 texels     (o) join the edge
```

- **Divided.** Quake keeps the light of a surface in a table of 17 by 17 samples, 16 texels apart, so a piece may have 256 texels. `Options` can ask for another size. Liquids aren't cut, as they have no light, unless `Options` ask for some.
- **Sewn.** If a corner of one surface is in the middle of another's edge, single pixels of the background can shine through. So the edge gets that corner too.

Where two sides are at the same place, the one that's later in the map is drawn. A texture so small that a side would need more than 4,096 pieces has no light, and there's a warning.

## The level

`level` makes the tables. If one is too large for Quake's own format, [bsp](../bsp/README.md) can write the level as BSP2. These are all 54 maps of LibreQuake added up, next to ericw-tools 2.0.0-alpha11:

| | `mapc` | ericw-tools |
|---|---|---|
| Surfaces | 428,973 | 532,969 |
| Corners | 530,287 | 570,744 |
| Edges | 990,855 | 1,171,168 |
| Planes | 170,951 | 178,714 |
| Nodes | 218,802 | 294,491 |
| Leaves | 137,226 | 182,723 |
| Clip nodes | 297,986 | 745,274 |
| Ways that a texture lies | 98,957 | 91,393 |
| Time for all of them | 4.2 s | 119 s |
| The slowest, `lq_e2m5` | 0.45 s | 13.6 s |

The times are those of [bqbsp](../../apps/bqbsp/README.md) and ericw's `qbsp` on all 12 cores of an M4 Pro. ericw-tools for macOS is made for Intel processors, so the computer has to translate it, and one made for this computer would be faster.

Keys such as `_phong`, `_minlight` or `_shadow` on a `func_detail` ask something of its light. The entity is gone from the level, so `wishes` has them, for [light](../light/README.md#models).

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

Ramps get extra planes, or a player would be stopped in the air next to a sharp edge. Liquids aren't in these trees, as in Quake's own levels. Parts of a tree that are the same are only kept once, as engines allow few of these nodes.

## Differences

What a mod or a player can notice is as in other compilers, but for these. Most are about ericw-tools 2.0.0-alpha11:

- **Closed rooms stay open in the trees to collide with.** ericw-tools fills those with no thing's middle in them, so a monster that's a few units too high can be stuck. This costs a tenth of these nodes.
- **Nothing is drawn inside of solid.** Up to 8% of the area that ericw-tools draws is behind walls.
- **Walls behind a fence are drawn**, also if the fence is part of the world. ericw-tools leaves those out.
- **A crack is measured across.** In id's compiler for Quake II and in ericw-tools, a crack can count as a hole if a cut gave it one more corner.
- **`skip` hides one side of a liquid in Quake II**, and that's all. Elsewhere the liquid goes on past that side, up to the next wall. On the first side of a brush of water it leaves it water, where ericw-tools makes it a wall.
- **The box of a model that turns** holds it whichever way it's turned, if its class starts with `rotate_`. In ericw-tools the corners can stick out and go missing.
- **An `origin` brush in a `func_detail`** gives a warning, and is left out. ericw-tools moves the detail to the middle of the level.
- **A `misc_external_map` that can't have its brushes** is left out with a warning, where ericw-tools stops. A scale below zero makes a mirror image.
- **A `region` closes a level**, and the brushes of doors outside of it are gone too. **An `antiregion` is solid**, so what it cuts off is closed. In ericw-tools, both can leave holes.
- **Liquids have no light** unless `Options` ask for it, as engines that don't know it show them as bright as before.
- **In Quake II**, clips don't divide a level, so it has fewer leaves. Bevels have the texture of the nearest side: id's engine reads outside of its table for a side without one.
