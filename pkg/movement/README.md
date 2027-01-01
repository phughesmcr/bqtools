# movement

How a player walks, jumps and swims, in QuakeWorld and on servers of Quake and Hexen II.

A QuakeWorld player's machine doesn't wait for the server. It moves the player at once, by the server's rules, and does it again from the last place that the server confirmed. That only works if both sides get the same result, so both use this package.

```rust
let body = movement.Body { origin: start }
let step = movement.Step { milliseconds: 13, angles, forward: 400.0, buttons: movement.JUMP }
provide { Level(level) } {
    body = body.after(step, rules)
}
```

The caller says what a player can run into: a layer for the service `Space` has one function that moves a box, and one that says what's at a point. The package knows of no level, no server and no network.

- **`Rules` come from the server** at the start of a level. The defaults are id's.
- **`Extras` are what later servers added**, such as `pm_ktjump` and `pm_airstep`. A server names them in its info.
- **The same step from the same place always ends in the same one.** Nothing depends on the time or on what came before.

Next to FTEQW's `pmove.c`, without the three rules named below, all but one of 3.1 million steps on five of Quake's levels ended within 0.01 units.

[answers](../answers/README.md) keeps 148 lines of such steps on a level of our own, and the tests take them again.

Five recordings of matches on QuakeWorld servers from other people hold what the players pressed, and where the server then put them. Of 149,000 answers away from lifts, platforms and shots, all but 18 are within 0.6 units of what this package makes of the same steps. Recordings round places to an eighth of a unit and speeds to whole numbers, and that adds up to as much. In 10 of the 18, the player got onto a stair or off it one step earlier or later.

## As Quake's own servers do it

There the server moves everyone once in each of its frames, and the game's program does the jumps and the strokes. With `Rules.classic`, `after` works out such a frame, as long as the step says:

```rust
let rules = movement.Rules { classic: .Some(movement.Classic {}) }
let body = body.after(movement.Step { milliseconds: 14, angles, forward: 200.0 }, rules)
```

We let players run, turn, jump and swim at random through 12 levels on FTEQW's server, with Quake's own game program. Of 33,347 snapshots, 49 had the player a unit or more from where this package puts them. A teleporter was one reason, and a stair that was climbed a frame earlier or later another. FTEQW moves players as QuakeWorld does if its game program is QuakeWorld's, also those who come by Quake's protocol, and then this fits less well.

`Classic` has what such a server decides besides. That includes whether the player floats, passes through walls, crouches or is quick, as in Hexen II.

[netclient](../netclient/README.md#moving-at-once) works out a player's moves with it. The server moves everything in a game, with each entity's fields and the program's functions in between, so its physics is its own, in [qcserver](../qcserver/README.md). The arithmetic is the same, though, and both have it from here:

- **`Pace`** is how a player speeds up and slows down on the ground, in the air and in water.
- **`clip`, `way_past` and `scrape`** are what's left of a speed after one wall, several, and along a wall that's too high to step onto.
- **`SHOVES`** are where a player who's stuck in a wall is pushed.

The sums are in the order of id's code, so the server comes to the same bits as id's. The tests compare the two sides as well.

## Differences

- **Three of FTEQW's own rules are left out**: it finds the ground at the foot of a steep slope, climbs steps in the air above 1,000 units a second, and jumps out of the water at walls that are too thin for id's rules. Most servers run mvdsv, which has none of them.
- **`pm_walljump`, `pm_stepdown`, `pm_autobunny`, `pm_slidyslopes`, `pm_bunnyfriction` and other heights of steps are missing.** Only FTEQW has them, and they're off unless a host turns them on. The server's next answer then puts the player right.
- **Looking straight down doesn't change where forwards is.** In Quake rounding decides that, and FTEQW looks up a little.
- **A place isn't rounded before a step.** id's code does it, and FTEQW does if the network rounds.
- **There are no ladders**, as in QuakeWorld. By its rules only a spectator flies.
