# miptex

Textures as levels and WADs have them, in four sizes, and the palettes that say what colours their numbers mean. id's tools call such a texture a miptex. It takes bytes and never touches a file.

```text
miptex.Texture.from_bytes(bytes)                // its name, its size and its four pictures, or `None` if it's damaged
miptex.Texture.from_bytes(bytes, .Own)          // one of Half-Life's, which has a palette of its own after them
texture.to_bytes()                              // the bytes for a level or a WAD

miptex.Palette.from_bytes(bytes)                // `gfx/palette.lmp`: 256 colours
miptex.Palette.from_pcx(bytes)                  // Quake II's `pics/colormap.pcx`
miptex.Palette.quake()                          // Quake's own, for whoever has no game
miptex.Palette.greys()                          // from black to white
palette.with_shades(bytes)                      // the same with `gfx/colormap.lmp`, which shows what shines in the dark
palette.rgb(224)                                // red, green and blue
palette.is_bright(224)                          // whether it shines in the dark
palette.bytes()                                 // all of them, as `gfx/palette.lmp` has them
```

`PALETTE_FILE`, `SHADES_FILE` and `COLOUR_PICTURE` are the names of those three files. [bsp](../bsp/README.md) has the table of a level's textures, and [wad](../wad/README.md) reads WADs and makes textures from pictures.

## A texture's bytes

Give `from_bytes` the bytes of one texture and no others. A damaged texture can say that its pictures are further on than they are, and would then show what comes after it. `bsp.Textures` and `wad.Archive` see to that for theirs.

`to_bytes` writes what the texture has, and checks nothing. What it writes reads back the same if:

- the name has no more than 16 letters, as it's cut there
- no side is longer than 65535 texels
- each of the four pictures has as many texels as its size says, which is half as wide and half as high as the one before, rounded down
- the palette, if there is one, has 256 colours

## Differences

- **A texture of Half-Life has to say that it has 256 colours.** Otherwise it's damaged. FTEQW shows it in the game's colours. All the textures of Half-Life: Uplink say 256.
- **How many colours shine is counted in `gfx/colormap.lmp`**, as FTEQW does: those at the end that are as bright in the darkest shade as in the brightest. id's tool also writes their number behind the shades. Neither FTEQW nor this package looks at it.
