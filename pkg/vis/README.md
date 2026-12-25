# vis

Works out which parts of a level can be seen from which. Engines draw and send only what the table in the level says can be seen from where you are, so that table has to be right: what it leaves out by mistake is a hole in the world. This never touches a file. You bring the level, as [bsp](../bsp/README.md) has it.

```text
let openings = bsp.Portals.from_prt(prt)?          // the openings between the level's leaves, from a `.prt` file
vis.fit(mut openings, level)?                      // checks that they belong to the level

let openings = vis.find_openings(level, .Clear)?   // or finds them in the level itself
```

| File | |
|---|---|
| [openings.blood](openings.blood) | Finds the openings between leaves in a level's tree |
| [fit.blood](fit.blood) | Checks that a `.prt` file belongs to a level, and makes its planes exact |
| [shape.blood](shape.blood) | Flat shapes: how to cut them, and how wide they are |
| [liquids.blood](liquids.blood) | What stops sight |
| [line.blood](line.blood) | Which leaves a straight line goes through |
| [testing/](testing/random_tests.blood) | Small levels for the tests, and others that are made up at random |

## Openings

A level's tree cuts its space into leaves, and none of them has a dent. Where two of them touch there is an opening, a flat shape that you can see through. A compiler for levels writes these openings into a `.prt` file next to the level.

Most levels come without that file. The tree still knows where each cut is and what lies on both sides, so `find_openings` works them out again. For a level with 29,138 leaves that took 0.08 seconds on an M4 Pro that was busy with other work. There are two things to know:

- Walls with holes in their texture, such as grates and vines, are as solid as any other in the tree. Their names start with `{`. The compiler knew that you see through them and left openings there, but the level doesn't say so any more. `find_openings` refuses such a level, and says which texture it was.
- A `.prt` file can say that several leaves are one cluster, which saves a lot of time later. Without the file each leaf is by itself.

Water is another choice. `.Clear` lets you see into it. `.Opaque` doesn't, as in the levels that came with Quake.

A `.prt` file has only the corners of its openings, and they are rounded. The plane of a small opening is then a little askew, which far away is a lot. `fit` finds each opening in the level's tree and takes the plane that it was cut from. If an opening isn't there, or has other leaves on its sides, the file belongs to another level or an older version, and is refused.

## How thick sight is

Computers round numbers, so somebody has to say how small a gap still counts. Here a line of sight is as thick as a hair: 0.001 units from its middle to its edge. If you could pull that hair from one place to another without touching anything, the two see each other. A gap of less than 0.002 units is as good as closed. A player is 32 units wide.

Rounding in here is off by about a thousandth of that, so it can't close a gap that a hair fits through. The numbers in a `.prt` file are less exact. In one that ericw-tools wrote, with 104,649 openings, corners were up to 0.00096 units off their planes.
