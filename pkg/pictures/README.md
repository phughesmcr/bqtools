# pictures

Reads the pictures that mods have in files of their own: skies, and textures that stand for those of a level.

```text
let picture = pictures.read(file)?      // an image.Image: `w`, `h`, and four bytes for each texel
```

What is in a file says what it is, and not its name. It can be a TGA, a PCX, or any that Blood's `image` package reads, such as a PNG or a JPEG. DDS files aren't read: the graphics card takes those as they are, and here they would only be a worse copy of the same picture.

A skin of QuakeWorld's players is a PCX whose numbers count, and not its colours. `read_texels` gives those, up to a size that the caller names.

It has `caps: []`, so it can't open a file. All 869 pictures of the mods at hand come out of it, Arcane Dimensions, Alkaline, Quoth and the re-release among them, and take 0.75 seconds on one core of an M4 Pro.

A damaged file gives an `image.Error`, and so does a picture with a side of more than 8192 texels. One that ends too early is read as far as it goes, and the rest has the colour 0.

| File | |
|---|---|
| [read.blood](read.blood) | Finds out what a file is |
| [tga.blood](tga.blood) | TGA: with a palette, in greys or in colours, packed or not |
| [pcx.blood](pcx.blood) | PCX with 256 colours, as Quake's own tools wrote it |
