# bsp

The formats of levels for Quake, Quake 64, Hexen II, Half-Life and Quake II, and the questions about a level that need one answer for all tools. It takes bytes and gives bytes, and never touches a file.

```text
let level = bsp.Level.from_bytes(bytes)?    // every lump, as lists to read or change
for entity in bsp.read_entities(level.entity_text()).list {
    entity.get("_color")                    // the value of a key, or `None`
    bsp.read_vec3(entity.get("origin") ?? [])    // its first three numbers, with 0 for those that are missing
}
level.set_entity_text(bsp.entities_text(list))
level.textures.get(3)                       // a texture's name, size and pictures, or `None`
let map = level.light_map(i)                // where a face's light samples lie: once per face, then keep it
level.samples(level.lit_face(i), map, 0)    // the samples for its first light style, or `None`
bsp.read_lit(lit, level.light.len())        // their colours, from a `.lit` file
bsp.unpack_row(level.visibility, level.row(leaf), mut row)
level.game.contents(contents)               // what fills a leaf, whatever the game's number for it is
bsp.Portals.from_prt(prt)?                  // the openings between leaves, from a `.prt` file
bsp.read_extended_tex_info(json, level.tex_infos.len())?    // what is asked for some faces, from a `.texinfo.json` file
bsp.with_external_vis(bytes, vis, "e1m1")   // the file with the visibility from a `.vis` file, or `None`
level.check()?                              // after a change: fails with the lump that names something that isn't there
level.to_bytes(level.game.format())?        // fails with `TooBig` if the format has no room for it

let file = bsp.File.from_bytes(bytes)?      // or only what you need: this borrows the bytes
file.models()?                              // reads one lump
file.node(i)?                               // reads one node, and `clip_node` one clip node
file.lump(.Visibility)                     // a lump's bytes, without a copy
file.extra_lump("RGBLIGHTING")              // what a later tool added, if it's there
bsp.entities_place { start, size => .. }    // where the entities are, for whoever reads only parts of a file
```

| Game | Format | What it has |
|---|---|---|
| Quake | version 29 | What the game's own tools write |
| | `BSP2`, `2PSB` | 32 bits for most numbers. Only `BSP2` has fractions in bounds, too |
| Quake 64 | its own | Light with colours, and textures that count as larger than they're painted. It's only read |
| Hexen II | version 29, `BSP2`, `2PSB` | Seven trees of clip nodes for each model, where Quake has three |
| Half-Life | version 30 | Light with colours, and a palette for each texture |
| Quake II | `IBSP` 38 | Brushes in place of clip nodes, areas, and the names of textures in files |
| | `QBSP` 38, Qbism's | The same with 32 bits |

Besides the lumps of a level, it has:

| What | Where |
|---|---|
| Entities and their values, which `.map` files write the same way | `read_entities`, `entities_text`, `read_numbers` |
| How tools spell the keys that they look for | `meant_key` |
| Where a face's samples of light lie, and the files with their colours | `light_map`, `read_lit` |
| What a leaf sees and hears | `row`, `hearing_row`, `unpack_row`, `pack_row`, `Seen` |
| The files that compilers pass to each other | `Portals`, `ExtendedTexInfo` |
| What fills a place, and whether a player would be stuck there | `Game.contents`, `Level.is_stuck_at` |
| Planes with the precision that compilers need | `PlaneF64` |
| Which folder is a game's own | `Game.folder`, `is_game_folder` |

A file for Hexen II starts like one for Quake, so the models tell them apart, as in FTEQW. The levels of Quake III and later games are refused. So are those of version 28, from before Quake came out, which FTEQW reads.

The levels of Blue Shift, an add-on for Half-Life, have their planes where the entities should be, and the other way round. They're read as FTEQW does it, but that was only tried with a level made for the test, and with none of the game's own.

## Quake 64

The re-release has the levels of Quake 64 as an add-on. They are Quake's but for light and textures, and those become Quake's as they are read:

- The colours of the light are in the extra lump `RGBLIGHTING`, and `level.light` has the brightest of the three.
- A texture has as many texels as it counts, each repeated so often. With `gl_texturemode` as it is at the start, that looks the same. With a mode that blends the nearest texels, the picture is a little sharper than in other engines.
- The two layers of a sky lie side by side. The front one has no holes but is half see-through, and `Textures.has_thin_clouds` says so.

`Format.to_write` is the format that such a level is written in: Quake's version 29, which has all of it but the thin clouds. The reader follows FTEQW, Ironwail and Quakespasm-Spiked. It was tried with all 32 levels of the add-on: each was read, drawn, and written as one of Quake.

## One level for all games

A `Level` is the same for every game, and `level.game` says whose numbers it has. What a game doesn't have is empty or 0. Where the games say the same thing in different ways, one question fits all: `Level.row` and `Level.cluster` for what a leaf sees, `Level.hearing_row` for what it hears, `Game.contents` for what fills it, `Level.light_map` and `Level.samples` for the light, and `Textures.get` for a texture, which is only a name in Quake II.

Only Quake II's levels say what can be heard from a leaf. In the others `hearing_row` is -1, which `unpack_row` takes for everything.

[layout.blood](layout.blood) lists each entry's fields once, for reading and writing, with the rules for a sound entry.

## Damage

A damaged file is refused. No tree may go round in circles. A node's children have to come after it, which FTEQW doesn't ask for, but real levels pass, as compilers number the parents first. Clip nodes can come in any order, as newer compilers for Half-Life write those that are the same only once.

Faces can share their edges, as a few do in two levels of Arcane Dimensions. If all of them together have more than twice as many as the level, it's damaged. In Quake II, so is one with a leaf in a cluster that the visibility lump doesn't have.

Two parents can still share a child. In a damaged file, 60 nodes are enough for more ways down than a program can ever walk. Going down to one point is always quick, but count your steps if you go down both sides of every node in a level that you don't trust.

## Entities

`read_entities` reads as FTEQW does, and passes over the blocks that later editors put inside of entities. A text that breaks off isn't an error, since engines play on: `problem` says what was wrong where the reading stopped, and the entities before it are there.

What `entities_text` writes reads back the same, without the old spaces and comments. No engine can read a value that begins with `}`, so don't set one.

## Textures

Quake II's levels have no lump of textures. Here `level.textures` has each name once, without a picture, and a `TexInfo` has its number as in the other games.

A missing texture doesn't make a level damaged, since some of Quake's own have them, and neither does a number that no texture has. `Textures.get` returns `None` for both, and for a texture whose pictures run past the start of the next one, and the caller decides what to draw. FTEQW draws a chequered picture for a missing texture, and one of the others for a number that is too high.

Half-Life's textures have a `palette` of 256 colours each, and one that says another number is damaged. What some tools put after the pictures of a texture, such as a picture in more colours, stays in the lump, but `Textures.get` doesn't show it, and `Textures.from_list` makes a new lump without it.

## Light

A face has a grid of samples over its texture. Its size isn't in the file: every engine works it out from the face's edges. `light_map` does that as FTEQW does.

The samples are 16 texels apart, unless the level has extra lumps for finer grids: `LMSHIFT`, or the later `DECOUPLED_LM`, whose `axes` say where a grid lies. `LMOFFSET` and `LMSTYLE` say where the samples start and what styles they have. `Level.lit_face` gives the face as these extra lumps have it, so use that for `samples`. The world's setting `lightmap_scale`, which FTEQW knows, isn't read.

A sample is one byte in Quake and Hexen II, and three in Half-Life and Quake II, for red, green and blue: `Game.sample_bytes` says how many. A level can also have the extra lump `RGBLIGHTING` and no other light. `light_size` and `samples_start` count its samples too, and `samples` has none.

`read_lit` takes version 1 of `.lit` files, with a byte for each colour, and leaves the colours as they are. FTEQW knows two more versions, and makes each colour as bright as the level's own sample there.

`light_map`, `samples`, `Textures.get` and `unpack_row` allocate nothing, so you can call them while you draw.

## Extended texinfo

A mapper can ask for something on a single brush, such as no shadow, a least light or smooth edges. The compiler merges such brushes into the world, and a level has no place to say which faces were theirs. So ericw-tools' `qbsp` puts a file beside the level, `NAME.texinfo.json`, with an entry for each of the level's `tex_infos`:

```json
{
"0": {},
"1": {"phong_angle":89.0,"minlight":20.0,"minlight_color":[255,128,0],"light_alpha":0.5,"object_channel_mask":2,"no_minlight":false,"no_dirt":false,"no_shadow":true,"no_bounce":false,"light_ignore":false,"noambient":false}
}
```

`read_extended_tex_info` and `extended_tex_info_text` read and write that form, so the tools here and ericw's can light each other's levels. [extended_tex_info.blood](extended_tex_info.blood) lists the keys, and others are skipped. A file with more or fewer entries than `tex_infos` is refused, as it's for another level or an older one of the same name.

## Writing

A level that is read and written again has the same lumps, though not always the same bytes: gaps between the lumps and bytes after the last one aren't kept.

The old formats have 16 bits for most numbers. Writing a level that needs more fails and names the lump or the extra lump, and `Format.wider` names the format with more room, if the game has one. Only `BSP2` and Qbism's format have fractions in the bounds of nodes and leaves. In the others the bounds grow to the next whole number.

`Level.to_bytes` doesn't look at what the numbers name. If you changed a level, `Level.check` holds it to the rules that files are read by: whatever it refuses, `Level.from_bytes` would refuse too. It looks at every entry, so call it once at the end.

## Extra lumps

The extra lumps that later tools put after the lumps, called BSPX, are kept as they are. If you change the faces or the light, take the extra lumps that go with them out of `level.extra_lumps`. A damaged list of extra lumps counts as none, as in FTEQW. So does one of more than 64 extra lumps, or one whose extra lumps are larger together than the file.

`ExtraLump.from_brush_list`, `from_face_grids` and `from_light_grid` make one, and fail with `TooBig` if a number doesn't fit.

Any extra lump can be read as bytes. For these there is more:

| Extra lump | How to read it |
|---|---|
| `DECOUPLED_LM`, `LMSHIFT`, `LMOFFSET`, `LMSTYLE` | `light_map` and `lit_face` |
| `LIGHTGRID_OCTREE`, `BRUSHLIST` | A type for each |
| `RGBLIGHTING` | The colours of a `.lit` file without its header |
| `LIGHTINGDIR` | As many bytes, for where the light comes from |
| `LIGHTING_E5BGR9` | Four bytes for each sample, which `bright_sample` turns into numbers. A `.lit` file can have such samples too, for `read_bright_lit` |

[ericw-tools' page](https://ericw-tools.readthedocs.io/en/latest/bspx.html) describes them. Its newer `LIGHTGRIDS` isn't finished, so it's only bytes here.
