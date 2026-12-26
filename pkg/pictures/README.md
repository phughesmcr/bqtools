# pictures

Reads the pictures that mods have in files of their own: skies, and textures that stand for those of a level.

```text
let picture = pictures.read(file)?      // an image.Image: `w`, `h`, and four bytes for each texel
```

It takes a TGA, a PCX, or any that Blood's `image` package reads, such as a PNG or a JPEG, and goes by what's in the file, not by its name. DDS files aren't read.

A damaged file gives an `image.Error`, and so does a picture with a side of more than 8192 texels. One that ends too early is read as far as it goes, and the rest is 0.

It has `caps: []`, so it can't open a file.
