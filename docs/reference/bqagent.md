[All pages](../README.md) / Reference

# bqagent: play by lines of text

bqagent plays Quake without a screen, for an agent, a script or a test. It has no AI of its own. It reads a command a line, and answers each:

```bash
./bqagent e1m1 --basedir ~/quake
```

This is the start of e1m1. The lines with `>` are what the agent wrote:

```text
bqagent 0.1.2. Time passes only with step and go, 72 ticks a second
> step 36
tick 36, e1m1: health 100, armour 0, Shotgun 25, at 480 -352 88, facing 90
> step 200 +forward
tick 236, e1m1: health 100, armour 0, Shotgun 25, at 480 521 24, facing 90
> turn -102
tick 236, e1m1: health 100, armour 0, Shotgun 25, at 480 521 24, facing 192
> go 100 +forward
tick 280, e1m1: health 100, armour 0, Shotgun 25, at 297 552 24, facing 192
  280: you see #88 monster_army, 298 away, 17 right, 3 down
> go 300
tick 387, e1m1: health 84, armour 0, Shotgun 25, at 233 543 24, facing 192
  387: hurt by 16, from 8 right
> face #88
tick 387, e1m1: health 84, armour 0, Shotgun 25, at 233 543 24, facing 182 and 6 down
> go 72 +attack
tick 440, e1m1: health 84, armour 0, Shotgun 23, at 251 544 24, facing 182 and 6 down
  440: monster_army #88 is dead
```

## Commands

| Command | |
|---|---|
| `step TICKS [+forward ..]` | The game goes on for so many ticks, up to 43,200, with these controls in use all the while. There are 72 in a second |
| `go TICKS [+forward ..]` | The same, but it ends early if something happens that the player should think about |
| `turn RIGHT [DOWN]` | Turns the player by so many degrees. A number below 0 goes left, or up |
| `face YAW [PITCH]` | Has the player look this way. A yaw of 90 is up on the map, and a pitch above 0 is down |
| `face #NUMBER` | Turns to a thing in sight. The numbers are in the answers |
| `do COMMAND` | Runs [a command of the console](console.md), such as `impulse 7`, `map e1m2` or `quit` |
| `look` | Lists what's in sight, and how far the player can walk each way |

A control is `+` and its name in the console, such as `+forward`, `+back`, `+moveleft`, `+moveright`, `+jump` or `+attack`. It's let go when the step ends. `do +forward` holds it until `do -forward`.

A line that makes no sense changes nothing, and gets an answer that starts with `error:`.

## Answers

Each starts with the player's state: the tick, the level, health, armour, the weapon and its ammunition, the place, and the way that the player looks. Then comes what has happened since the last answer, with its tick. `go` ends when one of these does:

- somebody comes in sight for the first time, or one of them dies
- the player is hurt, with the direction that it came from, or dies
- the player gets nowhere, with what's in the way
- the level is over, or another one starts

What the game itself says is there too, but doesn't end `go`. An answer has at most 40 such lines, and says how many more there were.

After `look` there's more:

```text
in sight
  #8 door, 77 away, 18 left, 14 up
  #88 monster_army, 298 away, 17 right, 3 down
ways to walk
  ahead: 66 to door #8
  45 right: 37 to door #9
  behind: 302 to a wall
```

- **In sight** are the nearest ten things that are in front of the player and not behind a wall. The degrees are what `turn` needs to look at them.
- **Ways to walk** are eight directions, up to 1,024 units each, up and down stairs. A way ends at a wall, at a thing, or where the floor ends, such as `304, then 64 down`.
- Distances are in units. A player is 32 wide and 56 high.

## JSON

With `--json` each answer is one line of JSON, with the same in it. Names of fields only change together with `format` in the first line:

```text
{"bqagent":"0.1.2","format":1,"clock":"step","ticks_per_second":72}
{"tick":280,"map":"e1m1","at":[296.51,551.77,24.03],"yaw":192.0,"pitch":0.0,"health":100,"armour":0,"weapon":"Shotgun","ammo":25,"events":[{"tick":280,"kind":"seen","text":"you see #88 monster_army, 298 away, 17 right, 3 down"}],"hash":"a4ab8ef2"}
```

- `kind` is `text`, `level`, `finished`, `hurt`, `died`, `stuck`, `seen` or `killed`.
- `hash` stands for the state of the game's program: all its variables, and what's in the level. If two games went the same way, it's the same.
- `look` adds `things` and `ways`. A command that did nothing gives `{"tick":..,"error":".."}`.

## The same lines give the same game

Time only passes with `step` and `go`, however long the agent thinks. Random numbers start from a fixed seed, and settings of your own aren't read, so the same lines give the same answers. We compared Linux on x86-64 with a Mac on Apple silicon, over 7,000 ticks on each of six levels, and all answers were the same.

So an agent whose program can't stay open can write all its lines to a file, and play the file from the start for each move:

```bash
./bqagent e1m1 < moves.txt | tail -5
```

## Options

It takes the options of [the other games](command-line.md) that make sense without a screen: `--basedir`, `--game`, `--program`, `--command` and `--saves`. It writes nothing unless `--saves` names a folder. Its own are:

| Option | |
|---|---|
| `--json` | Answer in JSON, a line each |
| `--all` | Tell also what a player couldn't know, for tests: `look` lists everything in the level with its place and health |
| `--seed NUMBER` | Other random numbers than usual |

It exits with 0 once there are no more lines or the game is over, 1 if it couldn't start, 2 if the command line makes no sense, and 3 if the game's program stopped with an error.
