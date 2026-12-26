# vis

Works out which parts of a level can be seen from which. Engines draw and send only what the table in the level says can be seen from where you are, so that table has to be right: what it leaves out by mistake is a hole in the world. It does this for Quake, Hexen II, Half-Life and Quake II. This never touches a file. You bring the level, as [bsp](../bsp/README.md) has it.

```text
let openings = bsp.Portals.from_prt(prt)?          // the openings between the level's leaves, from a `.prt` file
vis.fit(mut openings, level)?                      // checks that they belong to the level

let openings = vis.find_openings(level, .Clear)?   // or finds them in the level itself

let solver = vis.Solver.new(openings, 4000000000)? // works out what can be seen from where, in up to 4 GB
while solver.step() {}                             // one round of it. `solver.progress()` says how far it is
let visible = solver.finish()

visible.sees(12, 40)                               // whether you see leaf 40 from leaf 12
visible.end_after(level, 4096.0)                   // hides what's farther away, if fog does so anyway
visible.store(mut level)?                          // puts it into the level
vis.set_ambient(mut level, [], [])                 // and with it, where water and wind are heard
vis.hear_again(mut level)?                         // the same for all sounds in Quake II, which `store` does too

let notes = solver.notes()                         // what it has found so far, as bytes to keep
solver.go_on_from(notes)                           // a new solver goes on from there, with the same answer in the end

vis.find_roughly(openings)                         // a much quicker answer that has too much in it
vis.find_refused(level, .Clear, 200000, 1)?        // looks for mistakes in the table of any level
```

Whatever takes long uses every core, so it needs `std.tasks.Tasks`. The answer is the same however many there are. You can stop after any step: what isn't worked out by then keeps its rough answer, which never leaves anything out.

| File | |
|---|---|
| [openings.blood](openings.blood) | Finds the openings between leaves in a level's tree |
| [fit.blood](fit.blood) | Checks that a `.prt` file belongs to a level, and makes its planes exact |
| [shape.blood](shape.blood) | Flat shapes: how to cut them, and how wide they are |
| [liquids.blood](liquids.blood) | What stops sight |
| [graph.blood](graph.blood) | The ways through the openings, sorted |
| [rough.blood](rough.blood) | The rough answer, for 64 ways at a time |
| [solver.blood](solver.blood) | The full answer for a level, in rounds |
| [full.blood](full.blood) | The full answer for one way through an opening: follows every chain of openings from there |
| [goals.blood](goals.blood) | The other way to it, for what chains take too long to find: asks for one opening after another whether a line gets there |
| [search.blood](search.blood) | What can be reached between some planes, by a visit to each cluster |
| [chase.blood](chase.blood) | Follows chains to one opening, and nowhere else |
| [glance.blood](glance.blood) | Finds what can be seen by lines at random |
| [hull.blood](hull.blood) | The planes around two openings |
| [mutual.blood](mutual.blood) | Strikes out what can't be, by what is known from the other side |
| [notes.blood](notes.blood) | What a solver has found so far, so that another can go on from there |
| [separators.blood](separators.blood) | The planes that bound what can be seen through two openings |
| [beam.blood](beam.blood) | What lies between those planes, and what a chain can still reach |
| [memory.blood](memory.blood) | What chains remember, so that later ones needn't look again |
| [box.blood](box.blood) | Boxes around shapes |
| [bits.blood](bits.blood) | Turns rows of bits into columns |
| [visible.blood](visible.blood) | The answer, and how it gets into a level |
| [distance.blood](distance.blood) | Ends sight after some distance |
| [ambient.blood](ambient.blood) | Where water and wind are heard |
| [line.blood](line.blood) | Which leaves a straight line goes through |
| [sight.blood](sight.blood) | Tries a finished level with lines at random |
| [testing/](testing/random_tests.blood) | Small levels for the tests, others that are made up at random, and [both answers worked out the slow way](testing/slow_tests.blood) |

## Openings

A level's tree cuts its space into leaves, and none of them has a dent. Where two of them touch there is an opening, a flat shape that you can see through. A compiler for levels writes these openings into a `.prt` file next to the level.

Most levels come without that file. The tree still knows where each cut is and what lies on both sides, so `find_openings` works them out again. For a level with 29,138 leaves that took 0.08 seconds on an M4 Pro. There are two things to know:

- Walls with holes in their texture, such as grates and vines, are as solid as any other in the tree. Their names start with `{`. The compiler knew that you see through them and left openings there, but the level doesn't say so any more. `find_openings` refuses such a level, and says which texture it was.
- A `.prt` file can say that several leaves are one cluster, which saves a lot of time later. Without the file each leaf is by itself.

Water is another choice. `.Clear` lets you see into it. `.Opaque` doesn't, as in the levels that came with Quake and in those of Half-Life: Uplink.

A `.prt` file has only the corners of its openings, and they are rounded. The plane of a small opening is then a little askew, which far away is a lot. `fit` finds each opening in the level's tree and moves it onto the plane that it was cut from. If more than one opening in a hundred isn't there, or has other leaves on its sides, the file belongs to another level or an older version, and is refused. A few may be wrong, because compilers round too: in a file from ericw-tools it was 8 of 104,649.

## Quake II

Quake II's levels say themselves which leaves are one cluster, and their tables have a row for each cluster. So the answer is about clusters there, also without a `.prt` file. Leaves without a cluster are solid, and nobody sees through them.

There's a second table, for what can be heard: `store` writes that too. A sound gets from a cluster to all that can be seen from any cluster that it sees, as in id's tools. Areas and the doors between them come from the compiler, and engines ask for them as they play. They change nothing here.

There a flag says which walls have holes, and `find_openings` only refuses a level if there's something solid behind one of them.

## How thick sight is

Computers round numbers, so somebody has to say how small a gap still counts. Here a line of sight is as thick as a hair: 0.001 units from its middle to its edge. If you could pull that hair from one place to another without touching anything, the two see each other. A gap of less than 0.002 units is as good as closed. A player is 32 units wide.

That's about gaps, not about leaves. Compilers leave some that are thinner than a hair, and you see through them as through any other.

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

`find_roughly` starts at every opening, both ways, and goes on through all others that pass this test. It never leaves out what can be seen, but it lets a line bend a little at every opening, so it finds too much. In Quake's e1m1 the average leaf sees 117 others in truth, and 341 by the rough answer.

Openings that look the same way go together, up to 64 of them, with a bit for each. That works because they are sorted: what is in front of one of them is also in front of all that come before it.

These times are from an M4 Pro with 12 cores. Water is opaque in e1m1 and clear in the others:

| Level | Leaves | Openings | Time |
|---|---|---|---|
| e1m1 | 1,148 | 3,016 | 0.007 s |
| ad_swampy | 24,151 | 79,871 | 1.6 s |
| ad_azad | 29,138 | 108,636 | 2.1 s |
| shib4, with the `.prt` file that [bqbsp](../../apps/bqbsp/README.md) writes | 24,604 | 98,023 | 3.1 s |

## The full answer

A line that gets through a chain of openings has to get through every two of them. So take the first opening and the last one so far, and all planes that touch an edge of one and a corner of the other, with one opening on each side. Behind the last opening, every line through both stays between those planes. They cut the next opening down to the part that can be seen, and if nothing is left of it, the chain ends there. id's `vis` found this out in 1996.

Computers round, so each plane is a little off, and the farther away it cuts, the more that matters. Cut a sliver too much, and there is a hole in the world. So it's worked out how far off a plane can be at both openings, and how many times farther than the way between them any line in the level can go on. That says how far off it can be at the end, and it moves back by that much:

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

A plane that is `a` too high at the first opening and `b` too high at the second is up to `b + n(a + b)` too high after `n` times the way between them. Between openings that are 16 units apart, that's about a hundred-thousandth of a unit at the far end of a level 8,000 units long. What the planes let through because of it is at worst a pair of leaves too many, never one too few.

Following every chain would take forever, so they help each other:

- **Rounds.** Openings that see little go first. When one is finished, what it sees is all that a chain can see through it, which spares the later ones most of their work. In what order the cores finish must not change the answer. So 512 ways through openings are done at a time, on every core. They use what earlier rounds found, and nothing of their own round.
- **Both ends.** After each round, what is known from one end counts for the other. If no way out of a leaf sees another leaf, no way out of that one sees back.
- **Memory.** A chain ends where an earlier one came through with at least as much of both openings, and could go everywhere that this one can.
- **Looking ahead.** Every few steps, a quick search finds out which leaves the beam between the planes can still reach at all.

### When there are too many chains

In a wide valley with a forest in it, chains take forever: there are more ways between the trees than anybody could count. So a way through an opening that has looked at 8,192 others stops, and asks another question from then on. Not where all chains lead, but whether a line gets to this one opening, and then to that one:

1. Lines at random find most of what can be seen. What a line gets to needs no proof.
2. The openings that are left are halved again and again, by where they are. For each group, a search goes from leaf to leaf, but only between the planes around the first opening and the box around the group. What it can't get to is out for the whole group.
3. What is still left gets a chase of its own: only the chains between two openings, the nearest to the goal first. It ends at the first line that gets through.

A chase may take 1,000 steps. After that its goal counts as seen, which is at worst too much. All limits count steps, not seconds, so the answer is the same on every computer.

### How long it takes

These are on an M4 Pro with 12 cores, which were busy with other work too: the load was between 15 and 57 all the time. So the seconds that all cores spent together say more than those by the clock. Here is what that did for levels of LibreQuake, without a `.prt` file and with a load of about 27:

| Level | Leaves seen on average | With chains alone | Now | Now, by the clock |
|---|---|---|---|---|
| lqdm2 | 238 of 848 | 3.4 s | 3.0 s | 0.8 s |
| lqdm1 | 355 of 1,101 | 10.6 s | 9.6 s | 2.2 s |
| lqdm6 | 607 of 2,144 | 37 s | 43 s | 10 s |
| lqdm9 | 493 of 2,102 | 153 s | 73 s | 17 s |

So it isn't always quicker: `lqdm6` takes longer than with chains alone, 43 s instead of 37 s.

And here it is beside `vis` of ericw-tools 2.0.0-alpha11, built for this computer. The levels are Quake's e1m1 and e4m7, and three from Dimension of the Machine, compiled again from what [`bqlevel decompile`](../../apps/bqlevel/README.md#back-to-a-map) makes of them. The load was between 15 and 40, and up to 57 for the last one:

| Level | Leaves | Here | By the clock | ericw-tools | By the clock |
|---|---|---|---|---|---|
| e1m1 | 1,121 | 1.9 s | 0.4 s | 7.2 s | 1.9 s |
| e4m7 | 1,447 | 2.0 s | 0.8 s | 7.2 s | 2.5 s |
| mgend | 2,096 | 41 s | 13 s | 259 s | 79 s |
| horde1 | 2,666 | 200 s | 39 s | 2,416 s | 713 s |
| mge5m1 | 7,278 | 642 s | 159 s | | stopped after 900 s |

In the first four, ericw-tools finds 1 to 7 in a hundred more leaves to see. In the first three, thousands of lines were tried between any two leaves that only it says see each other, and none got through.

The hardest level that we know is shib2, from a mod called Shibboleth. It has 12,542 leaves and 97,798 ways through openings:

| | By the clock | All cores | Load | Leaves seen on average |
|---|---|---|---|---|
| Here | 14 minutes | 48 minutes | 36 to 48 | 1,452 |
| ericw-tools | stopped after an hour, at 39 % | | 25 to 38 | |

It took 412 MB of memory at the most. The rough answer has 4,286 leaves on average. Sixty million random lines found no mistake in the full one.

A `Solver` can stop at any time, and is rough only about what isn't done, so `bqvis --fast` can take what's there.

## Water and wind

Each leaf also says how loud water, sky, slime and lava are there, and the engine plays their sounds as you walk around. `set_ambient` takes that from the table: 255 wherever a wall with such a texture can be seen, and 0 everywhere else. id's `vis` has code for something in between that goes by distance, but it never comes to use, and none of Quake's 38 levels has any other number.

With id's own tables, every byte for water, sky and slime comes out as it is in those levels, in all 35,566 leaves. With the tables made here, 59 of 106,698 differ, because a leaf no longer sees some far-off water or sky. Half-Life's liquids start with `!` and count too. Quake II's levels have no such numbers. A wall with `_noambient` can be seen, but not heard. Slime counts as water, as in id's `vis`. Lava has a place of its own, as in the `vis` that id published. Quake's levels have 0 there, so an older one must have made them. You can't hear the difference, since Quake has no sound for it.

## Differences

- **How small a gap can be.** id's `vis` takes everything within 0.1 units of a plane as being on it. That lets it see past corners by up to 0.1, and it loses openings that are cut down to less than that. Here it's a hair, as above, and planes only ever move back.
- **Both ways.** Two leaves see each other or they don't: a pair counts only if it was found from both ends. id's tables have pairs that count one way only.
- **The same answer every time.** In id's `vis`, an opening helps those that happen to be worked on after it's done. Here that goes by rounds, so neither the number of cores nor chance changes a bit.
- **Without a `.prt` file.** The openings of a finished level can come from its tree.
- **All that can be heard.** In Quake II's levels, ericw-tools leaves out the clusters after the last whole 64 when it works out what can be heard, and so all of them in a level with fewer than 64. Here none is left out.
- **The end of sight.** With `-visdist`, ericw-tools compares how far two openings are apart while it follows chains. Here the full answer comes first, and then `end_after` takes out each pair of clusters whose boxes are farther apart. So two rooms go together or not at all, both ways, and nothing within that distance is missing.

For 155 test maps of ericw-tools, for all games but Hexen II, its answer and this one were compared. 149 are the same, bit for bit. In the others, a few pairs near gaps of hardly any width differ. For each pair that only ericw-tools has, 200 lines were tried, and none got through.

So this sees a little less than id's `vis` did when Quake's levels were made. Water is opaque here, as it was there:

| Level | id | Here | Pairs that only id has | of these one way |
|---|---|---|---|---|
| e1m1 | 117.5 | 116.8 | 881 | 855 |
| e1m3 | 87.8 | 87.5 | 351 | 341 |
| e2m2 | 88.8 | 88.4 | 570 | 570 |
| e4m7 | 92.5 | 91.7 | 1,144 | 1,114 |

In all 38 levels, id's tables have 17,829 such pairs. 16,939 count one way only. 466 are two leaves of sky, which nobody can be in. The last 424 are most likely what comes of its tolerance of 0.1 units, or gaps thinner than a hair.

To make sure, four million random lines were tried for each of those 406, from one leaf to the other, and 100,000 for each one-way pair. None got through.

It's the same with Valve's tables, in all ten levels of Half-Life: Uplink. With clear water there's far more to see than they say, and nearly all of that is between air and water:

| Level | Valve | Here, opaque | Here, clear |
|---|---|---|---|
| t0a0b2 | 157.6 | 156.9 | 180.5 |
| t0a0c | 130.7 | 129.8 | 155.7 |
| hldemo3 | 147.7 | 145.7 | 159.7 |

There are pairs that only this finds, too. Of the 541 in hldemo3 that Valve's table hides both ways, lines got through between at least 233. In t0a0c there are 8, and none got through there.

Some of those are really too many. A chain only cuts what lies ahead. id's `vis` can also cut the first opening again, down to what still sees the last one. With that, the average leaf sees about 0.1 fewer at most in seven levels of Quake and Uplink, but it takes about half as much work again. So it's left out.

## Is it right?

`find_refused` draws straight lines at random and follows them through the level's tree. It knows nothing of openings, so it doesn't repeat their mistakes. If a line gets from one leaf to another, the table has to say that they see each other. It works for any level, whichever tool made its table. A line that comes within 0.002 units of a plane stops there, because both answers would do. So no line gets through a leaf thinner than that, and those have a test of their own.

The tests do that with levels that are made up at random, and they compare the fast ways with slow ones that follow one opening at a time. For levels that are the same at every height, they work out the truth itself, by trying every line that only just gets past two corners.

Levels that others made are a test too. In the first three levels of Quake II's demo, five million lines get through between 71, 35 and 129 pairs of clusters that id's own table hides from each other, and in Hexen II's demo between 20, 4 and 15 pairs of leaves. In the tables made here for the same levels they found no mistake, though that was before the [second way](#when-there-are-too-many-chains) came.

A million random lines through each of the 38 levels of Quake found nothing that the full answer leaves out, nor did twenty million through each of e1m1, e1m3, e4m8, and lqdm1 and lqdm2 of LibreQuake. Random lines alone aren't enough, though. An early version said that two leaves of e1m1 don't see each other, though there's a tiny gap, and twenty million lines didn't notice. What did was to try millions of lines between just those leaves that see each other in id's table and not in the answer.
