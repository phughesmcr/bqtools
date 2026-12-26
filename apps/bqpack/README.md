# bqpack

`bqpack` lists, unpacks and makes the archives that a game's files are in: PAK, PK3 and WAD. So it packs a finished mod, and turns pictures into textures for a map. It takes the place of QPakMan, and of `fteqcc` for archives.

From the root of the repository:

```bash
blood build bqpack.main
./bqpack make pak0.pak mymod          # a PAK of all files in the folder mymod
./bqpack make mymod.zip mymod         # the mod with its PAKs, to hand it out
./bqpack make castle.wad pictures     # a WAD of the pictures in a folder, for an editor and bqbsp
./bqpack unpack castle.wad            # and pictures again, in the folder castle
```

| Command | What it does |
|---|---|
| `bqpack list ARCHIVE [NAME...]` | Says what's in it, and how large each file is. With `--json`, [for scripts](#for-scripts) |
| `bqpack unpack ARCHIVE [NAME...]` | Takes the files out, into a new folder with the archive's name, or into `-o FOLDER` |
| `bqpack print ARCHIVE NAME` | Writes one file to the standard output |
| `bqpack make ARCHIVE FROM [NAME...]` | Makes an archive of a folder, of another archive or of a single file |

A `NAME` is a file or a folder, and `*` stands for any letters up to the next slash. So `maps` is all levels with whatever else is there, and `'maps/*.bsp'` only the levels. Without a name it's everything.

The ending says which kind of archive it is: `.pak`, `.pk3`, `.zip`, `.kpf`, `.wad`, or `.lmp` for [a single picture](#the-games-own-pictures). The same files always make the same bytes, whatever the time and the computer.

## A mod

```bash
./bqpack make mymod/pak0.pak mymod progs.dat maps sound progs gfx
./bqpack make mymod/pak0.pk3 mymod/pak0.pak
```

Every engine reads a PAK. A PK3 is a ZIP and so it's smaller, but Quake's first engines and QuakeSpasm don't know it.

These stay out of it: files whose names start with a dot, Windows' `Thumbs.db` and `desktop.ini`, and other archives, as no engine looks for one in another. Only a `.zip` takes those too. A name that the game couldn't find is refused, and nothing is written: one with more than 55 letters in a PAK, or two that differ only in their capitals.

`unpack` writes over nothing. If one of the files is there already it stops before the first, unless you add `--force`. An archive can come from anyone, so a name such as `../../.profile`, which leads out of the folder, stays in it. The others come out, and the exit status is 1.

[A mod, from nothing](../../examples/hop/README.md) has the steps before this.

## Textures

A WAD for a map has textures of up to 256 colours, all from the game's palette, and each in four sizes. `make` does all that with PNG, TGA, PCX, JPEG, BMP, WebP and GIF files. Their sides are multiples of 16. Multiples of 8 are taken too, with a note, as older engines stop at them. The file's name says the rest:

| File | Texture | |
|---|---|---|
| `brick1.png` | `brick1` | |
| `star_water1.png` or `#water1.png` | `*water1` | A liquid |
| `plus_0lamp.png` to `plus_9lamp.png` | `+0lamp` to `+9lamp` | One that moves. `plus_alamp.png` is the first for when somebody uses it |
| `{fence.png` | `{fence` | Clear pixels are holes |
| `sky1.png` | `sky1` | The left half has the clouds, whose clear pixels are holes, and the right half what's behind them |
| `lamp1_fbr.png` | `lamp1` | One that shines |

The last 32 of Quake's colours shine: they're as bright in the dark as in the light. Only a file whose name ends with `_fbr` gets some of them, so that no red wall glows by accident. From afar, a lamp stays as large as it is and doesn't light up the wall around it.

These are QPakMan's names, and `unpack` gives them to what it writes. A name of more than 15 letters is shortened as it does that, with a note.

Black is a hole in the clouds of a sky, and so is Quake's last colour in a fence, if the picture has no clear pixels at all.

The palette is `gfx/palette.lmp`, and it's Quake's own, so it isn't here. `bqpack` looks for it near the WAD and the pictures: in the folders above them, and in `id1` in one of those, loose or in a PAK. For anywhere else there's `--game-folder`:

```bash
./bqpack make castle.wad pictures --game-folder ~/quake/id1
```

### From levels, and from other games

`make` also takes textures out of levels, other WADs and Quake II's `.wal` files, alone or in a folder or a PAK:

```bash
./bqpack make start.wad maps/start.bsp                 # the textures of a level
./bqpack make start.wad maps/start.bsp 'sky*' brick1   # some of them
./bqpack make all.wad pak1.pak 'maps/*.bsp'            # those of every level in a PAK, each once
./bqpack make mine.wad textures                        # pictures, WADs and levels in a folder
./bqpack make hl.wad halflife.wad --game-folder id1    # Half-Life's, in Quake's colours
./bqpack make e1u1.wad baseq2/pak0.pak textures/e1u1 --game-folder baseq2 --game-folder id1
./bqpack make mine.wad textures --game half-life       # and any of these for Half-Life
```

Quake's textures stay as they are. The same name can stand for two pictures: then a PNG or its like counts before a level or a WAD, and otherwise the first one, with a note.

- **To Quake:** the colours are the nearest that don't shine. Half-Life's `!water` is called `*water`, and one of Quake II's gets a `*` or a `{` if its file says that it's a liquid or has holes. Skies stay out, as Quake's are two layers of clouds.
- **To Half-Life**, whose textures have 256 colours each: a picture with more gets those that fit it best. None of them shines by itself there.
- **To Quake II:** no `.wal` files are written. `unpack` makes PNGs, which newer engines for it take.

`list` and `unpack` take a level too. `./bqpack unpack maps/start.bsp` makes PNGs of its textures.

## The game's own pictures

`gfx.wad` has the numbers, the faces and the letters of Quake's status bar. A WAD with this name gets pictures of any size, in any of the 256 colours, with clear pixels as holes. The two sheets of letters, `conchars` and Hexen II's `tinyfont`, are stored as the game wants them.

```bash
./bqpack print pak0.pak gfx.wad > gfx.wad
./bqpack unpack gfx.wad -o faces
./bqpack make gfx.wad faces
```

Others are a file each, such as the word that shows while the game is paused:

```bash
./bqpack unpack gfx/pause.lmp              # writes pause.png
./bqpack make gfx/pause.lmp pause.png
```

## For scripts

`list --json` writes an object for each file, on a line of its own: `name` and `bytes`, or in a WAD `name`, `kind`, `width` and `height`, where `kind` is `texture`, `picture`, `letters` or `unknown`.

```bash
./bqpack list --json pak0.pak | jq -r 'select(.bytes > 1000000) | .name'    # the large files
```

## If you know another tool

| `fteqcc` | QPakMan | Here |
|---|---|---|
| `-l mod.pak` | `-list mod.pak` | `list mod.pak` |
| `-x mod.pak` | `-extract mod.pak` | `unpack mod.pak -o .` |
| `-p mod.pak quake.rc` | | `print mod.pak quake.rc` |
| `-9 mod.pk3dir` | | `make mod.pk3 mod.pk3dir` |
| `-0 mod.pk3dir` | `mod -o mod.pak` | `make mod.pak mod` |
| | `*.png -o my.wad` | `make my.wad FOLDER` |
| | `-extract my.bsp` | `unpack my.bsp` |

## Differences

- `fteqcc -0` writes a file that's a PAK and a ZIP at once. Here it's a PAK, which the same engines read.
- `fteqcc -z` cuts a PK3 into several files, which only FTEQW reads. There's nothing like it here.
- `fteqcc` writes a wrong number at the end of its PK3s, and some programs refuse them for it. These are read here, and ones made here have the right number.
- `fteqcc` puts a file's time into a PK3, so that the same files make other bytes on another day.
- QPakMan turns each PNG in `gfx/` into a `.lmp` as it packs them. Here an archive has the files that you see in the folder.
- QPakMan makes a texture larger if its sides are no multiples of 8. Here it's refused, as it would no longer look as you drew it.
- The smaller sizes of a texture are averages of its pixels, and not dithered, as dots that small flicker when you walk.
- The smaller sizes of a texture that was unpacked and packed again are new ones. The largest has the colours that it had. Some of Quake's colours are there twice, and then it can be the other one.
