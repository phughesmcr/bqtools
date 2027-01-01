[All pages](../README.md) / Modding

# Change an explosion while you play

A text file says what a mod's explosions, smoke and sparks look like. bqplay shows a change to it with the next explosion, a moment after you save it. The game goes on meanwhile, and you need no pictures and no code.

You need [the game](../install.md) and Quake, or a game that takes its place, such as [LibreQuake](https://github.com/lavenderdotpet/LibreQuake). Here it's in `~/quake`, with a folder `id1` in it, and [`./bqplay`](../install.md#start-the-game-with-a-command) is the game.

## 1. The file

A mod is a folder beside `id1`. For an effect it needs only one file, `effectinfo.txt`:

```bash
mkdir ~/quake/mymod
```

Put this into `~/quake/mymod/effectinfo.txt`:

```text
effect TE_EXPLOSION
countabsolute 20
type static
picture fire
size 8 16
sizeincrease 60
alpha 200 256 500
velocityjitter 120 120 120
```

`TE_EXPLOSION` is what Quake calls its explosion, so this shows wherever a rocket or a grenade goes off. It's 20 balls of fire, which fly apart at up to 120 units a second. They grow, and are gone in half a second.

## 2. Play it

```bash
./bqplay -basedir ~/quake -game mymod +map e1m1 +live
```

`live` watches the file. In a game that already runs, type it into the console, which opens with the key left of the 1. There, these two help as well. The first gives you a rocket launcher and all else, and with the second you can shoot at a wall beside you:

```text
impulse 9
god
```

Now fire a rocket at a wall. The ball in the middle of the fire is Quake's own picture. The game's code puts it there, so it stays until a mod changes that code.

## 3. Change it

Leave the game open, and add a line after `picture fire`:

```text
color 0x40FF40 0x20A0FF
```

Save, and fire again: the fire is green and blue. The console says how long that took: `effectinfo.txt: read in 0.3 ms, shown 22.4 after the save`.

An effect can have several kinds of particles. Add smoke at the end of the file, after an empty line and under the same name:

```text
effect TE_EXPLOSION
countabsolute 8
type alphastatic
picture smoke
lit
color 0x404040 0x909090
size 6 10
sizeincrease 40
alpha 200 256 140
velocityjitter 60 60 60
velocityoffset 0 0 30
```

`static` adds its light to what's behind it, as fire does, and `alphastatic` covers it, as smoke does. `lit` makes it dark in a dark place. The third number of `alpha` says how much of 256 goes in a second: with 140 this smoke stays for about one and a half. [All the words](../reference/effect-files.md) are on a page of their own.

## 4. Make a mistake

Write `siez 6 10` for `size 6 10`, and save. This shows in a corner of the screen until you put it right:

```text
effectinfo.txt: line 17: nothing here knows "siez"
```

Meanwhile the game goes on with the effects as they were before.

## 5. A name of your own

Effects with other names show where the game's code asks for them. This one is a puff of smoke at the muzzle of the rocket launcher. Add it to the file:

```text
effect my_puff
countabsolute 12
type alphastatic
picture smoke
lit
color 0xA0A0A0 0xE0E0E0
size 2 4
sizeincrease 30
alpha 200 256 300
velocitymultiplier 1
velocityjitter 40 40 40
airfriction 3
```

The code is QuakeC, and id has published Quake's. Get it, and start the game with it:

```bash
git clone https://github.com/id-Software/Quake-Tools ~/id
```

```bash
./bqplay -basedir ~/quake -game mymod +map e1m1 --live ~/id/qcc/v101qc/progs.src
```

`--live` watches the code and the effects. At the end of `~/id/qcc/v101qc/defs.qc`, say what the engine can do:

```c
float(string name) particleeffectnum = #335;
void(float effect, vector place, vector velocity, float count) pointparticles = #337;
```

And in `weapons.qc`, make this the last line of `W_FireRocket`, before its `};`:

```c
	pointparticles (particleeffectnum ("my_puff"), missile.origin + v_forward*24, v_forward*150, 1);
```

Save both, and fire. `particleeffectnum` finds the effect by its name, and `pointparticles` shows it at a place. The velocity is the third value, and `velocitymultiplier 1` has the smoke take all of it along.

An engine from 1996 stops at such a call. So a mod for all engines asks first, once in each level, as [horde](../../examples/horde/effects.blood) does. That one is in Blood, where the two functions have the same names. FTEQW finds the effect as `effectinfo.my_puff`, which works here too. DarkPlaces wants `my_puff`.

When you're done, [compile the program](first-mod.md#3-game-code) into the mod's folder. The effects need nothing else: players get the file with the rest of the mod.

## What's live

- **`effectinfo.txt`**, that of a level, `maps/NAME_effectinfo.txt`, and FTEQW's `particles/NAME.cfg`.
- **Their pictures**: a sheet such as `particles/particlefont.tga`, the list of what's where on it, and the pictures that a `.cfg` names. Save one in your picture editor, and the next effect has it.
- **A new file** counts as well, and one that you delete is gone.
- **What flies already** stays as it began, and marks on walls stay too.
- **A file beside an archive** counts before one of the same name inside it, so you can try a change without packing.
- **`live off`** ends all that.

## Without Quake

[Horde](../../examples/horde/README.md), our own small game, has [effects of its own](../../examples/horde/effectinfo.txt) for explosions, bursting boilers and what you pick up. With [the repository](../building.md):

```bash
sh examples/horde/make.sh
```

```bash
./bqplay horde/maps/start.bsp --live examples/horde
```

Then change `horde/effectinfo.txt`, the copy in the folder of the game. Its smoke has a word that yours lacks: with `soft` it ends softly at walls and floors, and isn't cut off by them.

## Go on

- [Effect files](../reference/effect-files.md) has every word.
- [Our own look for Quake](../../pkg/look/quake.blood) is such a file too. Copy from it what you like.
- [Change the code while the game runs](live.md) does the same for QuakeC and Blood.
