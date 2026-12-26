# A mod, from nothing

A small mod for Quake that has all the parts of a large one: pictures, a map, a line of game code that the map uses, and an archive that a player unpacks and starts. It's a room with a ledge that nobody can jump on, and a pad that throws you up there.

| File | |
|---|---|
| [pictures/](pictures) | Four textures, 64 by 64 pixels each |
| [hop.map](hop.map) | The room, for [TrenchBroom](https://trenchbroom.github.io) or another editor |
| [hop.qc](hop.qc) | What the pad does, in QuakeC |

You need Quake, or a game that takes its place, such as [LibreQuake](https://github.com/lavenderdotpet/LibreQuake). Here it's in `~/quake`, with a folder `id1` in it. Build the tools from the root of the repository, and copy the mod to where you want to work on it:

```bash
for app in bqpack bqbsp bqvis bqlight bqcc bqwindow; do blood build $app.main; done
cp -R examples/hop ~/hop
```

## 1. Pictures

A map takes its textures from a WAD, and [bqpack](../../apps/bqpack/README.md#textures) makes one of a folder of pictures, in the 256 colours of the game:

```bash
./bqpack make ~/hop/hop.wad ~/hop/pictures --game-folder ~/quake/id1
```

`lamp1_fbr.png` becomes `lamp1`, which shines in the dark. The textures of a level that you have work too: `./bqpack make start.wad start.bsp`. But they belong to whoever drew them.

## 2. The level

Open `~/hop/hop.map` in TrenchBroom, and move some walls. Then make a level of it:

```bash
./bqbsp ~/hop/hop.map            # the walls, as an engine wants them
./bqvis ~/hop/hop.bsp            # what can be seen from where
./bqlight ~/hop/hop.bsp --extra  # the light
```

If `bqbsp` says that the level has a hole, there's a gap between two walls. TrenchBroom can do these three steps by itself, and start the game: [how to set it up](../../apps/bqbsp/README.md#from-trenchbroom).

## 3. Game code

The map has a brush of the class `trigger_hop`. Quake knows no such thing, so [hop.qc](hop.qc) says what it is: a function with the name of the class, which the engine calls for each one in the map. It goes with the rest of the game's code, which id has published:

```bash
git clone https://github.com/id-Software/Quake-Tools ~/hop/id
cp ~/hop/hop.qc ~/hop/id/qcc/v101qc
echo hop.qc >> ~/hop/id/qcc/v101qc/progs.src
```

A mod is a folder beside `id1`, with its levels in `maps` and its code in `progs.dat`:

```bash
mkdir -p ~/quake/hop/maps
cp ~/hop/hop.bsp ~/hop/hop.lit ~/quake/hop/maps
./bqcc ~/hop/id/qcc/v101qc/progs.src -o ~/quake/hop/progs.dat
```

The warnings are about id's own code, and harmless. In the editor, any brush can become such a pad: make a `trigger_multiple` of it, and change its `classname` to `trigger_hop`. With the key `speed` it throws harder.

## 4. Play it

```bash
./bqwindow -basedir ~/quake -game hop +map hop
```

Walk onto the pad, and keep going. [bqwindow](../../apps/bqwindow/README.md) is our own engine. Others take the same words, but for the `./bqwindow`.

## 5. Hand it out

Players expect one folder, with everything in a PAK:

```bash
./bqpack make ~/quake/hop/pak0.pak ~/quake/hop progs.dat maps
./bqpack make ~/hop/hop.zip ~/quake hop/pak0.pak
```

`hop.zip` has `hop/pak0.pak` in it. A player unpacks it beside `id1`, and starts the engine with `-game hop +map hop`. If you change the level later, make the PAK again, or delete it while you work: in most engines, what's in it counts before the files beside it.

Id's code is under the GPL. So whoever gets the mod may have its QuakeC too: put it into the archive, or say where it is.

## Go on

- [What a texture and a class do to a brush](../../pkg/mapc/README.md#what-a-brush-is), and [what a lamp can do](../../pkg/light/README.md).
- [horde](../horde/README.md) is a mod whose code is in Blood instead of QuakeC.
- [bqserver](../../apps/bqserver/README.md) plays a level by a script, to test a mod without a screen.
