# Horde

A complete mod for Quake, written in Blood: hold out for ten waves of monsters, alone or with friends. It runs in Quake itself, on id's own levels, and is made to stay within what the engine of 1996 can do.

The commands here are for the repository's root.

## Play it

It takes the registered version of Quake, since the original engine turns mods away without it. Compile the game:

```bash
blood build bqcc.main
./bqcc examples/horde/*.blood -o progs.dat
```

Put `progs.dat` in a new folder, `horde`, beside Quake's `id1`, and start the engine with `-game horde +map dm4`. Add `+skill 0` to `+skill 3` to choose how hard it is. For more players, start a server with `+coop 1` or `+deathmatch 1`: they're all on one side either way.

It works on any level. Those made for deathmatch, `dm1` to `dm6`, are the best, and `e1m1`, `e1m5` and `start` are good too. Monsters come in wherever a level has a place for players, or for a teleporter to lead. Doors are gone, so that nothing gets shut in.

- **Before each wave** there are 12 seconds to rest. Everything that was picked up comes back, and so does anybody who died.
- **Each wave** is bigger than the last and has worse in it, from rottweilers and grunts up to fiends. A shambler leads the fifth and the tenth, and may turn up in others from the eighth.
- **Getting through one** earns a gun, until there's the lot.
- **It's over** when nobody's left standing, or when the tenth wave is dead. The level then starts again.

A monster that can't find anybody for a while comes in again somewhere closer, so there's no hunting for the last one.

## Read it

| File | What's in it |
|---|---|
| [waves.blood](waves.blood) | The game itself: rests, waves, winning and losing. Start here |
| [kinds.blood](kinds.blood) | The seven kinds of monster, as tables |
| [monsters.blood](monsters.blood) | How they fight: one function for them all |
| [spots.blood](spots.blood) | Where everybody comes in |
| [player.blood](player.blood), [weapons.blood](weapons.blood), [items.blood](items.blood) | What players do, shoot and pick up |
| [combat.blood](combat.blood) | Damage |
| [level.blood](level.blood), [left_out.blood](left_out.blood) | What it does with the rest of a level |
| [defs.blood](defs.blood), [world.blood](world.blood) | The fields and globals, and `qc` standing in for the engine |

To change the game, start with `budget_for` and `reward_for` in [waves.blood](waves.blood), or `cost_of` and `first_wave` in [kinds.blood](kinds.blood).

## Within the first engine

- **It can't put texts together.** The builtin for that came later, so a `"${..}"` only appears inside a print, where `b2qc` passes the parts one by one.
- **It has room for one number as text at a time.** Each print has one at most.
- **It has 600 entities.** No more than 14 monsters are alive at once, and what's dead is cleared away.

[Tests](../../apps/bqcc/horde_tests.blood) check the first two in the QuakeC, and that it calls no builtin that came later. All ten waves have run in QuakeSpasm, over the first engine's protocol and with a script for a player. Nobody has tried the engine of 1996 itself yet.

## Test it

```bash
blood test examples/horde
```

These play all ten waves, on a flat floor without an engine. To see it on a real level, still without a screen, give [bqserver](../../apps/bqserver/README.md) a script of what the player does:

```bash
blood build bqserver.main
./bqserver play progs.dat id1/PAK1.PAK:maps/dm4.bsp script.txt
```
