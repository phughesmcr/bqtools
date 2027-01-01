[All pages](../README.md) / Modding

# Make your first mod

How to make a small mod for Quake that has all the parts of a large one: pictures, a map, a line of game code that the map uses, and an archive that a player unpacks and starts. It's a room with a ledge that nobody can jump on, and a pad that throws you up there.

The parts are in [examples/hop](../../examples/hop/):

| File | |
|---|---|
| [pictures/](../../examples/hop/pictures) | Four textures, 64 by 64 pixels each |
| [hop.map](../../examples/hop/hop.map) | The room, for [TrenchBroom](https://trenchbroom.github.io) or another editor |
| [hop.qc](../../examples/hop/hop.qc) | What the pad does, in QuakeC |

You need Quake, or a game that takes its place, such as [LibreQuake](https://github.com/lavenderdotpet/LibreQuake). Here it's in `~/quake`, with a folder `id1` in it. You also need [the tools and the game](../install.md), and [the repository](https://github.com/phughesmcr/bqtools). The commands begin with `./`, as if the programs were in the folder that you're in. [Get the programs](../install.md#start-the-game-with-a-command) says what to write if they aren't. From the root of the repository, copy the mod to where you want to work on it:

```bash
cp -R examples/hop ~/hop
```

## 1. Pictures

A map takes its textures from a WAD, and [bqpack](../reference/bqpack.md#textures) makes one of a folder of pictures, in the 256 colours of Quake:

```bash
./bqpack make ~/hop/hop.wad ~/hop/pictures
```

`lamp1_fbr.png` becomes `lamp1`, which shines in the dark. The textures of a level that you have work too: `./bqpack make start.wad start.bsp`. But they belong to their authors.

## 2. The level

Open `~/hop/hop.map` in TrenchBroom, and move some walls. Then make a level of it:

```bash
./bqbsp ~/hop/hop.map            # the walls, as an engine wants them
./bqvis ~/hop/hop.bsp            # what can be seen from where
./bqlight ~/hop/hop.bsp --extra  # the light
```

If `bqbsp` says that the level has a hole, there's a gap between two walls. TrenchBroom can do these three steps by itself, and start the game: [how to set it up](../mapping/trenchbroom.md).

## 3. Game code

The map has a brush of the class `trigger_hop`. Quake knows no such thing, so [hop.qc](../../examples/hop/hop.qc) says what it is: a function with the name of the class, which the engine calls for each one in the map. It goes with the rest of the game's code, which id has published:

```bash
git clone https://github.com/id-Software/Quake-Tools ~/hop/id
cp ~/hop/hop.qc ~/hop/id/qcc/v101qc
echo hop.qc >> ~/hop/id/qcc/v101qc/progs.src
```

A mod is a folder beside `id1`, with its levels in `maps` and its code in `progs.dat`, or in `qwprogs.dat` as mods for QuakeWorld have it:

```bash
mkdir -p ~/quake/hop/maps
cp ~/hop/hop.bsp ~/hop/hop.lit ~/quake/hop/maps
./bqcc ~/hop/id/qcc/v101qc/progs.src -o ~/quake/hop/progs.dat
```

The warnings are about id's own code, and harmless. In the editor, any brush can become such a pad: make a `trigger_multiple` of it, and change its `classname` to `trigger_hop`. With the key `speed` it throws harder.

## 4. Play it

```bash
./bqplay -basedir ~/quake -game hop +map hop
```

Walk onto the pad, and keep going. Other engines take the same words, but for the `./bqplay`.

## 5. Hand it out

Players expect one folder, with everything in a PAK:

```bash
./bqpack make ~/quake/hop/pak0.pak ~/quake/hop progs.dat maps
./bqpack make ~/hop/hop.zip ~/quake hop/pak0.pak
```

`hop.zip` has `hop/pak0.pak` in it. A player unpacks it beside `id1`, and starts the engine with `-game hop +map hop`. If you change the level later, make the PAK again, or delete it while you work: in most engines, what's in it counts before the files beside it.

Id's code is under the GPL, so players have a right to your mod's QuakeC too: put it into the archive, or say where it is.

## Go on

- [Change the code while the game runs](live.md#the-code), and [an explosion while you play](effects.md).
- [Make your first level](../mapping/first-level.md) has more about maps, [Brushes](../mapping/brushes.md) what a texture and a class do to a brush, and [Lamps](../mapping/lamps.md) what a lamp can do.
- [Draw a status line of your own](first-csprogs.md) has the code for what's on the player's screen.
- [A mod in Blood](in-blood.md) has its code in Blood instead of QuakeC.
- [Test a mod without a screen](testing.md) plays its levels by a script, and [GitHub can do that](testing-on-github.md) each time you push. This mod's script is [hop.txt](../../examples/hop/hop.txt).
