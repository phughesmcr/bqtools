# wad

Reads and writes WAD files, which hold the textures for the levels of Quake, Hexen II and Half-Life, and the pictures for Quake's screen. It also reads Quake II's textures, which have a file each.

```text
let archive = wad.Archive.from_bytes(bytes)?    // fails if it isn't a WAD
archive.texture("brick")                        // a `miptex.Texture`: its size and its four pictures, or `None`
archive.picture("face1")                        // a `wad.Picture`: its size and its texels
archive.letters()                               // the 256 letters of Quake's screen, 128 by 128 texels
wad.textures_to_bytes(textures)                 // the bytes of a new WAD
wad.Wal.from_bytes(file)                        // a `wad.Wal`: its size, its pictures, and what a side with it is like

let painting = wad.Painting { width, height, pixels }       // any picture: red, green, blue and how solid, for each pixel
let lump = painting.to_texture("brick", palette, .Dull)     // a texture in the colours of a `miptex.Palette`, and its smaller sizes
let own = painting.to_own_colours("brick")                  // the same for Half-Life, with colours of its own
let face = painting.to_picture("face1", palette)            // or a picture for its screen
wad.lumps_to_bytes([lump, face])                            // the bytes of a WAD of these
```

- **Capitals make no difference in a name**, as in Quake. If a name is there twice, the first one counts.
- **A damaged picture counts as missing.** A texture or a picture ends where the WAD's list says, so a damaged one never shows the next one's texels.
- **In a picture 255 is a hole**, and among the letters it's 0.
- **`WAD2` is Quake's kind, and `WAD3` Half-Life's**, where every texture has a palette of its own. `has_palettes` tells them apart. It writes `WAD3` if the textures have palettes.
- **Quake's last 32 colours shine in the dark.** `to_texture` uses them only if its last argument is `.All`. In the smaller sizes each texel is then a hole, a lamp or a wall, whichever most of its pixels are, and never a mix.
