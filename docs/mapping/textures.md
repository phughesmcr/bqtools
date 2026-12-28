[All pages](../README.md) / Mapping

# Textures for a map

Where the textures of a level come from, which names mean something, and how to have finer ones.

## Make a WAD

[bqpack](../reference/bqpack.md#textures) makes a WAD from pictures, or from the textures of a level that you have:

```bash
./bqpack make castle.wad pictures --game-folder ~/quake/id1
./bqpack make start.wad maps/start.bsp
```

## Which WADs count

For Quake, Hexen II and Half-Life, the textures are in WAD files, and the key `wad` of the world names those:

```text
"wad" "../wads/stone.wad;../wads/metal.wad"
```

`bqbsp` looks for each WAD in this order:

1. By its path, from the map's folder.
2. In the folders that `--game-folder` names.
3. By its name alone, beside the map and then in those folders, since the path is often from another computer.

A map without that key gets the WAD that has the map's own name, if there's one beside it. `_wad` is the same key, but Half-Life doesn't see it and look for the WADs too. WADs from `--wad` come first, so their textures replace others with the same name. Pictures in files of their own, such as `.tga` or `.png`, don't count: engines that can use them look for those files themselves.

There's a warning about a WAD that can't be opened, and about each texture that no WAD has a picture of, with the first line that uses it. Such a texture is chequered in the level. The WADs of Half-Life don't fit the other games, nor the other way round, as their textures have colours of their own.

A texture whose name starts with `+0` moves, and one with `+a` is for a button that has been pressed. The other pictures of that kind come into the level too, though the map doesn't name them.

Some names never need a picture, because they only tell the compiler something: `clip`, `skip`, `hint`, `hintskip`, `origin`, `*waterskip`, `*slimeskip` and `*lavaskip`. In Half-Life, `null` and `bevel` are such names too, and liquids start with `!` instead.

## Quake II's textures

A level for Quake II has only the names of its textures. But their files, such as `textures/e1u1/floor1_1.wal`, say what fills a brush with that texture, and which picture comes next if it moves. So `bqbsp` has to find them. It looks in the folders that `--game-folder` names, in the folder of the game that the map is in, and in `baseq2` beside that, each with its `.pak` files:

```bash
./bqbsp --game-folder ~/quake2/baseq2 room.map
```

If a side in the map has numbers of its own, those count.

## High-resolution textures

A picture in the game's folder `textures` takes the place of the texture with its name. In `textures/e1m1` it does so in `e1m1` only. It can be a PNG, TGA, JPEG or PCX of any size. `#` stands for the `*` of water. Beside it, these work too:

| File | |
|---|---|
| `NAME_glow`, `NAME_luma` | What shines in the dark |
| `NAME_norm`, `NAME_bump` | Which way each texel faces, or how high it is. It makes a wall look carved |
| `NAME_gloss` | What shines when light falls on it |

On walls, the last three only show in levels that say where their light comes from. [`bqlight LEVEL --lux`](../reference/bqlight.md) writes that into a `.lux` file.

`progs/ogre.mdl_0.png` takes the place of the first skin of `progs/ogre.mdl`. The same files work beside it, such as `progs/ogre.mdl_0_norm.png`, and there they show in every level. A later skin that has neither a relief nor a gloss of its own takes those of the first. In a `_norm`, red goes to the right in the picture, green goes up it, and blue comes out of the surface, as Blender bakes it. An `.md3` or `.iqm` names its pictures itself, or in a text beside it, such as `progs/ogre.md3_0.skin`.
