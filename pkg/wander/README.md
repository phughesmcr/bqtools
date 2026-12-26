# wander

A small game for looking around in levels whose own games aren't written in QuakeC: those of Quake II and Half-Life. [engine](../engine/README.md) runs it for such a level, and [qcserver](../qcserver/README.md#levels-of-quake-ii-and-half-life) knows what in there is solid.

```text
let program = wander.program()?     // a `progs.Program` for `qcserver`, as Quake's `progs.dat` is
```

There's nobody to fight and nothing to pick up. A player starts where the game has them start, and can:

- walk, jump, swim, climb out of the water, and climb ladders by walking at them;
- crouch, with the key that also swims down;
- go through doors, ride on lifts and trains, take teleporters and be pushed by what pushes;
- break with a shot what breaks in the game;
- leave for the next level, and come back. In Half-Life both levels have a mark, and players keep how far they are from it.

`noclip`, `fly` and `setpos` in the console get them anywhere else.

## How it differs from the games

Buttons, triggers, keys and monsters start most of what moves there. None of that is here, so what moves has to start by itself:

- **A door opens for whoever comes near**, also a locked one, and shuts two seconds after they've gone. Hiding them all would be simpler, but a level looks odd without doors, and nobody would see how they move.
- **A door as wide as a room that goes up or down is a lift.** It goes when somebody steps on it and stays at the other end. Once it has carried someone, it also comes to whoever waits for it.
- **A secret door opens in one go**, and not back first and then to the side.
- **A train that waits to be called** goes on after three seconds.
- **A railway car runs by itself.** In Half-Life a player drives it. Here it goes to the end of its track with whoever steps on it, and back the next time.
- **A wheel turns for whoever comes near**, with the bridge or the dish that it's for, and all of that stays as it is then.
- **A lift between two levels of Half-Life leads to the other one at once**, without a button or a ride.
- **A teleporter that waits to be turned on isn't there**, unless the start of the level does that. One in Half-Life's demo takes the player to the end of the game.
- **Water stays as high as it is at the start**, and lamps with a switch are as they are then.
- **What comes only later in a level isn't there**, such as a wall that falls in, and what falls over then stands. A shot takes that away, and also what a player could push.
- **Nothing hurts**, neither lava nor a fall. Whoever falls out of the level is back at its start.

We tried all of that in the levels of both games' free demos.

A player walks as in Quake, at its speeds, and is as large as in the level's own game: 56 high in Quake II and 72 in Half-Life.

## The files

| File | |
|---|---|
| [defs.qc](defs.qc) | What the engine shares with it |
| [movers.qc](movers.qc) | Doors, lifts, trains and what turns |
| [places.qc](places.qc) | Walls, water, ladders, teleporters and ways out |
| [player.qc](player.qc) | The player |
| [bytes.blood](bytes.blood) | The compiled program, in base 64 |
| [program.blood](program.blood) | Reads that |

After a change to the QuakeC, compile it with [bqcc](../../apps/bqcc/README.md), and put what comes out into `bytes.blood`:

```bash
./bqcc pkg/wander/progs.src -W all -O1 -o wander.dat && base64 -b 112 -i wander.dat
```

A test of `bqcc` fails if the two don't fit together. Blood has no way yet to take a file into a program, so the bytes are in the source.
