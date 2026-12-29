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
tick 236, e1m1: health 100, armour 0, Shotgun 25, at 480 521 24, facing 90, moving at 320
> turn -102
tick 236, e1m1: health 100, armour 0, Shotgun 25, at 480 521 24, facing 192, moving at 320
> go 100 +forward
tick 280, e1m1: health 100, armour 0, Shotgun 25, at 297 552 24, facing 192, moving at 321
  280: you see #88 monster_army, 298 away, 17 right, 3 down
> go 300
tick 387, e1m1: health 84, armour 0, Shotgun 25, at 233 543 24, facing 192, moving at 128
  387: hurt by 16, from 8 right
> face #88
tick 387, e1m1: health 84, armour 0, Shotgun 25, at 233 543 24, facing 182 and 6 down, moving at 128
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
| `face #NUMBER` | Turns to a thing in sight, or to one seen before if it stays where it is. The numbers are in the answers |
| `face at X Y [Z]` | Turns to a place |
| `go to #NUMBER [+attack ..]` | Walks straight to a thing and stops there, but ends early as `go` does. It finds no way round a wall, and doesn't mind a drop |
| `go to X Y [Z] [+attack ..]` | The same with a place, such as one from the map |
| `do COMMAND` | Runs [a command of the console](console.md), such as `impulse 7`, `map e1m2` or `quit` |
| `look` | Lists what's in sight, and how far the player can walk each way |
| `map` | Draws what the player has seen of the level, from above |
| `inventory` | Lists weapons, ammunition, keys and powers, and counts kills and secrets |
| `picture FILE.png` | Writes what the player sees into this file. If there is one by that name, it's replaced |
| `save NAME` | Keeps the game in memory by this name, until the program ends |
| `load NAME` | Goes back to that |

A control is `+` and its name in the console, such as `+forward`, `+back`, `+moveleft`, `+moveright`, `+jump` or `+attack`. It's let go when the step ends. `do +forward` holds it until `do -forward`.

A line that makes no sense changes nothing, and gets an answer that starts with `error:`.

## Answers

Each starts with the player's state: the tick, the level, health, armour, the weapon and its ammunition, the place, the way that the player looks, and how many units a second they move at, unless they stand. Then comes what has happened since the last answer, with its tick. `go` ends when one of these does:

- somebody comes in sight for the first time, or one of them dies
- the player is hurt, with the direction that it came from, or dies
- the player gets nowhere, with what's in the way
- the level is over, with the time, the monsters and the secrets, or another one starts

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

- **In sight** are the nearest ten things that are in front of the player and not behind a wall. The degrees are what `turn` needs to look at them. A monster is `behind cover` if something of the level would stop a shot at its middle.
- **Ways to walk** are eight directions, up to 1,024 units each, up and down stairs. A way ends at a wall, at a thing, or where the floor ends, such as `304, then 64 down`.
- Distances are in units. A player is 32 wide and 56 high.

### The map

```text
> map
tick 399, e1m1: health 100, armour 0, Shotgun 23, at 237 597 24, facing 86 and 3 down
map: a sign is 32 wide and 64 high, and yaw 90 is up
      |-96    |160    |416
  832              ##########
  768           ? #.......=..#
  704  #########D##.........#
  640 #L=LL....D@...........#
  576 #BLDL.................#
  512  #########D####.......#
  448              ##.......#
  384             #.........#
  320             #..........#
  256             #..........#
  192             #..........#
  128             #..........#
   64              #........#
    0               ##....##
  -64                ######
@ you, # wall, . floor, L lift or bridge, lower, ? not seen yet
  D #9 door, at 232 683 64
  D #8 door, at 232 468 64
  = #164 backpack, at -23 594 28
  D #12 door, at 0 576 -120
  B #13 func_button, at -64 576 48
  = #108 item_shells, at 544 736 108
```

- It shows what the player has seen since they came to this level, at the height that they're at now. A `?` is where the floor goes on to what they haven't seen.
- The numbers are the level's own, as in `at`: those on the left are the upper edge of a row, and those above the left edge of a column.
- `-` is floor that is up to 64 lower, and `_` is lower still. `~` is water, `s` slime and `l` lava.
- Below it are the nearest 20 things, with the place of their middle. A capital letter is a monster, a door (`D`) or a button (`B`). What can be picked up stays on the map until it's gone, but a monster is only there while it's in sight.
- A map has at most 72 signs in a row and 32 rows, with the player in the middle.

### What the player has

```text
> inventory
tick 399, e1m1: health 100, armour 0, Shotgun 23, at 237 597 24, facing 86 and 3 down
weapons, by impulse: 1 Axe, 2 Shotgun
23 shells, 0 nails, 0 rockets, 0 cells
1 of 23 monsters killed, 0 of 6 secrets found
```

The number before a weapon is the one for `do impulse`. Keys, runes and powers have a line of their own if there are any.

### Pictures

```text
> picture lift.png
tick 399, e1m1: health 100, armour 0, Shotgun 23, at 237 597 24, facing 86 and 3 down
lift.png: 800 by 600, 13 of 100 bright
```

It has the weapon but no status bar, as every answer says what's on that. No graphics card is needed.

### Trying something again

```text
> save lift
tick 399, e1m1: health 100, armour 0, Shotgun 23, at 237 597 24, facing 180
  399: Saved lift
> go 200 +forward
tick 485, e1m1: health 100, armour 0, Shotgun 28, at -48 597 7, facing 180
  451: You get 5 shells
  485: stuck at a wall
> load lift
tick 485, e1m1: health 100, armour 0, Shotgun 23, at 237 597 24, facing 180
  485: Loaded lift
```

The ticks go on counting. The game goes the same way after each `load` of a save, if the lines are the same, but not always as it did after `save`: a saved game doesn't keep all that the engine knows. For a save that lasts, use `--saves` and `do save NAME`.

## As an MCP server

With `--mcp` bqagent is a server of the [Model Context Protocol](https://modelcontextprotocol.io) on stdin and stdout, so an agent such as Claude Code can play with tools. For Claude Code, run this once, with the folders of your own:

```bash
claude mcp add bqagent -- /path/to/bqagent --mcp e1m1 --basedir /path/to/quake
```

Then ask it to play. Or put the server into a file and use it for one game only, with `claude --mcp-config quake.json`:

```json
{"mcpServers": {"bqagent": {"command": "/path/to/bqagent", "args": ["--mcp", "e1m1", "--basedir", "/path/to/quake"]}}}
```

| Tool | |
|---|---|
| `play` | Does the commands above, one a line, and gives all their answers. So several moves cost one call |
| `look` | What `look` gives. It changes nothing |
| `map` | What `map` gives. It changes nothing |
| `picture` | What the player sees, as a PNG that the agent can look at. It changes nothing |

This is one call of `play`, with `go to 230 552`, `face #88` and `go 30 +attack`. Somebody came in sight on the way, so the rest had to wait:

```text
> go to 230 552
tick 328, e1m1: health 100, armour 0, Shotgun 25, at 269 550 24, facing 177, moving at 204
  328: you see #88 monster_army, 203 away, 4 right, 4 down
not done: face #88; go 30 +attack
```

- **After something that `go` ends for, or a command that did nothing, the rest isn't done**, so that the agent can think again. `look`, `map` and `inventory` still are, as they only tell.
- `inventory`, `save` and `load` have no tools of their own, and go through `play`.
- The words are the same as on stdin. What the game's program prints is in the answers, and stdout has nothing but the protocol.
- `do quit` ends the server. A call after that gets no answer.
- Time stands still between calls, so a slow agent has no worse game than a quick one.

## JSON

With `--json` each answer is one line of JSON, with the same in it. Names of fields only change together with `format` in the first line:

```text
{"bqagent":"0.1.2","format":1,"clock":"step","ticks_per_second":72}
{"tick":280,"map":"e1m1","at":[296.51,551.77,24.03],"yaw":192.0,"pitch":0.0,"speed":321.0,"health":100,"armour":0,"weapon":"Shotgun","ammo":25,"events":[{"tick":280,"kind":"seen","text":"you see #88 monster_army, 298 away, 17 right, 3 down"}],"hash":"a4ab8ef2"}
```

- `speed` is there if the player moves, and `covered` in a thing if it's behind cover.
- `kind` is `text`, `level`, `finished`, `hurt`, `died`, `stuck`, `seen` or `killed`.
- `hash` stands for the state of the game's program: all its variables, and what's in the level. If two games went the same way, it's the same.
- `look` adds `things` and `ways`, `map` adds `plan`, and `inventory` and `picture` add a field of their own name.
- `plan` has the signs in `rows`, from the top down. `left` and `top` are the upper left corner of the first, `width` and `height` the size of each, and `marks` the things.
- A command that did nothing gives `{"tick":..,"error":".."}`.

## The same lines give the same game

Time only passes with `step` and `go`, however long the agent thinks. Random numbers start from a fixed seed, and settings of your own aren't read, so the same lines give the same answers. We compared Linux on x86-64 with a Mac on Apple silicon, over 7,000 ticks on each of six levels, and all answers were the same. So were maps and pictures, on four levels.

So an agent whose program can't stay open can write all its lines to a file, and play the file from the start for each move:

```bash
./bqagent e1m1 < moves.txt | tail -5
```

## Options

It takes the options of [the other games](command-line.md) that make sense without a screen: `--basedir`, `--game`, `--program`, `--command` and `--saves`. It writes nothing but the files of `picture`, unless `--saves` names a folder. Its own are:

| Option | |
|---|---|
| `--json` | Answer in JSON, a line each |
| `--mcp` | Be [an MCP server](#as-an-mcp-server). It can't be used with `--json` |
| `--all` | Tell also what a player couldn't know, for tests: `look` lists everything in the level with its place and health, and `map` shows what the player hasn't seen |
| `--seed NUMBER` | Other random numbers than usual |

It exits with 0 once there are no more lines or the game is over, 1 if it couldn't start, 2 if the command line makes no sense, and 3 if the game's program stopped with an error.
