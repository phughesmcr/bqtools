# pictures

Reads the pictures that mods have in files of their own: skies, and textures that stand for those of a level.

```text
let picture = pictures.read(file)?      // an image.Image: `w`, `h`, and four bytes for each texel
```

It takes a TGA, a PCX, or any that Blood's `image` package reads, such as a PNG or a JPEG, and goes by what's in the file, not by its name. DDS files aren't read. As in FTEQW, only the bits of a pixel say whether a TGA can be clear, and what a newer one has at its end counts for nothing. A packed TGA whose last run goes on past the picture is refused.

The skin of a QuakeWorld player is a PCX whose colour numbers count. `read_texels` gives those, up to a size that the caller names.

A damaged file gives an `image.Error`, and so does a picture with a side of more than 8192 texels, or with more than 32 million in all. `pictures.size` says how large one is without decoding it, and 0 by 0 for those. A PCX that ends too early is read as far as it goes, and the rest is 0.

It has `caps: []`, so it can't open a file.
