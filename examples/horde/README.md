# Horde

A complete mod for Quake, written in Blood: hold out for ten waves of machines, alone or with friends. It also runs in other engines for Quake, on id's own levels, and is made to stay within what the engine of 1996 can do.

The commands here are for the repository's root.

## Play it without Quake

`bqplay` offers it to whoever has no Quake: press Enter on the first page. With a Quake it's in the menu under **Mods**. The downloads have it beside the program. From the source, one command makes it, and the folder `horde` that comes out is a whole game: the program, and an old foundry at dusk as its first level.

```bash
sh examples/horde/make.sh
./bqplay
```

None of what it looks and sounds like is from another game: [mason](../mason/README.md) builds the level, and [forge](../forge/README.md) makes the textures, the models and the sounds. The sounds are mixed from [recordings that people gave away](../forge/recordings/CREDITS.md). Change a number there, and run `make.sh` again. Five files of horde's code follow Quake's own, which is under the GPL, and say so in their first lines. [b_bh25.map](b_bh25.map) and [b_shell0.map](b_shell0.map) are the boxes of health and shells, as each is a small level in Quake.

## Play it with Quake

It takes the registered version of Quake, since the original engine turns mods away without it. Make the game as above, put its folder `horde` beside Quake's `id1`, and start the engine with `-game horde +map dm4`. Add `+skill 0` to `+skill 3` to choose how hard it is. For more players, start a server with `+coop 1` or `+deathmatch 1`: they're all on one side either way.

It works on any level. Those made for deathmatch, `dm1` to `dm6`, are the best, and `e1m1`, `e1m5` and `start` are good too. Machines come in wherever a level has a place for players, or for a teleporter to lead. Doors are gone, so that nothing gets shut in.

- **Before each wave** there are 12 seconds to rest. Everything that was picked up comes back, and so does anybody who died.
- **Each wave** is bigger than the last and has worse in it, from stokers with their shovels up to casters, which throw what's in the crucible on their back. A drop-hammer leads the fifth and the tenth, and may turn up in others from the eighth.
- **Getting through one** earns a gun, until there's the lot.
- **It's over** when nobody's left standing, or when the tenth wave is dead. The level then starts again.

A machine that can't find anybody for a while comes in again somewhere closer, so there's no hunting for the last one.

With [our own engine](../../docs/README.md#playing), that's `./bqplay -game horde +map e1m1`, and with `--live examples/horde` it takes the code from here. Change one of these files while you play, and the game [goes on with it](../../docs/modding/live.md). [On a level of ours](../../docs/modding/live.md#the-code), that takes no files of Quake's.

## Read it

| File | What's in it |
|---|---|
| [waves.blood](waves.blood) | The game itself: rests, waves, winning and losing. Start here |
| [kinds.blood](kinds.blood) | The five kinds of machine, as tables |
| [monsters.blood](monsters.blood) | How they fight: one function for them all |
| [spots.blood](spots.blood) | Where everybody comes in |
| [ways.blood](ways.blood) | How machines find the stairs, in a level that shows them |
| [player.blood](player.blood), [weapons.blood](weapons.blood), [items.blood](items.blood) | What players do, shoot and pick up |
| [combat.blood](combat.blood), [bursts.blood](bursts.blood), [sparks.blood](sparks.blood) | Damage, how a machine comes apart, and what flies off it |
| [effects.blood](effects.blood), [effectinfo.txt](effectinfo.txt) | When its effects show, and what they look like |
| [foundry.blood](foundry.blood) | What only a level made for it has: metal that pours, and slag that drifts |
| [takes.blood](takes.blood) | Sounds that come often, and how often they may |
| [level.blood](level.blood), [left_out.blood](left_out.blood) | What it does with the rest of a level |
| [defs.blood](defs.blood) | The fields and globals, with those marked that players' machines get |
| [hud.blood](hud.blood) | What a player reads in the corner, drawn by their own machine |

To change the game while you play it, start with the constants at the top of [monsters.blood](monsters.blood), [waves.blood](waves.blood) and [level.blood](level.blood). What an explosion looks like is in [effectinfo.txt](effectinfo.txt), and [a guide](../../docs/modding/effects.md) shows how to change that. Then there are `budget_for` and `reward_for` in [waves.blood](waves.blood), and `Kind.cost` and `Kind.first_wave` in [kinds.blood](kinds.blood).

## Within the first engine

- **It can't put texts together.** The builtin for that came later, so a `"${..}"` only appears inside a print, where bqcc passes the parts one by one.
- **It has room for one number as text at a time.** Each print has one at most.
- **It has no effects by name.** Horde asks first whether the engine does, and otherwise shows dust, as Quake does.
- **It runs nothing on the player's machine.** The lines in the corner are [a program of their own](../../docs/modding/in-blood.md#what-a-players-machine-shows), `csprogs.dat`, which such an engine never looks for.
- **It has 600 entities.** No more than 14 machines are alive at once, and what's dead is cleared away.

[Tests](../../pkg/qcc/horde_tests.blood) check the first two in the QuakeC, and that it calls no builtin that came later but for those of the effects, and two that only an engine with programs for players asks for. [Its own](horde_tests.blood) check that an engine without effects is never asked for one. All ten waves have run in QuakeSpasm, over the first engine's protocol and with a script for a player. In FTEQW a script won the first three waves in the foundry, though it couldn't be hurt. Every gun fired there, and the lifts of three of id's levels carried a player. That was before its guns were structs. Since then its first wave has run in FTEQW, with the lines in the corner. Compiled by `fteqcc` from the QuakeC that `bqcc` writes, it plays the same. Nobody has tried the engine of 1996 itself yet.

## Test it

```bash
blood test examples/horde
```

These play all ten waves, on a flat floor without an engine. To see it on a level, still without a screen, give [bqserver](../../apps/bqserver/README.md) a script of what the player does. This takes no Quake, as [arena.map](arena.map) is a small level to test and [to learn with](../../docs/mapping/first-level.md), and [arena.txt](arena.txt) a script:

```bash
blood build bqcc.main
blood build bqbsp.main
blood build bqvis.main
blood build bqlight.main
blood build bqserver.main
./bqcc examples/horde/*.blood -o progs.dat
./bqbsp examples/horde/arena.map -o arena.bsp && ./bqvis arena.bsp && ./bqlight arena.bsp
./bqserver play progs.dat arena.bsp examples/horde/arena.txt
```

The player gets a few of them before they get the player. The level's walls are chequered here, as only `make.sh` puts a WAD with its textures beside the map.

To check that it still does what it should, give bqagent [waves.txt](waves.txt). It [fails if the first wave doesn't go as it should](../../docs/reference/bqagent.md#scripts):

```bash
blood build bqagent.main
./bqagent arena.bsp --program progs.dat --script examples/horde/waves.txt
```
