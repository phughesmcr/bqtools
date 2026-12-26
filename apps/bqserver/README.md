# bqserver

Runs Quake's levels without a screen: monsters, physics, doors, weapons and players. With `serve`, others play there over a network. The game itself is a library, [qcserver](../../pkg/qcserver/README.md), which says how it differs from FTEQW. Another, [engine](../../pkg/engine/README.md), finds its files and takes it from level to level. A third, [serve](../../pkg/serve/README.md), is for players on other machines. This is the command around them.

The other commands are a test of the tools: a game that was compiled or translated should play the same as the original. They follow a script, and print what came of it.

```bash
blood build bqserver.main
```

| Command | What it does |
|---|---|
| `bqserver serve MAP` | Opens a game to others: see [below](#a-server-to-play-on) |
| `bqserver map FILE MAP [SECONDS]` | Runs a level without a player |
| `bqserver play FILE MAP [SCRIPT] [--saves DIR]` | Runs a level with a player that follows a script |
| `bqserver check FILE PAK [SECONDS]` | Runs every level in a PAK, several at once, and says which ones had faults |
| `bqserver compare A B MAP\|PAK [SECONDS [SCRIPT]] [--reload SECONDS]` | Says whether two programs play the same, and if not, where they first differ |
| `bqserver find [SERVER]...` | Lists the games that can be joined: see [below](#who-else-plays) |
| `bqserver demo DEMO\|PAK` | Says what's in recorded games, `.dem`, `.qwd` or `.mvd`, and whether all of it can be read |

`FILE`, `A` and `B` are a `progs.dat` or a game's `.pak`, and `MAP` is a `.bsp` or `pak0.pak:maps/e1m1.bsp`. A script has a step on each line, with the time in seconds first:

```text
skill 2
0.2 impulse 9
0.5 forward 400
1 turn 0 90
2 fire 1
6 changelevel e1m2
12 quit
```

Lines without a time come first, as they run before the first level. That is the place for rules, such as `horde 1` for the horde mode of the rerelease's programs. A control with the wrong numbers stops the command, which says which line it is. Any other word is a command for the console, and one that nobody knows is printed, as a `play` or `compare` in which nothing moves may only have a misspelled script.

With `--saves DIR`, a script can also have `3 save NAME` and `9 load NAME`, for saved games in that folder. A save that another engine made works too: see [qcserver](../../pkg/qcserver/README.md#saved-games). A `save` that comes from the program itself isn't followed. What the program writes with `fopen` goes into `data` in the same folder, and without one it can only read. For programs it's always midnight on the first day of 1970, so that each run comes to the same.

`play` prints what the game tells the player, with the words of the rerelease's English file if the game has that. `compare` leaves them out, as it's about what the programs send.

`map`, `play` and `check` exit with status 1 if the program had faults.

In a script there is room for one player, or up to 16 after `maxplayers`, from the next level on.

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

Players join from [bqwindow](../bqwindow/README.md), [bqclient](../bqclient/README.md#with-others), QuakeSpasm or FTEQW with `connect ADDRESS` in their console, and need the same game files. In ours and in FTEQW you move without lag, [however far away the server is](../../pkg/serve/README.md#without-lag). In FTEQW, give the port too: `connect ADDRESS:26000`. Over the internet, your router has to pass on UDP port 26000.

It runs [Hexen II](../../pkg/serve/README.md#hexen-ii) too, from a level such as `data1/pak0.pak:maps/demo1.bsp`. Our own clients and FTEQW can join that, and QuakeSpasm can't.

| Option | |
|---|---|
| `--deathmatch` | Everyone against everyone. Without it, they play together |
| `--players NUMBER` | How many can play: 8, or up to 16 |
| `--downloads` | Players who lack the level, its models or the game's `csprogs.dat` get them from here. That works with FTEQW and our own clients, and [id's own files stay](../../pkg/engine/README.md#what-a-guest-may-have). `sv_downloads 0` ends it |
| `--name TEXT` | What lists of servers show |
| `--config FILE` | A file of console commands to run first: see [below](#a-config-and-a-list-of-levels) |
| `--command COMMAND` | One more of these, such as `'skill 2'` or `'fraglimit 20'`. It can be repeated |
| `--bans FILE` | Where to keep the addresses that are banned, so that they stay out the next time too |
| `--program FILE` | The game's program, if it isn't the one beside the level |
| `--protocol NUMBER` | 999, or 666 for other engines and 15 for id's own Quake |
| `--address IP:PORT` | Where to listen, such as `127.0.0.1:26000` for this machine alone |

While it runs, it reads commands: `status`, `say`, `kick`, `ban`, `map`, `changelevel`, `maps`, any setting, and `quit`. `help` has the list, and `kick "Ann" Good night` says why. Players can't use any of these: [serve](../../pkg/serve/README.md#players-are-strangers) says what they can do.

`serverinfo NAME VALUE` says more about the game to everyone, such as `serverinfo admin Ann`, and `localinfo NAME VALUE` only to the game's program. Alone, each lists what there is.

On the internet, `--command 'sv_antilag 2'` makes shots [hit what the shooter saw](../../pkg/serve/README.md#shots-at-what-the-shooter-saw). It's up to the game's program at first, and id's doesn't ask for it.

With QuakeWorld's protocol, others can come [to watch](../../pkg/serve/README.md#those-who-only-watch), such as with `spectator 1` in FTEQW. `maxspectators` says how many: 8 at first. `status` lists them, and `kick` and `ban` work on them too.

It runs 72 frames a second, and rests while nobody plays. With two players on e1m1, it took about 1% of a core of an M4 Pro, and 58 MB. If both move without lag, it's 3%.

- **A level that's missing doesn't end the game.** Everyone stays where they are, and starts over if the level was at its end.
- **A ban is for an address**, so it can hit others in the same house. It lasts until the server ends, or for good with `--bans`.
- **It isn't on any public list of servers**, and answers those who ask it directly.

### A config and a list of levels

```text
// dm.cfg
fraglimit 20; timelimit 15
maps dm2 dm3 dm4 dm6
password "for friends"
rcon_password "a long one that nobody guesses"
```

`bqserver serve id1/pak1.pak:maps/dm2.bsp --deathmatch --config dm.cfg` runs this at the start. Settings of the game come before the first level, and the server's own commands after it. A mod's `server.cfg` doesn't run by itself, as it would in FTEQW: it's for somebody else's server.

With `maps`, the levels take turns whenever a game ends. `map` and `changelevel` that you type go where they say, `restart` and `samelevel 1` stay on the level, and `maps off` goes where the game does.

`in 60 map e1m1` does something later, such as `in 3500 "say One minute left"`. It goes by the clock on the wall, whether anybody plays or not, and on whatever level that is.

### A game among friends

With a `password`, only those can play who know it, and with a `spectator_password` only those can watch. `password ""` lets everybody in again. In our own clients, players say `password "for friends"; connect ADDRESS`, and in FTEQW and other clients of QuakeWorld the same. For watching, those have `spectator WORD`.

- **It keeps strangers out, and no more.** The word goes over the network as it is, so take one that you use for nothing else. Those who are in already stay.
- **Not everybody can say one.** Quake's own protocol has no way to, and QuakeSpasm none either. FTEQW and our clients can, in both protocols.
- **Lists of servers show `needpass`**: 1 if players need one, 2 if those who watch do, and 3 for both.

### From elsewhere

With an `rcon_password`, whoever knows it can run the server from another machine. That works in FTEQW and in our own clients: `rcon_password "..."` and then `rcon status` or `rcon map dm3`. There's no `rcon` until you set one.

- **The password doesn't go over the network**, only a sum over it, the time and the command. FTEQW and ezQuake know that as `cl_crypt_rcon`, which is on at first, and a password in plain letters is refused. The command and the answer can be read on the way.
- **An order counts once.** Somebody who has listened can't send it again, nor change it. The clocks of the two machines may be a minute apart.
- **Nobody hears what was wrong**, or whether there's an `rcon` at all. The answer is always the same, and never longer than the question.
- **It looks at ten wrong tries a second**, after a first fifty, whoever sends them. More than that, and it hears nobody for a moment, the owner neither. What you type at the server always counts.
- **Choose a long password.** Somebody who has listened can try words at home, as fast as their machine goes. It needs 8 letters at least. In a config, others on the machine don't see it, as they would see a `--command`.
- **Passwords can only be changed at the server itself**, all three of them. Programs of games can't read them.

## Who else plays?

```text
$ bqserver find 127.0.0.1:26000 127.0.0.1:27500
127.0.0.1:26000        2 ms    1/8     Quake       e1m1        Ann's game
127.0.0.1:27500        2 ms    3/16    QuakeWorld  dm4         Arena
```

Each line has the address, how long the answer took, how many play, what the server speaks, its level and its name. Without an address, it asks everybody on your network at home. `--master SERVER` asks a master of QuakeWorld, and then each server that it knows. [browser](../../pkg/browser/README.md) does the search.

## Do two programs play the same?

`compare` plays a level with program `A` and with program `B` side by side, and compares them after every frame. The first difference ends the level. Here both are version 1.01 of id's game, but in `b.dat` an ogre's grenade does 41 damage instead of 40. There are no ogres on e1m1:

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

Each level runs for `SECONDS` (300 by default) without a player, and again with one. That player follows `SCRIPT` to its end. Without a script it roams for `SECONDS`, fires every weapon, dies and starts over: see [cli/tour.blood](cli/tour.blood). The exit status is 0 if all levels are the same, and 1 if not. A level that neither program can start counts as not the same.

`--reload SECONDS` saves the game of `B` that often, and goes on from the save in a new game. With the same program twice, that shows whether a saved game goes on as it would have.

It compares what an engine can see:

- sounds, prints, messages, particles and other events, in order
- faults, and what the program prints on the console
- the level that the game wants next, and its counts of monsters and secrets
- the engine's fields of every entity: strings by their text, and functions by name if both programs have those names

The programs may differ in everything else, such as the order of their definitions, their own globals and fields, and functions that only one of them has. A few differences don't show:

- Code that doesn't run isn't compared. In id's game the roaming player reaches about 9 functions in 10, over all levels.
- The order of the lines that a program prints on the console in one frame isn't compared, as `eprint` lists fields in the order that the program defines them.
- A field of the game's own only counts once it changes something else.
- When a function has a name that the other program doesn't know, it's enough that both have set one.
