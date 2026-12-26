# wad

Reads WAD files, where the textures for Quake's levels are kept, and the pictures for its screen. It takes the bytes, and finds a texture or a picture by its name.

```text
let archive = wad.Archive.from_bytes(bytes)?    // fails if it isn't a WAD for Quake
archive.texture("brick")                        // a `bsp.Texture`: its size and its four pictures, or `None`
archive.picture("face1")                        // a `wad.Picture`: its size and its texels
archive.letters()                               // the 256 letters of Quake's screen, 128 by 128 texels
```

| File | |
|---|---|
| [archive.blood](archive.blood) | The list of what's in a WAD, and its textures |
| [picture.blood](picture.blood) | Its pictures and letters. A picture can also be a file of its own, such as `gfx/pause.lmp` |

Capitals make no difference in a name, as in Quake. If a name is there twice, the first one counts. A damaged picture counts as one that isn't there. In a picture 255 is a hole, and among the letters it's 0.

It reads `WAD2`, Quake's own kind. `WAD3` is Half-Life's kind, where every texture has a palette of its own. It's refused with a message that says so.
