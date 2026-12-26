# bqbsp

This turns the `.map` from an editor into a level for Quake, Hexen II, Half-Life or Quake II, and says what's in it and what's wrong with it, such as a hole. With two more tools, the level has its light and is fast to draw. From the root of the repository:

```bash
blood build bqbsp.main
blood build bqvis.main
blood build bqlight.main
./bqbsp room.map            # makes room.bsp
./bqvis room.bsp            # what can be seen from where
./bqlight room.bsp --extra  # the light
```

The three take the places of `qbsp`, `vis` and `light`, in [TrenchBroom](#from-trenchbroom) as in a [script for ericw-tools](#old-profiles-and-scripts), whose options they know. If you've never made a mod, [this one](../../examples/hop/README.md) goes from an empty folder to an archive that others can play.

This is what `bqbsp` says:

```text
$ ./bqbsp room.map
room.map:131: no WAD has the texture `door02`
room.map:190: this brush has no inside, so it's left out
room.map: 14 entities, 52 brushes, 316 sides, 9 textures
  func_detail: 2 entities, 8 brushes
  func_door: 1 entity, 2 brushes
  worldspawn: 1 entity, 42 brushes
  level: 268 faces, 214 nodes, 380 clip nodes, 193512 bytes
$ ./bqbsp broken.map
broken.map:212: expected a number, found `x`
```

It writes `room.bsp` beside the map, or wherever `-o FILE` says. That can be played already, but it's bright everywhere, and an engine draws all of it all the time. [bqvis](../bqvis/README.md) and [bqlight](../bqlight/README.md) change that.

[mapfile](../../pkg/mapfile/README.md) says which formats it reads. Only a map that can't be read is refused, with exit status 1. Anything else is a warning. [mapc](../../pkg/mapc/README.md) makes the level, and says what each texture and class does to a brush.

It uses every core. LibreQuake's largest level takes about a second.

| Option | |
|---|---|
| `-o`, `--output FILE` | Where to write the level, instead of beside the map. `bqbsp MAP LEVEL` does the same, where `LEVEL` needs no `.bsp` |
| `--game GAME` | `quake`, `hexen2`, `half-life` or `quake2` |
| `--game-folder DIR` | A folder to look for textures in. It can be repeated |
| `--wad FILE` | A WAD to look in first. It can be repeated |
| `--add FILE` | Puts [another map](#leaving-things-out-and-adding-some) into this one. It can be repeated |
| `--omit KIND` | Leaves out [detail](#leaving-things-out-and-adding-some): `detail` for all of it, or `detail-wall`, `detail-fence` or `detail-illusionary`. It can be repeated |
| `--subdivide TEXELS` | Cuts surfaces that are wider than so many texels, at least 32. It's 256 if you don't say, which every engine can do with, and with 0 nothing is cut |
| `--lit-liquids` | Lets water, slime and lava have light. An engine that doesn't know of this shows them as bright as ever. They're cut like walls then, so there are more surfaces. A map can say it by itself, with `_litwater` in the world or in a `func_group` |
| `--no-fill` | Keeps what's outside of the level, as if it had a hole |
| `--original-format` | Fails if the level is too large for the game's own format |
| `--no-pictures` | Writes only the names and sizes of textures, for engines that find the pictures in WADs |
| `--brush-list` | Puts the brushes into the level too, for engines such as FTEQW, where boxes of any size can collide with them |
| `--only-entities` | Puts the map's entities into the level that's there already, which keeps its light |
| `--leaktest` | Fails if the level has a hole |
| `--opaque-liquids` | Nobody sees into liquids or out of them |
| `--watch` | Makes the level again whenever the map has changed |
| `--convert FORMAT` | Makes no level, but writes the map in [another format](#a-map-in-another-format): `standard`, `valve` or `primitives` |

## From TrenchBroom

For Quake, put the paths of the three tools into TrenchBroom's preferences, under the game's compilation tools: `bqbsp` for `qbsp`, `bqvis` for `vis` and `bqlight` for `light`. The profile that comes with it works as it is, but for coloured lamps. Those need one more task, Copy Files, with `${MAP_BASE_NAME}.lit` as its source and the same target as the one that's there.

To play from the editor, choose Launch in the menu Run, add the path of [`bqwindow`](../bqwindow/README.md) as an engine, and give it these parameters:

```text
-basedir "${GAME_DIR_PATH}" -game ${MODS[-1]} +map ${MAP_BASE_NAME}
```

For another game make a profile whose working directory is `${MAP_DIR_PATH}`, with these tasks:

| Task | Tool | Parameters |
|---|---|---|
| Export Map | | Target: `${MAP_BASE_NAME}-compile.map` |
| Run Tool | the path of `bqbsp` | `--game-folder "${GAME_DIR_PATH}/baseq2" ${MAP_BASE_NAME}-compile.map ${MAP_BASE_NAME}.bsp` |
| Run Tool | the path of `bqvis` | `${MAP_BASE_NAME}.bsp` |
| Run Tool | the path of `bqlight` | `${MAP_BASE_NAME}.bsp` |
| Copy Files | | Source: `${MAP_BASE_NAME}.bsp`, target: `${GAME_DIR_PATH}/${MODS[-1]}/maps` |

`baseq2` is Quake II's folder. Hexen II's is `data1`, and Half-Life's is `valve`. Tick "Stop on nonzero error code" for each tool, so that a map with a mistake doesn't put the old level into the game. Hexen II needs the task for coloured lamps too. While you're still building, a second profile saves time: give `bqvis` the option `--fast`, or leave it out.

If the level has a hole, the way through it is in `${MAP_BASE_NAME}.pts`, which TrenchBroom's menu can load as a point file.

### Old profiles and scripts

What you've passed to ericw's `qbsp`, `vis` and `light` works here too: `-leaktest` is `--leaktest`, and `-omitdetail` is `--omit detail`. A name can do without its ending: `room` is `room.map` or `room.bsp`, unless there's a file called `room`. Some options change nothing any more, and can stay:

- `-threads`, `-nopercent`, `-log` and all else that's about how a tool talks and how it uses the computer. These use every core, and write no logs.
- `-bsp2` and `-qbism`, as a level gets the larger format if it needs it, and only then.
- `-oldaxis`, `-forcegoodtree`, `-level`, `-gate` and others that chose between fast and good.
- `-nochop`, `-nomerge`, `-filltype`, `-leakdist` and others for whoever works on those tools.

What can be on or off takes `1`, `0` or `-1` as it did there: `-litwater 1` is `--lit-liquids`, and `-transwater 0` is `--opaque-liquids`.

Most of what `light` can be told is a key of the map's world, so `-bounce 3` is `--world _bounce=3` here. Anything else is refused, with exit status 2, and the reason if there's one worth knowing:

```text
$ ./bqbsp -noclip room.map
error: `-noclip` isn't an option here: things collide with those trees
$ ./bqlight -lmshift 2 room.bsp
error: `-lmshift` isn't an option here: `--units-per-sample` makes light finer
```

Some of what ericw-tools can do isn't here, on purpose:

- `-bmodelcontents`: water in a `func_door` is water only for FTEQW. Here it's solid for every engine, and in Quake II it's water anyway.
- `-notriggermodels` and `-includeskip` are for a single engine or game each.
- `-filepriority archive`: what lies in a folder counts more than what's in its PAKs.
- `-objexport` and other files that show how those tools work inside.
- `.wal_json` files. Quake II's textures come with their `.wal`, and a side can say everything itself.
- The Lua scripts of `maputil`. A `.map` is text, so any language can go through it.

LibreQuake has a script that builds its levels, with other options for each. Its 92 maps went through all three tools with just those. With a load of about 24 on 12 cores, `bqbsp` took 10 seconds for all of them, `bqvis` two minutes for 73, and `bqlight` 160 seconds, 40 of them with `-extra4`. The script asks `bqvis` for one more, but that has a hole.

## Which game

TrenchBroom writes the game into the first line of a map, as in `// Game: Half-Life`, and `bqbsp` believes that. `--game` says it for a map without such a line, or another one. Without either, the level is for Quake, or for Quake II if the second line is `// Format: Quake2`. If the map names a game that isn't known here, such as a mod that has its own entry in TrenchBroom, there's a warning with the game that the level is for.

A level can be too large for the game's own format, which has 16 bits for most numbers. For Quake and Hexen II it's then written as BSP2, and for Quake II as QBISM, with a warning. FTEQW, QuakeSpasm, Ironwail and the re-release read BSP2, but the first engines don't. With `--original-format` such a level isn't written, and the exit status is 1. Half-Life has no larger format, so there it's always like that.

## Layers

TrenchBroom can leave a layer out when it exports a map, but the map that it saves still has everything. So `bqbsp` leaves out what's in such a layer itself, and says how much that was. Notes to yourself can stay in the map this way.

## Leaving things out, and adding some

While you work on one corner of a map, the level needn't have the rest:

- **A box.** Put a brush around that corner, with the texture `region` on all sides. Only what's in its box is in the level, with walls around it. A box of `antiregion` does the opposite: it's solid, and what's in it isn't there. Floors and walls that go on outside of it stay.
- **An entity.** The key `_omitbrushes` with `1` leaves out its brushes.
- **Detail.** `--omit detail` leaves out every `func_detail` and its kin, to see what's left to divide the level.

```text
$ ./bqbsp room.map
room.map:1: only a region of this map is in the level
```

With `--add monsters.map`, all that's in `monsters.map` is in the level too, and its world is a `func_group` there. So two people can work on one level, each in a map of their own. Of WADs, only those count that the level's own map names, or `--wad`.

## A player in a wall

If a player who starts at an `info_player_start`, or another place to begin, would be stuck in a wall, there's a warning with its line. Quake moves a player who's only a little in the floor up by itself, so that doesn't count. For Quake II it's only a warning if the player's middle is in the wall.

Monsters and things to pick up aren't looked at. Finished levels of games and mods have hundreds that are partly in a wall, such as those that hang from a ceiling, and nobody minds.

## New entities for an old level

Light takes long, and moving a monster changes none of it. `--only-entities` reads the map and puts only its entities into the level that's there. All else in the file stays, light too. A lamp that the game switches is known to the light by a number, so it gets the one that its name had before. If the map has another number of things made of brushes than the level, it has to be made again, and nothing is written.

## Each time the map is saved

With `--watch`, `bqbsp` goes on after the level is made, and makes it again whenever the map has changed, or a WAD or another map that it needs. A file that was missing counts too, once it's there. A map with a mistake in it doesn't end this: you see the message, and the next time you save it may be right. Ctrl-C ends it, with exit status 0.

It looks at those few files five times a second, and waits until two looks in a row see the same. So an editor can take its time to write, or put a new file in place of the old one.

The other two tools can run each time as well. Here `bqbsp` writes into a folder of its own, so that a level that's just being lit isn't replaced:

```bash
mkdir -p new
./bqbsp --watch room.map -o new/room.bsp | while read -r line; do
    echo "$line"
    case $line in level:*)
        rm -f room.prt room.pts room.texinfo.json
        cp new/room.* . && ./bqvis room.bsp && ./bqlight room.bsp ;;
    esac
done
```

## Texts

`\n` starts a new line, and between two `\b` the letters are red: `"message" "press the \bred\b button"`. Half-Life's letters have no other colour, so there it stays as it is. If a closing quote is missing, the text goes on over the end of its line, and there's a warning with that line.

## Beside the level

A closed level gets a `.prt` file: the openings between its rooms, for [bqvis](../bqvis/README.md). `--opaque-liquids` leaves out those between water and air.

If the level has a hole, there's a warning and a `.pts` file with the way through it, from the nearest thing in the level to the outside:

```text
$ ./bqbsp room.map
room.map:212: the level has a hole: there's a way from this `light` to the outside
```

Editors draw that file as a line, and Quake shows it with `pointfile`. A level with a hole can still be played, so the exit status is 0, or 1 with `--leaktest`. Of the two files only the one that fits stays, so an old one doesn't lead you astray.

Some brushes ask something of the light, with keys such as `_phong`, `_minlight` or `_shadow`, or `_noambient` so that nobody hears their water or sky. That goes into a `.texinfo.json` file for [bqlight](../bqlight/README.md) and [bqvis](../bqvis/README.md), in the same form as ericw-tools has it. If no brush does, there's no such file. What nothing here knows, such as `_surflight_atten` or `_lmscale`, is named once for each key.

Neither the map nor the level can have a name that ends in `.prt`, `.pts` or `.texinfo.json`, since those files are written and removed beside the level. If a WAD or another map that the level needs is in the place of one of them, nothing is written, and the exit status is 1.

## A map in another format

Editors have three ways to say how a texture lies on a side, and not each of them reads all three. `--convert` writes the map with another one:

```text
$ ./bqbsp --convert standard room.map
room.map:84: the texture of this side is slanted, which an angle can't say, so it lies as near as it can
room.map: written as room-standard.map
```

| Format | |
|---|---|
| `standard` | Quake's own, with an angle, which every editor for these games reads |
| `valve` | Valve's, version 220, with the directions of the texture. TrenchBroom likes it best |
| `primitives` | The brush primitives of Quake III's editors, such as NetRadiant |

The planes stay as they are, and no texture moves by more than a fiftieth of a texel. Only `standard` can't say everything: its rows and columns always have a right angle between them. A side for which that isn't enough gets the nearest that there is, and you're told how many there are.

Brush primitives count in whole pictures. So `bqbsp` has to find the textures for them, as it does for a level, and counts one that's missing as 64 by 64 texels.

Everything else in the map stays, layers too, but not the comments. `--game quake2` turns a map for Quake into one for Quake II. The other way round, a side loses the three numbers that only Quake II knows.

## Brushes from other maps

What's in many levels, or many times in one, can have a map of its own. A `misc_external_map` brings in its brushes, and becomes something else that's made of brushes:

```text
"classname" "misc_external_map"
"_external_map" "parts/lamp.map"
"_external_map_classname" "func_detail"
"origin" "256 0 64"
"_external_map_angle" "90"
```

| Key | |
|---|---|
| `_external_map` | The other map, from this map's folder. If it isn't there, a file of that name beside this map will do |
| `_external_map_classname` | What the entity becomes |
| `origin` | Where the other map's `0 0 0` goes |
| `_external_map_angle` | Turns it to the left, in degrees |
| `_external_map_angles` | Three angles instead: how far down, to the left, and over to its right |
| `_external_map_scale` | How much larger it gets: one number, or one for each axis. Below zero it's as in a mirror |

All brushes of the other map come in, whatever they belong to there, and nothing else of it. An `origin` brush among them is the point that a door turns around. The entity keeps its other keys, so `speed` or `_shadow` work as on any other.

If the map isn't there, can't be read, has no brushes or is the level's own, the entity is left out, with a warning:

```text
room.map:56: this `misc_external_map` is left out: parts/lamp.map:12: expected a number, found `x`
```

Only the level's own map can bring in others. A `misc_external_map` in one of those gives a warning, so there's never a circle of them. All of them together can add a million sides, where a brush without any counts as one. Warnings about a brush name the map that it's from.

## Textures

This is for Quake, Hexen II and Half-Life. [Quake II](#quake-iis-textures) has a file for each texture.

An editor writes only the names of the textures into a map. The pictures are in WAD files, and the key `wad` of the world names those:

```text
"wad" "../wads/stone.wad;../wads/metal.wad"
```

`bqbsp` looks for each of them from the map's folder. If it isn't there, it looks in the folders that `--game-folder` names, and then for a file of that name beside the map, since the path is often from somebody else's computer. A map without that key gets the WAD that has the map's own name, if there's one beside it. `_wad` is the same key, but Half-Life doesn't see it and look for the WADs too. `--wad FILE` names one more, and can be repeated. Those come first, so their textures replace others with the same name. Pictures in files of their own, such as `.tga` or `.png`, don't count: a level has pictures in the game's 256 colours, and engines that can do with better ones look for those files themselves.

It warns about a WAD that it can't open, and about each texture that no WAD has a picture of, with the first line that uses it. Such a texture is chequered in the level, so it still works everywhere. The WADs of Half-Life have colours of their own for each texture, so they don't fit the other games, nor the other way round.

A texture whose name starts with `+0` moves, and one with `+a` is for a button that has been pressed. The other pictures of that kind come into the level too, though the map doesn't name them.

Some names never need a picture, because they only tell the compiler something: `clip`, `skip`, `hint`, `hintskip`, `origin`, `*waterskip`, `*slimeskip` and `*lavaskip`. In Half-Life, `null` and `bevel` are such names too, and liquids start with `!` instead.

## Quake II's textures

A level for Quake II has only the names of its textures. But their files, such as `textures/e1u1/floor1_1.wal`, say what a brush with that texture is filled with, and which picture comes next if it moves. So `bqbsp` has to find them. It looks in the folders that `--game-folder` names, in the folder of the game that the map is in, and in `baseq2` beside that, each with its `.pak` files:

```bash
./bqbsp --game-folder ~/quake2/baseq2 room.map
```

If a side in the map has numbers of its own, those count.
