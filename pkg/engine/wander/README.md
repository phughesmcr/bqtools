# wander

A small game for looking around in the levels of Quake II and Half-Life, whose own games aren't written in QuakeC. [engine](../README.md) runs it for such a level.

There's nobody to fight and nothing to pick up. A player starts where the game has them start, and can:

- walk, jump, swim, climb out of the water, and climb ladders by walking at them;
- crouch, with the key that also swims down;
- go through doors, ride on lifts and trains, take teleporters and be pushed by what pushes;
- break with a shot what breaks in the game;
- leave for the next level, and come back.

`noclip`, `fly` and `setpos` in the console get them anywhere else. A player walks as in Quake, at its speeds, and is as tall as in the level's own game: 56 units in Quake II and 72 in Half-Life.

## How it differs from the games

Buttons, triggers, keys and monsters start most of what moves in those games. None of that is here, so what moves has to start by itself:

- **A door opens when a player comes near**, also a locked one, and shuts two seconds after they've gone. A secret door opens in one go.
- **A door as wide as a room that goes up or down is a lift.** It goes when a player steps on it and stays at the other end. Once it has carried a player, it also comes when one waits for it.
- **A train that waits to be called starts by itself**, and goes on after three seconds at a corner where it waits. One that nothing in the level ever calls stays at its first corner, as in the game: that's the lift in which Half-Life's training starts.
- **A railway car runs by itself** to the end of its track when a player steps on it, and back the next time. In Half-Life a player drives it.
- **A wheel turns when a player comes near**, with the bridge or the dish that it's for, and all of that stays as it is then.
- **A lift between two levels of Half-Life leads to the other one at once.**
- **A teleporter that waits to be turned on isn't there**, unless the start of the level does that.
- **Water and lamps with a switch stay as they are at the start.**
- **What comes only later in a level isn't there**, such as a wall that falls in, and what falls over then stands. A shot takes that away, and also what a player could push.
- **Nothing hurts**, neither lava nor a fall. A player who falls out of the level is back at its start.

It has been tried in the levels of Quake II's free demo, and in all 135 on Half-Life's discs of 2001, with Team Fortress Classic and Deathmatch Classic. Of the 238 ways out in Half-Life itself, 233 lead on. Nothing in the game calls the other five, so they aren't there.

## What's heard

The sounds are the files of the player's own game. A file that isn't there stays silent, without a word about it.

- **Doors, lifts and trains**: as they start, as they go and as they stop. In Quake II that's the game's own sounds for doors and lifts, unless the level wants a door silent, and the one that the level names for a train. Of a team only the first is heard. In Half-Life the level has a number for each.
- **Half-Life's railway cars**, and its wheels as they turn.
- **Quake II's speakers that go on and on** from the start. They are as loud and fade as fast as the level says, where the game plays them all alike.
- **Half-Life's sounds of a place** (`ambient_generic`) that play from the start, or that the start of the level turns on. How loud they are and how far they carry is what the level says.
- **Half-Life's fans** that turn from the start, with the sound that the level gives them.

These aren't:

- **Buttons**, as nobody presses them here.
- **What waits to be called**, such as the voices and the distant battles of Quake II, and what it plays again and again by a timer.
- **The numbers 4 and 8 for a lift or a train of Half-Life that stops**: it isn't clear which files they stand for.
- **Half-Life's sounds of a place whose file doesn't repeat**, which the file says by a cue point, and its sentences. Those that play go on for ever, even where something in the game turns them off, and always at the pitch of the file.

## Changing it

After a change to the QuakeC, compile it with [bqcc](../../../apps/bqcc/README.md), and put what comes out into [program.blood](program.blood), as Blood 0.0.28 can't take a file into a program. A test fails if the two don't fit together.

```bash
./bqcc pkg/engine/wander/progs.src -W all -O1 -o wander.dat && base64 -b 116 -i wander.dat
```
