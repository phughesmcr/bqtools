# bqserver

Runs Quake's levels without a screen. It does two things: it hosts a game for others, and it tests a mod by playing its levels.

```bash
blood build bqserver.main
```

| Command | What it does |
|---|---|
| `bqserver serve MAP` | [Hosts a game](#a-server-to-play-on) |
| `bqserver find [SERVER]...` | [Lists the games](#who-else-plays) that can be joined |
| `bqserver check FILE PAK [SECONDS]` | Runs every level in a PAK, and says which ones had faults |
| `bqserver compare A B MAP\|PAK [SECONDS [SCRIPT]]` | [Says whether two programs play the same](#do-two-programs-play-the-same), and if not, where they first differ |
| `bqserver play FILE MAP [SCRIPT]` | Runs a level with a player that follows [a script](#a-script) |
| `bqserver map FILE MAP [SECONDS]` | Runs a level without a player |
| `bqserver demo DEMO\|PAK` | Says what's in recorded games, `.dem`, `.qwd` or `.mvd`, and whether all of it can be read |

`FILE`, `A` and `B` are a `progs.dat` or a game's `.pak`. `MAP` is a `.bsp` or `pak0.pak:maps/e1m1.bsp`. `map` and `check` run a level for 10 seconds by default. `map`, `play` and `check` exit with 1 if the program had faults.

## A server to play on

```text
$ bqserver serve id1/pak0.pak:maps/e1m1.bsp
e1m1 is open to 8 players on 0.0.0.0:26000. Type help for the commands.
somebody joins from 192.168.1.20:52793
Ann entered the game
status
level    e1m1
#1       Ann, 0 frags, 0 minutes, 192.168.1.20:52793
```

Players type `connect ADDRESS` in [our programs](../../PLAYING.md#with-others) or in QuakeSpasm, and `connect ADDRESS:26000` in FTEQW. They need the same game files. Over the internet, your router has to pass on UDP port 26000. In ours and in FTEQW, players [move at once](../../pkg/serve/README.md#without-lag), however far away the server is.

[Hexen II](../../pkg/serve/README.md#hexen-ii) works too, from a level such as `data1/pak0.pak:maps/demo1.bsp`. Only our own programs and FTEQW can join that.

| Option | |
|---|---|
| `--deathmatch` | Everyone against everyone. Without it, they play together |
| `--players NUMBER` | How many can play, up to 16. The default is 8 |
| `--downloads` | Give players the level, its models and the game's `csprogs.dat` if they lack them. The files of the games that people buy [stay here](../../pkg/engine/README.md#what-a-guest-may-have) |
| `--name TEXT` | What lists of servers show |
| `--config FILE` | [A file of console commands](#a-config-and-a-list-of-levels) to run first |
| `--command COMMAND` | One more of these, such as `'skill 2'`. It can be repeated |
| `--bans FILE` | Where to keep banned addresses, so that they stay out the next time too |
| `--program FILE` | The game's program, if it isn't the one beside the level |
| `--live FILE` | [Compile the game's code](#code-that-changes), and go on with it after each change |
| `--protocol NUMBER` | 999 by default, 666 for other engines, or 15 for id's own Quake |
| `--address IP:PORT` | Where to listen, such as `127.0.0.1:26000` for this machine alone |

While it runs, it reads commands. `help` lists them: `status`, `say`, `kick`, `ban`, `map` and more, and any setting. Players can't use them.

- **Watching** is open to 8 others by default, and `maxspectators` changes that. FTEQW and our own programs can.
- **`sv_antilag 2`** makes shots [hit what the shooter saw](../../pkg/serve/README.md#shots-at-what-the-shooter-saw). That's worth it over the internet. By default it's up to the game's program, and id's doesn't ask for it.
- **`serverinfo NAME VALUE`** says more about the game to everyone. `localinfo NAME VALUE` says it only to the game's program.
- **A ban is for an address**, so it can hit others in the same house. It ends with the server, unless `--bans` keeps it.
- **A level that's missing doesn't end the game.** Everyone stays where they are.
- **It isn't on any public list of servers.** It answers those who ask it directly.

### Code that changes

```text
$ bqserver serve id1/pak0.pak:maps/e1m1.bsp --live mod/progs.src
mod/weapons.qc:1308:23: error: expected a value, found `;`
progs.dat: compiled in 15.1 ms, moved in 5.1, in the game 68.0 after the save
```

With `--live`, or `live FILE` while it runs, everyone plays on with the new code each time that you save a file of it. The times are in milliseconds. `live off` ends that, and [the manual](../../PLAYING.md#for-those-who-write-mods) has more. The `csprogs.dat` that players run on their own machines doesn't change like this.

### A config and a list of levels

```text
// dm.cfg
fraglimit 20; timelimit 15
maps dm2 dm3 dm4 dm6
password "for friends"
rcon_password "a long one that nobody guesses"
```

`bqserver serve id1/pak1.pak:maps/dm2.bsp --deathmatch --config dm.cfg` runs this at the start. A mod's own `server.cfg` doesn't run by itself, as it would in FTEQW, since it was written for somebody else's server.

With `maps`, the levels take turns whenever a game ends. `restart` and `samelevel 1` stay on the level, and `maps off` goes where the game does. `in 60 map e1m1` does something later, by the clock on the wall.

### A game among friends

With a `password`, only those who know it can play. With a `spectator_password`, only those who know it can watch. `password ""` lets everybody in again.

Players say `password "for friends"; connect ADDRESS`, in our programs, FTEQW and other clients of QuakeWorld. QuakeSpasm can't, since Quake's own protocol has no way to. Lists of servers show `needpass`: 1 for playing, 2 for watching, 3 for both.

The word goes over the network as it is, so take one that you use for nothing else.

### From elsewhere

With an `rcon_password`, anyone who knows it can run the server from another machine, with FTEQW or our own programs: `rcon_password "..."`, and then `rcon status` or `rcon map dm3`. Without one there's no `rcon`.

- **The password doesn't go over the network**, only a sum over it, the time and the command. FTEQW and ezQuake do the same with `cl_crypt_rcon 1`, their default. A password in plain letters is refused. Others can read the command and the answer.
- **An order counts once**, so somebody who has listened can't send it again. The clocks of the two machines may be a minute apart.
- **A wrong password gets the same answer** as no `rcon` at all.
- **It looks at ten wrong tries a second**, after a first fifty. More than that, and it hears nobody for a moment, you neither. What you type at the server always counts.
- **It needs 8 letters at least.** Take more, since somebody who has listened can try words at home. Put it in a config, as others on the machine can see a `--command`.
- **All three passwords can only be changed at the server itself.** Games' programs can't read them.

## Who else plays?

```text
$ bqserver find 127.0.0.1:26000 127.0.0.1:27500
127.0.0.1:26000        2 ms    1/8     Quake       e1m1        Ann's game
127.0.0.1:27500        2 ms    3/16    QuakeWorld  dm4         Arena
```

Each line has the address, how long the answer took, how many play, what the server speaks, its level and its name. Without an address, it asks everybody on your network at home. `--master SERVER` asks a master of QuakeWorld, and then each server that it knows.

## A script

A script has a step on each line, with the time in seconds first:

```text
skill 2
0.2 impulse 9
0.5 forward 400
1 turn 0 90
2 fire 1
6 changelevel e1m2
12 quit
```

- **The controls** are `forward`, `side`, `up`, `look PITCH YAW`, `turn PITCH YAW`, `fire`, `jump` and `impulse`. `fire 0` lets go.
- **Any other word** is a command for the console. One that nobody knows is printed, as you may have misspelled it.
- **Lines without a time** come first, and run before the first level. That's the place for rules, such as `horde 1`, and for `maxplayers`.
- **Saved games** need `--saves DIR`. Then `3 save NAME` and `9 load NAME` work, also with [saves of other engines](../../pkg/qcserver/README.md#saved-games). What the program writes goes into `DIR/data`.

Each run comes to the same: for programs it's always midnight on the first day of 1970.

## Do two programs play the same?

`compare` plays a level with two programs side by side, and compares them after every frame. The first difference ends the level. Here both are version 1.01 of id's game, but in `b.dat` an ogre's grenade does 41 damage instead of 40. There are no ogres on e1m1:

```text
$ bqserver compare a.dat b.dat pak0.pak:maps/e1m1.bsp
e1m1                the same alone (185 events); the same with a player (3540 events)
$ bqserver compare a.dat b.dat pak0.pak:maps/e1m2.bsp
e1m2                the same alone (820 events); different with a player after 5.15 seconds, at time 6.35 on e1m2
  entity 216 (monster_army), health
    A  5.0
    B  4.0
bqserver: 0 of 1 levels play the same
```

Each level runs for `SECONDS`, 300 by default, without a player, and again with one. That player follows `SCRIPT`. Without a script it roams, fires every weapon, dies and starts over. The exit status is 0 only if all levels are the same.

`--reload SECONDS` saves the game of `B` that often, and goes on from the save. With the same program twice, that shows whether a saved game goes on as it would have.

It compares what an engine can see: sounds, prints, messages and other events in order, faults, the next level, the counts of monsters and secrets, and the engine's fields of every entity.

The programs may differ in everything else, such as their own globals and fields. These differences don't show:

- Code that doesn't run isn't compared. In id's game the roaming player reaches about 9 functions in 10, over all levels.
- The order of the lines on the console within one frame isn't compared.
- A field of the game's own only counts once it changes something else.
- If a function's name is in only one of the programs, it's enough that both have set one there.
