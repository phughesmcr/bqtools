# miptex

Textures as levels and WADs have them, in four sizes, and the palettes that say what colours their numbers mean. id's tools call such a texture a miptex. It takes bytes and never touches a file.

```text
miptex.Texture.from_bytes(bytes)                // its name, its size and its four pictures, or `None` if it's damaged
miptex.Texture.from_bytes(bytes, .Own)          // one of Half-Life's, which has a palette of its own after them
texture.to_bytes()                              // the same bytes again

miptex.Palette.from_bytes(bytes)                // `gfx/palette.lmp`: 256 colours
miptex.Palette.from_pcx(bytes)                  // Quake II's `pics/colormap.pcx`
miptex.Palette.quake()                          // Quake's own, for whoever has no game
palette.rgb(224)                                // red, green and blue
palette.is_bright(224)                          // whether it shines in the dark
```

[bsp](../bsp/README.md) has the table of a level's textures, and [wad](../wad/README.md) reads WADs and makes textures from pictures.
