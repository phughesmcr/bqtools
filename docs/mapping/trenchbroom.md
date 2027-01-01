[All pages](../README.md) / Mapping

# Set up TrenchBroom

How [TrenchBroom](https://trenchbroom.github.io) makes a level with these tools and starts the game, and how to have it made each time you save.

## Quake

For Quake, put the paths of the three tools into TrenchBroom's preferences, under the game's compilation tools: `bqbsp` for `qbsp`, `bqvis` for `vis` and `bqlight` for `light`. The profile that comes with it works as it is, but for coloured lamps. Those need one more task, Copy Files, with `${MAP_BASE_NAME}.lit` as its source and the same target as the one that's there.

## Play from the editor

To play from the editor, choose Launch in the menu Run, add the path of [`bqplay`](../playing/start.md) as an engine, and give it these parameters:

```text
-basedir "${GAME_DIR_PATH}" -game ${MODS[-1]} +map ${MAP_BASE_NAME}
```

## See each save in the game

With `--live` and the map, the game makes the level by itself each time you save, and [goes on in it](../modding/live.md#a-level) where you stand. It needs none of the three tools. Give `bqplay` these parameters in TrenchBroom, or type them:

```text
-basedir "${GAME_DIR_PATH}" --live "${MAP_DIR_PATH}/${MAP_BASE_NAME}.map"
```

## Another game

For another game make a profile whose working directory is `${MAP_DIR_PATH}`, with these tasks:

| Task | Tool | Parameters |
|---|---|---|
| Export Map | | Target: `${MAP_BASE_NAME}-compile.map` |
| Run Tool | the path of `bqbsp` | `--game-folder "${GAME_DIR_PATH}/baseq2" ${MAP_BASE_NAME}-compile.map ${MAP_BASE_NAME}.bsp` |
| Run Tool | the path of `bqvis` | `${MAP_BASE_NAME}.bsp` |
| Run Tool | the path of `bqlight` | `${MAP_BASE_NAME}.bsp` |
| Copy Files | | Source: `${MAP_BASE_NAME}.bsp`, target: `${GAME_DIR_PATH}/${MODS[-1]}/maps` |

`baseq2` is Quake II's folder. Hexen II's is `data1`, and Half-Life's is `valve`. Tick "Stop on nonzero error code" for each tool, so that a map with a mistake doesn't put the old level into the game. Hexen II needs the task for coloured lamps too. While you're still building, a second profile saves time: give `bqvis` the option `--fast`, or leave it out.

## Your own mod's classes

An FGD tells TrenchBroom what a level can have. `bqcc` writes one from the comments in your mod's source:

```bash
./bqcc --emit=fgd mymod/progs.src -o mymod.fgd
```

Load it in TrenchBroom with Browse, in the settings of the entity browser. After a change, write it again and reload it there.

Each class needs a comment like this, as in Quake's own source:

```c
/*QUAKED func_lift (0 .5 .8) ? START_LOW x SILENT
A lift that waits until something calls it.
"speed" how fast it is (150 default)
"sounds"
1) chains
2) machine
*/
void() func_lift = { /* ... */ };
```

| In the comment | In TrenchBroom |
|---|---|
| `func_lift` | The name of the class. The mod needs a function of that name |
| `(0 .5 .8)` | Its colour: red, green and blue |
| `?` | It's made of brushes. What's only in a place has its box instead: `(-16 -16 -24) (16 16 40)` |
| `START_LOW x SILENT` | A name for each bit of `spawnflags`: 1 and 4 here. An `x` holds the place of a bit without one |
| `"speed" …` | A key, with what it does. A number by the word `default` is what it starts as |
| `1) chains` | What a key can be, one on each line below it |
| The other lines | The text about the class |

- **The model** is the one that the function gives its entity with `setmodel (self, "progs/lift.mdl")`, outside of any `if`. A line `{ model("progs/lift.mdl"); }` in the comment counts first, and can have [an expression](https://trenchbroom.github.io/manual/latest/#display-models-for-entities).
- **The flags for skills and deathmatch** are added to every class but `worldspawn`. With `--std=hcc` they're Hexen II's.
- **`targetname`, `target` and `killtarget`** are keys as soon as the text has the word, if the mod has the field.
- **Left out:** a class without a comment, as nothing tells its function from any other, and one whose function isn't there. `bqcc` warns of the second, and of a comment that it can't read in full. What only the tools for levels know, such as `func_detail` and `func_group`, needs no function.

In [a game in Blood](../modding/in-blood.md), write the same lines behind `///`. The file follows TrenchBroom's manual. We've read it back with a reader of our own, but nobody has loaded one in TrenchBroom yet.

## If there's a hole

If the level has a hole, the way through it is in `${MAP_BASE_NAME}.pts`, which TrenchBroom's menu can load as a point file.

## Each time the map is saved

With `--watch`, `bqbsp` makes the level again whenever the map has changed, or a WAD or another map that it needs. A map with a mistake in it doesn't end this. Ctrl-C does, with exit status 0.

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

In the game, `restart` in the console loads the new level.

Profiles that you already have for ericw-tools [mostly work as they are](from-ericw-tools.md#options).
