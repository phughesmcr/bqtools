# wad

Reads WAD files, where the textures for Quake's levels are kept. It takes the bytes, and finds a texture by its name.

```text
let archive = wad.Archive.from_bytes(bytes)?    // fails if it isn't a WAD for Quake
archive.texture("brick")                        // a `bsp.Texture`: its size and its four pictures, or `None`
```

| File | |
|---|---|
| [archive.blood](archive.blood) | The list of what's in a WAD, and its textures |

Capitals make no difference in a name, as in Quake. If a name is there twice, the first one counts.

It reads `WAD2`, Quake's own kind, and only its textures. Such a file can also have pictures for the screen in it, as Quake's `gfx.wad` does, and those are left out. `WAD3` is Half-Life's kind, where every texture has a palette of its own. It's refused with a message that says so.
