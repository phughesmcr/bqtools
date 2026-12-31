# look

How the explosions, shots, smoke and blood of plain Quake look here, in place of its dots. It's an effect file, as a mod could bring one, and the pictures for it. No picture comes from a game or a mod, and none has to be downloaded: numbers alone draw them, the same ones on every machine.

```text
let book = effects.Book.new()
let complaints = book.read_effect_info(look.QUAKE)      // TE_EXPLOSION, TR_ROCKET and the others
let smoke = look.draw(.Smoke, 0)                        // 64 by 64 texels, and three more kinds of it
```

## Another look

The file is [quake.blood](quake.blood). To change something, copy the lines of an effect into an `effectinfo.txt` in the game's folder and edit them there: an effect of the game counts, and not ours of that name. [effects](../effects/README.md) says what the words mean, also those that DarkPlaces doesn't know.

What a player sees of it is up to [their settings](../../docs/playing/like-quake.md).

## What it costs

A few large sheets cost more than hundreds of sparks, as each pixel under them is mixed once for each. So an explosion has 26 sheets of fire and smoke, and 70 sparks.
