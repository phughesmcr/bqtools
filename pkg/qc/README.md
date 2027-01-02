# qc

The engine, as a game in Blood sees it. A game takes a `World` where QuakeC has `self`, `time` and the builtins, so it runs and is tested as ordinary Blood, without a VM. [bqcc](../../apps/bqcc/README.md) compiles the same game for a real engine.

A test can play a game for as long as it likes, and then look at everything:

```text
let w = World.new()
let dog = w.spawn()
monster_dog(mut w, dog)
for _ in 0..100 { w.frame(0.05) }
assert w.ents[dog].enemy == qc.WORLD      // nobody to bite
```

## It isn't Quake

It does as much of the engine's part as the example games need:

- The level is a flat floor. Things fall to it, bounce on it and walk on it as they do in Quake.
- There's nothing else to bump into. Monsters walk straight to their goal, everyone sees everyone, and a rocket flies through its target. When two things should touch, a test calls `touch`.
- A player only moves when a test moves it.
- `random` gives the numbers that a test puts in `randoms`, over and over.
- What a player would see and hear is written down in `events`, and what's printed in `console`.
- There are no models, so `setmodel` gives a door or a wall no size. A test calls `setsize` as well.
- An entity that's removed leaves its place empty. Quake may give the place to the next one that's spawned.
- `checkextension` says yes to what a test puts in `extensions`. That's none at first, as in Quake's own engine.

To run a game on Quake's own levels, compile it and use [bqserver](../../apps/bqserver/README.md) or an engine.

## The player's machine

A game that [shares fields](../../docs/modding/in-blood.md#what-a-players-machine-shows) has a second half, which takes a `Stage`. A test makes one with `Stage.new`, and a `Wire` carries the fields there, as late and with as many losses as it's told. What the game draws is in the stage's `engine.events`.

## A game of your own

[hello](../../examples/hello/hello.blood) has no entities and only takes the `Engine`. A game with entities keeps them in a struct with `@derive(qc.Game)` on it, as in [the lamps' defs.blood](../../examples/lamps/defs.blood). The derive lets `qc` at the fields that the engine works on, tells you if one is missing, and writes `World.new` and `World.animate`. The package needs this one:

```rust
deps: [Dep { name: "qc", caps: [.Stdio] }]
```
