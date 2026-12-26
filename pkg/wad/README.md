# wad

Reads WAD files, where the textures for the levels of Quake, Hexen II and Half-Life are kept, and the pictures for Quake's screen. It takes the bytes, and finds a texture or a picture by its name. It reads Quake II's textures too, which have a file each.

```text
let archive = wad.Archive.from_bytes(bytes)?    // fails if it isn't a WAD
archive.texture("brick")                        // a `bsp.Texture`: its size and its four pictures, or `None`
archive.picture("face1")                        // a `wad.Picture`: its size and its texels
archive.letters()                               // the 256 letters of Quake's screen, 128 by 128 texels
wad.textures_to_bytes(textures)                 // the bytes of a new WAD
wad.Wal.from_bytes(file)                        // a `wad.Wal`: its size, its pictures, and what a side with it is like

let painting = wad.Painting { width, height, pixels }       // any picture: red, green, blue and how solid, for each pixel
let lump = painting.to_texture("brick", palette, false)     // a texture in a game's colours, and its smaller sizes
let own = painting.to_own_colours("brick")                  // the same for Half-Life, with colours of its own
let face = painting.to_picture("face1", palette)            // or a picture for its screen
wad.lumps_to_bytes([lump, face])                            // the bytes of a WAD of these
```

| File | |
|---|---|
| [archive.blood](archive.blood) | The list of what's in a WAD, and its textures |
| [write.blood](write.blood) | Makes a WAD |
| [paint.blood](paint.blood) | Finds the nearest colours for a picture, and turns textures back into pictures |
| [palette.blood](palette.blood) | Finds the 256 colours that fit a picture best |
| [picture.blood](picture.blood) | Its pictures and letters. A picture can also be a file of its own, such as `gfx/pause.lmp` |
| [wal.blood](wal.blood) | Quake II's textures, such as `textures/e1u1/floor1_1.wal` |

Capitals make no difference in a name, as in Quake. If a name is there twice, the first one counts. A damaged picture counts as one that isn't there. In a picture 255 is a hole, and among the letters it's 0.

It reads `WAD2`, Quake's own kind, and `WAD3`, Half-Life's, where every texture has a palette of its own. `has_palettes` tells them apart. What it writes is `WAD3` if the textures have palettes.

Quake's last 32 colours shine in the dark. `to_texture` gives them only to a texture that may have them, and keeps them apart in its smaller sizes: each texel there is a hole, a lamp or a wall, whichever most of its pixels are, and never something between.
