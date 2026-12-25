# models

Reads what goes with a level. It takes bytes and never touches a file. A damaged file is refused.

```text
let palette = models.Palette.from_bytes(bytes)?    // `gfx/palette.lmp`: 256 colours
palette.rgb(224)                                   // red, green and blue
```

| File | |
|---|---|
| [palette.blood](palette.blood) | The colours that every texel is a number of |
| [error.blood](error.blood) | Why a file was refused |
