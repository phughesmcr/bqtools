# A slice of Quake's game code, written by hand

Doors and the dog, translated from id Software's QuakeC to Blood, with just enough else to run on a real level. It settles how QuakeC looks in Blood, for [b2qc](../../pkg/b2qc/README.md) to read and for [qc2b](../../pkg/qc2b/README.md) to write.

The commands here are for the repository's root. To test it:

```bash
blood test examples/slice
```

It goes back to QuakeC too. What only matters when it runs as Blood, such as the tests, is left out:

```bash
blood build bqcc.main
./bqcc --emit=qc examples/slice/*.blood -o slice.qc
```

## In Quake

[level.blood](level.blood) adds a `worldspawn` and a player, which is enough to walk about id's levels:

```bash
blood build bqcc.main
./bqcc examples/slice/*.blood -o progs.dat
```

Put `progs.dat` in a new folder, `slice`, beside Quake's `id1`, and start the engine with `-game slice +map e1m1`. Doors open and dogs bite. Nothing else is there: no weapons, items or soldiers, and a dead player stays dead until the level is loaded again.

[qc](../../pkg/qc/game.blood) stands in for the engine. It isn't Quake: the level is a flat floor, with no walls. The tests check what the QuakeC says should happen. [Another test](../../pkg/qcc/slice_tests.blood) compiles the slice and checks that it does the same on the VM, also once `qc2b` has brought it back from QuakeC. Nothing here has been compared with the original running.

| QuakeC | Blood |
|---|---|
| `self`, `other` | Parameters |
| `.float lip;` | A field of `Edict`, which the game declares: `w.ents[me].lip` |
| `activator` and other globals | Fields of `World`, which the game declares too: `w.activator` |
| `time`, `sound(..)`: the engine's globals and builtins | `w.engine.time`, `w.engine.sound(..)` |
| `spawn()`, `setorigin(..)`: builtins that work on entities | `w.spawn()`, `w.setorigin(..)`, from the trait `qc.Game` |
| `self.think = door_go_down;` | `w.ents[me].think = .Some(door_go_down)` |
| `find(t, targetname, name)` | `w.find(t) { e => w.ents[e].targetname == name }` |
| `SUB_Null` | `.None` |
| `[$stand1, dog_stand2] {..}` | `w.animate(me, STAND, dog_stand2)`, then the body |
| `world` | `qc.WORLD` |
