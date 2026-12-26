# movement

How a QuakeWorld player walks, jumps, swims and flies.

On the internet, an answer takes a while. So a QuakeWorld player's machine doesn't wait for the server: it moves the player at once, by the server's own rules, and does it again from the last place that the server confirmed. That only works if both sides get the same result, and this package is that result.

```rust
let body = movement.Body { origin: start }
let step = movement.Step { milliseconds: 13, angles, forward: 400.0, buttons: movement.JUMP }
provide { Level(level) } {
    body = body.after(step, rules)
}
```

What a player can run into is up to you: write a layer for the service `Space`, with one function that moves a box and one that says what's at a point. So the package knows of no level, no server and no network, and the tests play in a room of a few blocks.

- **`Rules` come from the server**, at the start of a level. The defaults are id's.
- **`Extras` are what later servers added**, such as `pm_ktjump` and `pm_airstep`. A server names them in its info.
- **The same step from the same place always ends in the same one.** Nothing depends on the time or on what came before.

## How close it is

FTEQW's `pmove.c` has played the same steps, through the same trace: 3.1 million of them on e1m1, e1m4, e1m8, e2m3 and dm4, with random turns, jumps and pushes. All but one ended within 0.01 units and 0.01 units a second, and 97% in the same bits. The dead, spectators and the extras did as well, on three of the levels: at most 2 steps in 819,200 were off. For that, we took the rules out of FTEQW's that are under "Differences". With them, up to 5 steps in 10,000 end elsewhere.

## Differences

- **Looking straight down doesn't change where forwards is.** In Quake it's rounding that decides then, and FTEQW looks up a little.
- **A place isn't rounded before a step.** id rounds it and then forgets that it did, and FTEQW rounds it if the network does.
- **Three of FTEQW's own rules are left out**: it finds the ground at the foot of a steep slope, climbs steps in the air above 1,000 units a second, and jumps out of the water at walls that are too thin for id's. Most servers run mvdsv, which has none of them.
- **`pm_walljump`, `pm_stepdown`, `pm_autobunny`, `pm_slidyslopes`, `pm_bunnyfriction` and changes to the height of steps aren't there.** Only FTEQW has them, and they're off unless a host turns them on. The player's place is then put right by the server's next answer.
- **There are no ladders and no flying**, as Quake and QuakeWorld have none.
- **The movement of Quake itself is a different one.** There, a player is one of the things that the game's physics move, so it's in [qcserver](../qcserver/README.md). That moves players by the rules here if their machines work out each step too.

| File | |
|---|---|
| [body.blood](body.blood) | A player's body, and a step from beginning to end |
| [rules.blood](rules.blood) | What a server decides, and what a player does |
| [space.blood](space.blood) | What a player can run into |
| [speed.blood](speed.blood) | Getting faster and slower |
| [slide.blood](slide.blood) | Along walls and up steps |
| [jump.blood](jump.blood) | Jumps, from the ground and out of the water |
| [ways.blood](ways.blood) | Directions and lengths |
