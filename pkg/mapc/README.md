# mapc

Turns the brushes of a map into a level: the trees that an engine asks what is where, and the surfaces that it draws. A brush is the space behind all of its sides, and an engine can't work with that: it would have to go through all of them to find out what is at one point. A tree answers with a few questions. This never touches a file. You bring the map, as [mapfile](../mapfile/README.md) reads it, and put the pictures of the textures in.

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

[bqbsp](../../apps/bqbsp/README.md) does all this from the command line.

| File | |
|---|---|
| [kind.blood](kind.blood) | What the names of textures say about a brush |
| [quake2.blood](quake2.blood) | What the numbers on its sides say instead, in Quake II |
| [lists.blood](lists.blood) | Joins lists, and finds which things in one belong together |
| [plane.blood](plane.blood) | Gives planes numbers, so that equal ones are the same |
| [polygon.blood](polygon.blood) | Flat shapes and boxes |
| [solid.blood](solid.blood) | The shape of a brush, and what can be wrong with it |
| [part.blood](part.blood) | Which brushes are the world, and which are things in it |
| [origin.blood](origin.blood) | The point that a thing turns around |
| [volume.blood](volume.blood) | The brushes for each tree, grown for the boxes that collide with them |
| [tree.blood](tree.blood) | A tree, and how to ask it |
| [build.blood](build.blood) | Makes a tree |
| [piece.blood](piece.blood) | The brushes in a cell, and what is left of their sides there |
| [cell.blood](cell.blood) | The pieces that space is divided into |
| [filling.blood](filling.blood) | What fills a piece, where brushes overlap |
| [choice.blood](choice.blood) | Chooses the plane to divide space along |
| [branch.blood](branch.blood) | Parts of a tree, and how they come together |
| [share.blood](share.blood) | Finds parts of a tree that are the same |
| [opening.blood](opening.blood) | Where the leaves of a tree touch |
| [outside.blood](outside.blood) | What is outside of the level, and the way there |
| [crack.blood](crack.blood) | Tells cracks from holes |
| [patch.blood](patch.blood) | Which of those places are on the sides of brushes |
| [reached.blood](reached.blood) | Which sides something can come to |
| [prune.blood](prune.blood) | Takes nodes out that nobody needs |
| [portals.blood](portals.blood) | The openings that one can see through |
| [look.blood](look.blood) | How a texture lies on a side |
| [placement.blood](placement.blood) | Puts brushes of another map into this one |
| [surface.blood](surface.blood) | What is seen of the sides of brushes |
| [merge.blood](merge.blood) | Puts surfaces together that the tree has cut apart |
| [divide.blood](divide.blood) | Cuts those that are too large for an engine |
| [corners.blood](corners.blood) | Makes corners at nearly the same place the same one |
| [seams.blood](seams.blood) | Closes the seams between surfaces |
| [bounds.blood](bounds.blood) | The boxes around leaves and nodes |
| [wishes.blood](wishes.blood) | What a brush asks of the light and the sound |
| [level.blood](level.blood) | Puts it all into the tables of a level |
| [entities.blood](entities.blood) | The entities that the level keeps |
| [brushes.blood](brushes.blood) | The brushes as a list, for engines that collide with them |
| [place.blood](place.blood) | The leaves that a brush reaches into |
| [quake2_tables.blood](quake2_tables.blood) | The tables that only Quake II has |
| [area.blood](area.blood) | The areas that its doors close off |
| [leave_out.blood](leave_out.blood) | Takes out what isn't wanted for now |
| [compile.blood](compile.blood) | Takes a map through all of this |
| [slips.blood](slips.blood) | What's wrong with the entities, such as no place to begin or one in a wall, and what they ask for in vain |
| [testing/](testing/random_tests.blood) | Maps made up at random, and [the long way to find out what is at a point](testing/slow_tests.blood) |

## What a brush is

The first of its sides whose texture says anything decides. But one side with `{...` is enough to make a solid brush a fence. [Half-Life and Quake II](#the-four-games) have more to say.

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

Whatever else has brushes is a part of its own, in which liquids and sky are solid. If one of its brushes is an `origin`, its model is written as seen from there, and the entity gets the key `origin`, so a mod can turn it around that point.

Some keys change what an entity's brushes do, or those of the world:

| Key | |
|---|---|
| `_mirrorinside` | Liquids of the world and the brushes of a `func_illusionary_visblocker` are seen from the inside too. With `1`, so are fences, what nothing collides with and all that moves, and with `0` nothing is |
| `_noclipfaces` | With `1`, fences that touch keep the sides between them |
| `_chop_order` | Where two brushes overlap, the one with the higher number is seen. It's 0 without this key |
| `_chop` | With `0`, the same as `_chop_order` with `1` |
| `_hulls` | Which trees the brushes are in, as bits: 1 for what's seen, 2 for the first one to collide with, 4 for the second and so on. With `0` they are in all |
| `_litwater`, `_splitturb` | With `1`, liquids have light, and with `0` they have none, whatever the rest of the level does |

`leave_out` does without some of the brushes, for a level that's still being built:

| | |
|---|---|
| `_omitbrushes` | A key: with `1`, the entity's brushes aren't there |
| `region` | A texture: of the whole map, only what's in the box of a brush with it on all sides is there. Walls close it, and whatever sticks into it stays whole |
| `antiregion` | A texture: the box of such a brush is solid, and what was wholly in it isn't there. There can be many |
| The kinds of detail | Those that the caller names: all of it, or a `func_detail_wall`, `func_detail_fence` or `func_detail_illusionary` |

What an editor notes for itself, under keys such as `_tb_layer`, isn't in the level.

A `misc_external_map` stands for the brushes of another map. Since `mapc` never touches a file, whoever reads that map puts them in first: `placement_of` tells from the entity's keys where they go, and `put` gives each brush as it is there, with its textures.

No brush stops a map from being compiled. One without an inside, or that never ends, is left out, and so is a side whose three points are on one line. A brush whose sides disagree counts as what the first says, as in ericw-tools. Each of these gives a warning with its line.

## The four games

Hexen II, Half-Life and Quake II came from Quake, and their levels are made in the same way. This is where they differ:

- **Things have other sizes.** Quake has two trees to collide with, Half-Life three, and Hexen II five. In Hexen II the last two are as its mission pack has them, for boxes of 16 and of 56 units, and not as in the first release.
- **Half-Life** starts the name of a liquid with `!`, and its water can flow: `!cur_90` pushes to the north. `null` is a side that isn't drawn.
- **Quake II** doesn't look at names. Each side has numbers that say what fills the brush, how it looks and how brightly it shines. If the map leaves them out, the texture's own file has them, and whoever calls this puts them in.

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

Solid space is many leaves then, one for each list of brushes that some of it has. Edges get bevels as in the trees to collide with, so that a box of any size slides around them.

A `func_areaportal` is a door between two areas. While it's closed, the game tells a player nothing of what's behind it. Its brush has to fill a doorway, so that it touches one area on each side. Otherwise there's a warning with its line. The entity stays in the level, with its number as `style`.

An engine for the other games can collide with brushes as well, if the level has them in an extra table: `brush_list` makes that one.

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
- **Any choice of planes is right, but some give a much smaller tree.** Cutting through a wall means having it twice. So the plane that wins is the one that cuts few walls and has about as many on one side as on the other. For that, each cell knows the shape of what is left of every wall in it. A plane is only used where there is some of its wall. With more than 150 planes, those are looked at that are nearest to a few places spread over the cell.

## What is outside

Nobody gets to see a level from outside, but the tree has the space there too. On its way around the level it's cut into thousands of pieces by all the walls that end there. So once the tree is done, it's asked what is inside:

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

From the outermost leaf it goes through every opening to the next one, and stops only at what is solid and at sky. If it comes to a thing in the level, such as a light or a player, the level has a hole. Then there's a warning with the line of that thing, `leak` has the way there through the fewest openings, and the outside stays. If it comes to none, all it went through becomes solid, unless `Options` say that nothing is to be filled. In the tree of what's seen, so does all that can't be reached from any thing in the level: sky that nobody sees, and hollows such as the inside of a crate.

- **Detail doesn't keep the outside out**, as in ericw-tools: a hole that's only closed by a lamp is a hole. Water doesn't either.
- **Sky does, wherever it's written**: also in a `func_detail`, and also if detail sticks into it.
- **A gap has to be wider than 0.2 units** to be a hole. Brushes that are turned don't always meet, since editors round their corners. No player could tell, but water would find every crack. id's compiler for Quake 2 and ericw-tools have the same limit. LibreQuake's `lqdm3` has a crack of 0.19. The space in a crack can go on where the two brushes end, and is as wide as the room there. So whoever comes into a space that thin may only go straight across it.
- **A thing at `0 0 0` says nothing**, because one without a place would be there too. If nothing at all is in the level, nobody can say which side is the inside, and there's a warning. A light with `_surface` stands for others, so its place says nothing either, and nor does that of a thing with `_nofill` `1`.

## The second tree

Now it's known which sides of brushes matter: those with solid on one side and a room on the other. The rest is inside of other brushes, or outside. So the tree is made again, and this time space is divided only along the sides that something can come to:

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

It doesn't find out again what fills a piece. It asks the first tree, which has the outside filled. So both say the same. With 60,000 points in each tree of 63 maps, they differed at one, less than 0.05 units from a wall.

These are the nodes of the world in LibreQuake's 54 maps, all added up:

| | First tree | Second tree |
|---|---|---|
| What's seen | 348,904 | 185,463 |
| Both to collide with | 1,118,526 | 272,039, and 235,362 [once they're shared](#trees-to-collide-with) |

- **Only the part of a side that's reached counts.** A wall can be a hundred times as long as the room that it's seen from. The plane isn't used where the wall goes on behind other brushes. That part is a polygon, since the box around a slanted wall holds much that is nowhere near it.
- **Two walls can be on nearly the same plane.** A tree that's cut along one has nothing left of the other. So the openings on it go to every wall that is within 0.05 units.
- **Some nodes of detail go at the end**: those that have the same on both sides, and no wall on them. All leaves around a lamp can be seen from the same places, so it does no harm to have fewer.

## What can be seen through

`portals` finds the places where one leaf touches the next, and one can see from one to the other. Whoever works out what can be seen from where needs only those.

```text
   +---------+---+---------+
   |         #   #         |
   |    1    | 2 |    3    |        Two rooms and a doorway: three leaves,
   |         | . |         |        and the two portals between them.
   |         #   #         |
   +---------+---+---------+
```

All leaves under a node that only detail divides are one cluster. There are no portals inside of it, so a lamp costs nothing. Such a cluster has no dents, which is what makes the work with it exact. With `.Opaque` there are no portals between water and air.

## What there is to draw

A side of a brush is drawn where it has open space before it and its own brush behind it. The openings between leaves say where that is, but the tree has cut them up:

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

- **Merged.** Pieces of the same side go together again, as long as the whole has no dent. A side of a brush can have parts in several places.
- **Divided.** Quake keeps the light of a surface in a table of 17 by 17 samples, 16 texels apart. Id's compiler cuts after 240 texels. Here a piece may have all 256. Engines don't all work out where a corner is with the same precision, though, and stop with an error if they come to one sample too many. Where that could happen, the cut goes between two samples, with 1/64 of a texel to spare. `Options` can ask for another size than 256, as engines came to have more room. Liquids aren't cut, as they have no light, unless `Options` ask for some: newer engines show it, and others show such a liquid as bright as ever.
- **Sewn.** If a corner of one surface is in the middle of another one's edge, an engine rounds the two differently, and single pixels of the background shine through. So the edge gets that corner too. An engine draws a surface as triangles that all start at its first corner, so the first is one that makes none of them flat. If there's none, the surface is cut in two. None has more than 64 corners.

Where two sides are at the same place, the one that's later in the map is drawn, as in ericw-tools. A liquid's surface is drawn from both sides. A fence stands in open space, so whatever is behind it is drawn as well.

A texture so small that a side would need more than 4,096 pieces, or pieces narrower than a unit, has no light, and there's a warning with its line.

## The level

`level` makes the tables: each plane, corner, edge and way that a texture lies only once. The planes of surfaces come first, since Quake's own format has only 16 bits for those. If a table is still too large for it, [bsp](../bsp/README.md) can write the level as BSP2.

These are all 54 maps of LibreQuake added up, next to ericw-tools 2.0.0-alpha11:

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

The times are those of [bqbsp](../../apps/bqbsp/README.md) and ericw's `qbsp` on all 12 cores of an M4 Pro, one map after the other. ericw-tools for macOS is made for Intel processors, so the computer has to translate it first, and one made for this computer would be faster. The largest map tried, shib5 with 32,725 brushes, took 3.6 s and has 209,111 surfaces.

A large world without any detail is hardest, since nothing says which walls matter most. `shib4` is one. It has 90,480 nodes here and 118,881 with ericw-tools, and 185,025 clip nodes instead of 9,831,229.

Keys such as `_phong`, `_minlight` or `_shadow` on what joins the world ask something of the light on its brushes, and `_noambient` keeps its water or sky from being heard. The entity is gone by then. So surfaces that ask for something else have an entry of their own in the table of ways that a texture lies, and `wishes` says for each entry what that is.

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

Engines allow few of these nodes, and many parts of such a tree are the same. So once it's done, a look at all of its nodes finds those that ask the same question and lead to the same places, and keeps one of each. In LibreQuake's maps an eighth of them go. It took 0.03 s for a tree with 1.2 million nodes.

## Differences

What a mod or a player can notice is as in other compilers. These are different:

- **`skip` hides one side of a liquid in Quake II**, and that's all it does. With ericw-tools and id's compiler the liquid goes on past that side, up to the next wall.
- **Clips don't divide a level for Quake II.** A leaf says that there's a clip if a part of it has one. An engine then asks the brushes, so nobody can walk any less far. But the level has fewer leaves.
- **Bevels have a texture in Quake II**, that of the nearest side. id's engine would read before the start of a table for a side without one.
- **Solid leaves are only solid in Quake II**, also if the brush is a ladder or detail. The brush still says so itself. An engine skips a leaf only if it's nothing but solid.
- **The box of a model that turns** holds it whichever way it's turned, if its class starts with `rotate_`. ericw-tools takes the longest side of it, so the corners can stick out and go missing.
- **Clip nodes are shared.** The compilers of id and ericw write every node of these trees by itself. Engines only follow the numbers from one node to the next, so they can't tell.
- **`skip` on the first side of a brush of water** leaves it water. In ericw-tools that makes it a wall.
- **A crack is measured across.** id's compiler for Quake 2 and ericw-tools count the edges longer than 0.2 units, and three of them make a hole. So for them a crack is a hole if a cut happened to give it one more corner. ericw-tools 2.0.0-alpha11 finds holes in four of the five shib maps. Here they are closed, and so are the levels that their author made of them.
- **Closed rooms stay open in the trees to collide with.** ericw-tools fills those that no thing has its middle in. But a monster that's written a few units too high can be in such a place, and then it's stuck: in ericw's `lq_e4m4` and `lq_e4m5` that happens to seven, and in `lq_e2m5` and `lq_e1m8` four items fall out of the level. Here they are where they should be. It costs a tenth of these nodes over all of LibreQuake's maps.
- **Nothing is drawn inside of solid.** Up to 8% of the area that ericw-tools draws is behind walls, where nobody gets to.
- **Walls behind a fence are drawn**, also if the fence is part of the world. ericw-tools leaves those out.
- **An `origin` brush in a `func_detail`** or another class that joins the world gives a warning, and is left out. ericw-tools moves the detail to the middle of the level.
- **A `misc_external_map` never ends the work.** One that can't have its brushes is left out with a warning, where ericw-tools stops. A scale below zero makes a mirror image, whose brushes ericw-tools 2.0.0-alpha11 loses. With an `origin` brush in the other map, the key `origin` says where that is in the level. ericw-tools puts such a door at `0 0 0`. And it says nothing about a `misc_external_map` in the other map, which counts in neither.
- **A `region` closes a level.** Its walls are 16 units thick and have its texture, things outside of it are gone, and so are the brushes of doors there. With ericw-tools only the brushes of the world go, and there's no `.prt` file.
- **An `antiregion` is solid.** So what it cuts off is closed, and a floor that goes on outside of it stays. With ericw-tools each brush goes that touches the box, and what's left has holes.
- **Liquids have no light** unless `Options` ask for it. ericw-tools 2.0.0-alpha11 always gives them some, and then engines without it show them as bright as before.

## How it's tested

The tests make up maps at random, with brushes that are turned, cut, thinner than a unit or on the same planes as others. Then they ask all trees about points near corners and anywhere else, and compare that with an answer that knows nothing of trees: it goes through all brushes, and finds out whether a box touches one by looking for a direction in which they are apart. In closed levels made the same way, all must be as that answer says on the inside, and solid outside. Lines at random go from cluster to cluster only through portals, and never come back to one.

The surfaces of such a level are asked at random points too: wherever one thing ends and another starts, one surface with the right texture and side has to be there, and none anywhere else. No corner may lie in the middle of another surface's edge, and no table may point out of another one.

For Quake II, whoever is inside of a brush at a random point has to be in a leaf that lists that brush, and the leaf has to have all of its bits.

And everything is the same on one core as on many.

ericw-tools' own test maps were made into levels by both, and asked what is at 200,000 points each. For Hexen II (2 maps) and Half-Life (3) the answers are all the same. For 81 maps of Quake II they are the same but for what's listed above, places where a liquid overlaps something else, two levels without any entity, one with brushes that mark a `region`, and two points at a crack.
