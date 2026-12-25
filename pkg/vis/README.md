# vis

Works out which parts of a level can be seen from which. Engines draw and send only what the table in the level says can be seen from where you are, so that table has to be right: what it leaves out by mistake is a hole in the world. This never touches a file. You bring the level, as [bsp](../bsp/README.md) has it.

```text
let openings = bsp.Portals.from_prt(prt)?          // the openings between the level's leaves, from a `.prt` file
vis.fit(mut openings, level)?                      // checks that they belong to the level

let openings = vis.find_openings(level, .Clear)?   // or finds them in the level itself

let visible = vis.find_roughly(openings)           // what can be seen from where, at most
visible.sees(12, 40)                               // whether you see leaf 40 from leaf 12
visible.store(mut level)?                          // puts it into the level

vis.find_refused(level, .Clear, 200000, 1)         // looks for mistakes in the table of any level
```

`find_roughly`, `store` and `find_refused` use every core, so they need `std.tasks.Tasks`.

| File | |
|---|---|
| [openings.blood](openings.blood) | Finds the openings between leaves in a level's tree |
| [fit.blood](fit.blood) | Checks that a `.prt` file belongs to a level, and makes its planes exact |
| [shape.blood](shape.blood) | Flat shapes: how to cut them, and how wide they are |
| [liquids.blood](liquids.blood) | What stops sight |
| [graph.blood](graph.blood) | The ways through the openings, sorted |
| [rough.blood](rough.blood) | The rough answer, for 64 ways at a time |
| [bits.blood](bits.blood) | Turns rows of bits into columns |
| [visible.blood](visible.blood) | The answer, and how it gets into a level |
| [line.blood](line.blood) | Which leaves a straight line goes through |
| [sight.blood](sight.blood) | Tries a finished level with lines at random |
| [testing/](testing/random_tests.blood) | Small levels for the tests, others that are made up at random, and [the rough answer worked out the slow way](testing/slow_tests.blood) |

## Openings

A level's tree cuts its space into leaves, and none of them has a dent. Where two of them touch there is an opening, a flat shape that you can see through. A compiler for levels writes these openings into a `.prt` file next to the level.

Most levels come without that file. The tree still knows where each cut is and what lies on both sides, so `find_openings` works them out again. For a level with 29,138 leaves that took 0.08 seconds on an M4 Pro that was busy with other work. There are two things to know:

- Walls with holes in their texture, such as grates and vines, are as solid as any other in the tree. Their names start with `{`. The compiler knew that you see through them and left openings there, but the level doesn't say so any more. `find_openings` refuses such a level, and says which texture it was.
- A `.prt` file can say that several leaves are one cluster, which saves a lot of time later. Without the file each leaf is by itself.

Water is another choice. `.Clear` lets you see into it. `.Opaque` doesn't, as in the levels that came with Quake.

A `.prt` file has only the corners of its openings, and they are rounded. The plane of a small opening is then a little askew, which far away is a lot. `fit` finds each opening in the level's tree and moves it onto the plane that it was cut from. If more than one opening in a hundred isn't there, or has other leaves on its sides, the file belongs to another level or an older version, and is refused. A few may be wrong, because compilers round too: in a file from ericw-tools it was 8 of 104,649.

## How thick sight is

Computers round numbers, so somebody has to say how small a gap still counts. Here a line of sight is as thick as a hair: 0.001 units from its middle to its edge. If you could pull that hair from one place to another without touching anything, the two see each other. A gap of less than 0.002 units is as good as closed. A player is 32 units wide.

Rounding in here is off by about a thousandth of that, so it can't close a gap that a hair fits through. The numbers in a `.prt` file are less exact: in the one above, corners were up to 0.007 units off the level's planes. What is seen through its openings is as right as the file is.

## The rough answer

A line of sight never turns. So once it's through an opening, whatever it goes through later lies in front of that opening, and the opening lies behind all of that:

```text
        +-----------------+
        |     passage     |
        |                 |
        +--a--+=====+--b--+
        |     |     |     |
        | one |     | two |
        +-----+     +-----+
```

Whoever leaves room one through `a` looks up. The way into room two leads down through `b`, and no part of `b` is above `a`. So nobody in room one sees room two.

`find_roughly` starts at every opening, both ways, and goes on through all others that pass this test. It never leaves out what can be seen, but it lets a line bend a little at every opening, so it finds too much. In Quake's e1m1 you see 118 leaves from the average one by id's own table, and 341 by the rough answer. The exact answer isn't written yet.

Openings that look the same way go together, up to 64 of them, with a bit for each. That works because they are sorted: what is in front of one of them is also in front of all that come before it.

These times are from an M4 Pro with 12 cores that was busy with other work (a load of 10 to 20). Water is opaque in e1m1 and clear in the others:

| Level | Leaves | Openings | Time |
|---|---|---|---|
| e1m1 | 1,148 | 3,016 | 0.006 s |
| ad_swampy | 24,151 | 79,873 | 2.0 s |
| ad_azad | 29,138 | 108,626 | 3.5 to 5.3 s |
| shib4, with its `.prt` file | 28,150 in 26,741 clusters | 104,649 | 4.0 to 9.9 s |

## Is it right?

`find_refused` draws straight lines at random and follows them through the level's tree. It knows nothing of openings, so it doesn't repeat their mistakes. If a line gets from one leaf to another, the table has to say that they see each other. It works for any level, whichever tool made its table.

The tests do that with levels that are made up at random, and they compare the fast way with a slow one that follows one opening at a time. Twenty million lines through each of e1m1, e4m7 and ad_azad found nothing that the rough answer leaves out.
