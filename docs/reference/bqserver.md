[All pages](../README.md) / Reference

# bqserver: host and test

All commands and options of bqserver, which runs Quake's levels without a screen. The guides are [Run a server](../playing/server.md) and [Test a mod without a screen](../modding/testing.md).

## Commands

| Command | What it does |
|---|---|
| `bqserver serve MAP` | [Hosts a game](../playing/server.md#start-it) |
| `bqserver find [SERVER]...` | [Lists the games](#who-else-plays) that can be joined |
| `bqserver check FILE PAK [SECONDS]` | Plays every level in a PAK with a player who roams and fires, and says [which ones had faults](../modding/testing.md#look-for-faults-on-every-level) |
| `bqserver compare A B MAP\|PAK [SECONDS [SCRIPT]]` | [Says whether two programs play the same](../modding/testing.md#do-two-programs-play-the-same), and if not, where they first differ |
| `bqserver play FILE MAP [SCRIPT]` | Runs a level with a player that follows [a script](../modding/testing.md#play-a-level-by-a-script) |
| `bqserver map FILE MAP [SECONDS]` | Runs a level without a player |
| `bqserver demo DEMO\|PAK` | Says what's in recorded games, `.dem`, `.qwd` or `.mvd`, and whether all of it can be read |

`FILE`, `A` and `B` are a `progs.dat` or a game's `.pak`. `MAP` is a `.bsp` or `pak0.pak:maps/e1m1.bsp`. `map` runs a level for 10 seconds by default, and `check` plays each for 90. `map`, `play` and `check` exit with 1 if the program had faults.

## Options of `serve`

| Option | |
|---|---|
| `--deathmatch` | Everyone against everyone. Without it, they play together |
| `--players NUMBER` | How many can play, up to 16. The default is 8 |
| `--downloads` | Give players the level, its models and the game's `csprogs.dat` if they lack them. The files of the games that people buy [stay here](../../pkg/engine/README.md#what-a-guest-may-have) |
| `--name TEXT` | What lists of servers show |
| `--config FILE` | [A file of console commands](../playing/server.md#a-config-and-a-list-of-levels) to run first |
| `--command COMMAND` | One more of these, such as `'skill 2'`. It can be repeated |
| `--bans FILE` | Where to keep banned addresses, so that they stay out the next time too |
| `--program FILE` | The game's program, if it isn't the one beside the level |
| `--live FILE` | [Compile the game's code](../modding/live.md#on-a-server), or make the level of a `.map`, and go on with it after each change |
| `--protocol NUMBER` | 999 by default, 666 for other engines, or 15 for id's own Quake |
| `--address IP:PORT` | Where to listen, such as `127.0.0.1:26000` or `[::1]:26000` for this machine alone. By default that's every address, and with `0.0.0.0:26000` those of IPv4 alone |

While it runs, [it reads more commands](../playing/server.md#while-it-runs).

## How long a frame lasts

`sys_ticrate` says how many seconds go by from one frame of the game to the next, as in Quake. It starts at a 72nd of a second, `0.01388889`. QuakeSpasm's and Ironwail's servers start at `0.05`, which is 20 frames a second. Anything from `0.004` to `0.1` counts, and what's less or more is taken for the nearest of these. It can change while a game goes on, by a command, a config or the game's program.

```text
bqserver serve id1/pak0.pak:maps/e1m1.bsp --command 'sys_ticrate 0.05'
```

Longer frames need less of the computer and of the players' lines, and answer later. Some mods count on one length. This is what changes for them:

- **`StartFrame`, `PlayerPreThink` and `PlayerPostThink`** run once in each frame. What counts frames there, and not `time` or `frametime`, goes faster or slower.
- **A `think` comes once in each frame at most**, unless the program is [for version 7 or QuakeWorld](../../pkg/qcserver/README.md#held-against-ids-own-server). With `sys_ticrate 0.05`, one that asks for each hundredth of a second runs 20 times a second.
- **Jumps aren't as high with longer frames**, as in Quake: 44 units with 72 frames a second, 39 with 20 and 33 with 10. That holds for whatever leaps or is thrown, and for players of Quake's own protocol. Our own players and FTEQW's take [steps of their own](../../pkg/netserver/README.md#without-lag), so it changes nothing for them.

It only counts for `serve`. `check` and `play` always have 20 frames a second. A program that reads `sys_ticrate` in bqplay gets a 72nd of a second, which is right there too.

## Options of `play` and `compare`

| Option | |
|---|---|
| `play --saves DIR` | Where [the script can save games](../modding/testing.md#play-a-level-by-a-script) and load them from, and the program can write files |
| `compare --reload SECONDS` | [Save `B`'s game and load it again](../modding/testing.md#do-two-programs-play-the-same), so many seconds apart |

## Who else plays?

```text
$ bqserver find 127.0.0.1:26000 127.0.0.1:27500
127.0.0.1:26000        2 ms    1/8     Quake       e1m1        Ann's game
127.0.0.1:27500        2 ms    3/16    QuakeWorld  dm4         Arena
```

Each line has the address, how long the answer took, how many play, what the server speaks, its level and its name. Without an address, it asks everybody on your network at home who has IPv4. `--master SERVER` asks a master of QuakeWorld, and then each server that it knows.
