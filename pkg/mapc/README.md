# mapc

Turns the brushes of a map into a level: the trees that an engine asks what is where, and the surfaces that it draws. [bqbsp](../../apps/bqbsp/README.md) is the command around it. It never touches a file. You bring the map, as [mapfile](../mapfile/README.md) reads it, and put in the pictures of the textures.

```text
let compiled = mapc.compile(map, .Quake)               // or .Hexen2, .HalfLife, .Quake2. Uses every core, so it needs `std.tasks.Tasks`
compiled.warnings[0].line                              // what's odd in the map, and where

let world = compiled.parts[0]                          // then the doors, lifts and so on
world.seen.find(vec.point(0.0, 0.0, 24.0)).contents    // `bsp.EMPTY`, `bsp.SOLID`, `bsp.WATER` ...
world.clips[0].find(vec.point(0.0, 0.0, 24.0))         // solid where a player can't be

mapc.leave_out(mut map, [.Any], .Quake)                // before that: takes out all detail, and what's outside of a `region`
mapc.slips_in(map, .Quake)                             // what's odd about its entities, such as no place to begin

mapc.compile(map, .Quake, mapc.Options { max_texels: 0 }) // cuts no surface, for engines that can do with large ones

compiled.leak                                          // the way out, if the level has a hole
compiled.portals(.Clear)                               // where one can see from room to room, for `vis`

let made = compiled.level(map)                         // made.level is a `bsp.Level`, still without light
let owners = compiled.owners()                         // the number of each model's entity in the map: owners[3] is that of `*3`
made.textures                                          // the names of the pictures that it needs, in order
made.extended_tex_infos                                // what is asked of the light, for each of its `tex_infos`
mapc.stuck_in(map, made.level)                         // the starts where a player would be in a wall
```

[What a brush becomes](../../docs/mapping/brushes.md) lists the textures, classes and keys that count.

`leave_out` takes out what a mapper doesn't want for now: brushes with `_omitbrushes`, what's outside of a `region` or inside of an `antiregion`, and the kinds of detail that the caller names. A `misc_external_map` stands for the brushes of another map. The caller reads that map and puts them in: `placement_of` says where they go, by the entity's keys, and `put` gives each brush as it is there.

## The four games

The levels of Hexen II, Half-Life and Quake II are made in the same way as Quake's, but for these:

- **Things have other sizes.** Quake has two trees to collide with, Half-Life three, and Hexen II five. In Hexen II the last two are as its mission pack has them, for boxes of 16 and of 56 units, and not as in the first release.
- **What a brush is** depends on other names in Half-Life, and on numbers in Quake II. If a map leaves those out, the texture's own file has them, and the caller puts them in.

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

A `func_areaportal` is a door between two areas. The entity stays in the level, with its number as `style`.

Some engines collide with the brushes in the other games too, if the level has an extra lump of them. `brush_list` makes it.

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

`level` makes the lumps. If one is too large for Quake's own format, [bsp](../bsp/README.md) can write the level as BSP2. These are 55 maps of [LibreQuake](https://github.com/lavenderdotpet/LibreQuake) 0.09 added up, next to ericw-tools 2.0.0-alpha11:

| | `mapc` | ericw-tools |
|---|---|---|
| Surfaces | 427,675 | 536,451 |
| Corners | 527,385 | 574,815 |
| Edges | 986,489 | 1,178,868 |
| Planes | 171,423 | 179,254 |
| Nodes | 219,117 | 298,225 |
| Leaves | 137,228 | 184,606 |
| Clip nodes | 298,503 | 751,626 |
| Ways that a texture lies | 93,015 | 92,019 |
| Time for all of them | 4.4 s | 64 s |
| The slowest, `lq_e2m5` | 0.43 s | 7.6 s |

They're those in `dm` and `e0` to `e4` of its `lq1/maps/src`, with `start`, `start_e0` and `lq_end`, without their textures. The times are those of [bqbsp](../../apps/bqbsp/README.md) and ericw's `qbsp` on all 12 cores of an M4 Pro, on 27 December 2026. Each is the better of two. We built ericw-tools from its source for this computer. The one to download for macOS is made for Intel processors, and the computer has to translate it: it took 118 s.

Keys such as `_phong`, `_minlight` or `_shadow` on a `func_detail` ask something of its light. The entity is gone from the level, so `made.extended_tex_infos` has that, for [light](../../docs/mapping/surfaces.md#doors-details-and-the-world).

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
