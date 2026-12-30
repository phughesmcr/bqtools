# vis

Works out which parts of a level can be seen from which. Engines draw and send only what a level says can be seen, so what it leaves out by mistake is a hole in the world. [bqvis](../../apps/bqvis/README.md) is the command around it. It works for Quake, Hexen II, Half-Life and Quake II, and never touches a file. You bring the level, as [bsp](../bsp/README.md) has it.

```text
let openings = bsp.Portals.from_prt(prt)?          // the openings between the level's leaves, from a `.prt` file
vis.fit(mut openings, level)?                      // checks that they belong to the level

let openings = vis.find_openings(level, .Clear)?   // or finds them in the level itself

let solver = vis.Solver.new(openings, 4000000000)? // works out what can be seen from where, in up to 4 GB
while solver.step() {}                             // one round of it. `solver.progress()` says how far it is
let notes = solver.notes()                         // what it has found so far, as bytes to keep
solver.go_on_from(notes)                           // a new solver goes on from there, with the same answer in the end
let visible = solver.finish()

visible.sees(12, 40)                               // whether you see leaf 40 from leaf 12
visible.end_after(level, 4096.0)                   // hides what's farther away, if fog does so anyway
visible.store(mut level)?                          // puts it into the level
vis.set_ambient(mut level, [], [])                 // and with it, where water and wind are heard
vis.hear_again(mut level)?                         // the same for all sounds in Quake II, which `store` does too

vis.find_roughly(openings)                         // a much quicker answer that has too much in it
vis.find_refused(level, .Clear, 200000, 1)?        // looks for mistakes in the visibility of any level
```

It uses every core, and the answer is the same on any number of them. You can stop after any step: what isn't worked out by then keeps its rough answer, which never leaves anything out.

## Openings

A level's tree cuts its space into leaves. Where two of them touch there is an opening that you can see through. A compiler writes these openings into a `.prt` file next to the level. Without that file, `find_openings` works them out from the tree, but for two things:

- **Walls with holes** in their texture, whose names start with `{`, are as solid as any other in the tree. `find_openings` refuses such a level, and names the texture. In Quake II it only does if there's something solid behind the wall.
- **Clusters:** a `.prt` file can say that several leaves are one, which saves much time later. Without it each leaf is by itself. Quake II's levels say themselves which leaves go together.

`.Clear` lets you see into water, and `.Opaque` doesn't, as in the levels that came with Quake.

The corners in a `.prt` file are rounded. `fit` moves each opening onto the plane in the tree that it was cut from. It refuses the file if more than one opening in a hundred doesn't fit, as it's of another level then.

For Quake II there are also rows for what can be heard. `store` writes that too: from a cluster you hear all that can be seen from any cluster that it sees.

## How thick sight is

Computers round numbers, so somebody has to say how small a gap still counts. Here a line of sight is as thick as a hair: 0.001 units from its middle to its edge. A gap of less than 0.002 units is as good as closed. A player is 32 units wide.

## The rough answer

A line of sight never turns. So once it's through an opening, all that it goes through later lies in front of that opening:

```text
        +-----------------+
        |     passage     |
        |                 |
        +--a--+=====+--b--+
        |     |     |     |
        | one |     | two |
        +-----+     +-----+
```

A player who leaves room one through `a` looks up. The way into room two leads down through `b`, and no part of `b` is above `a`. So nobody in room one sees room two.

`find_roughly` starts at every opening and goes on through all others that pass this test. It never leaves out what can be seen, but finds too much: in Quake's e1m1 the average leaf sees 117 others in truth, and 341 by the rough answer. It takes 0.005 s for e1m1 on an M4 Pro, and 2 s for a level with 29,000 leaves.

## The full answer

A line that gets through a chain of openings has to get through every two of them. So take the first opening and the last one so far, and all planes that touch an edge of one and a corner of the other, with one opening on each side. Behind the last opening, every line through both stays between those planes. They cut the next opening down to the part that can be seen, and if nothing is left of it, the chain ends there. id's `vis` found this out in 1996.

Each plane is a little off, as computers round, and the farther away it cuts, the more that matters. So each plane moves back by as much as it could be off at the far end of the level:

```text
     first             second
      +                 +
      |'-.              |
      |   '-.           |
      |      '-.        |
      |         '-.     |
      |            '-.  |
      +               '-+
                         '-.
                        .   '-.      the lowest line through both
                           .   '-.
                              .   '-.
           the plane that cuts   .   '-.
```

At worst that lets through a pair of leaves too many, never one too few.

Following every chain would take forever, so they help each other. Openings that see little go first, and spare the later ones much of their work. What is known from one end of a pair counts for the other. A chain ends where an earlier one came through with at least as much of both openings.

### When there are too many chains

In a wide valley with a forest in it, there are more ways between the trees than anybody could count. So a way through an opening that has looked at 8,192 others stops, and asks from then on whether a line gets to one opening after another:

1. Lines at random find most of what can be seen.
2. The openings that are left are halved again and again, by where they are. For each group, a search from leaf to leaf finds out if anything can get there.
3. What is still left gets a chase of its own, between two openings only. After 1,000 steps its goal counts as seen, which is at worst too much.

All limits count steps, not seconds, so the answer is the same on every computer.

### How long it takes

Here it is beside `vis` of ericw-tools 2.0.0-alpha11, on all 12 cores of an M4 Pro on 27 December 2026. We built ericw-tools from its source for this computer, as the one to download for macOS is made for Intel processors. The levels are those of the games, taken apart with `bqlevel decompile` and built with `bqbsp`. The first number is the time of all cores added up. The first three are the best of two runs or more, and the others ran once:

| Level | Leaves | Here | By the clock | ericw-tools | By the clock |
|---|---|---|---|---|---|
| e1m1 | 1,073 | 1.3 s | 0.12 s | 5.3 s | 0.48 s |
| e4m7 | 1,447 | 1.6 s | 0.16 s | 7.0 s | 0.64 s |
| mgend | 2,067 | 29 s | 2.6 s | 190 s | 16 s |
| horde1 | 2,580 | 132 s | 12 s | 1,527 s | 130 s |
| mge5m1 | 7,306 | 550 s | 50 s | 23,024 s | 3,580 s |

ericw-tools finds up to 7 in a hundred more leaves to see in the first four, and 11 in the last. The hardest level that we know, shib2 from a mod called Shibboleth, took 3.7 minutes by the clock and 530 MB, and ericw-tools was at 58% after an hour.

## Water and wind

Each leaf also says how loud water, sky, slime and lava are there. `set_ambient` takes that from the visibility: 255 where a wall with such a texture can be seen, and 0 elsewhere, as in Quake's own levels. A wall with `_noambient` can be seen, but not heard. Quake II's levels have no such numbers.

## Differences

- **How small a gap can be.** id's `vis` takes everything within 0.1 units of a plane as being on it. That lets it see past corners, and loses small openings. Here it's a hair, as above.
- **Both ways.** Two leaves see each other or neither does. id's visibility has pairs that count one way only.
- **The same answer every time.** In id's `vis` it depends on which opening happens to be done first.
- **Without a `.prt` file** it still works, as above.
- **All that can be heard.** In Quake II's levels, ericw-tools leaves out the clusters after the last whole 64.
- **The end of sight.** `end_after` takes out each pair of clusters whose boxes are too far apart, both ways. With `-visdist`, ericw-tools compares how far two openings are apart.

So the average leaf sees a little less here than with id's visibility, 116.8 others and not 117.5 in e1m1. Random lines between the pairs that only id's has found no way through.

## Is it right?

`find_refused` checks the visibility of any level, whichever tool made it. It draws straight lines at random and follows them through the level's tree. If a line gets from one leaf to another, the visibility has to say that they see each other.

A million such lines through each of Quake's 38 levels found nothing that is missing here. In the first three levels of Quake II's demo, lines get through between 71, 35 and 129 pairs of clusters that id's own visibility hides from each other.
