# movement

How a QuakeWorld player walks, jumps and swims.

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

## Differences

- **Three of FTEQW's own rules are left out**: it finds the ground at the foot of a steep slope, climbs steps in the air above 1,000 units a second, and jumps out of the water at walls that are too thin for id's rules. Most servers run mvdsv, which has none of them.
- **`pm_walljump`, `pm_stepdown`, `pm_autobunny`, `pm_slidyslopes`, `pm_bunnyfriction` and other heights of steps are missing.** Only FTEQW has them, and they're off unless a host turns them on. The server's next answer then puts the player right.
- **Looking straight down doesn't change where forwards is.** In Quake rounding decides that, and FTEQW looks up a little.
- **A place isn't rounded before a step.** id's code does it, and FTEQW does if the network rounds.
- **There are no ladders, and only a spectator flies**, as in QuakeWorld.
- **Quake's own movement is in [qcserver](../qcserver/README.md)**, as there a player is moved by the game's physics. It uses the rules here for players whose machines work out each step too.
