# effects

What a mod's own effects are: smoke, sparks and lights that come at the call of a name. It reads the files that say so for DarkPlaces into one description. [particles](../particles/README.md) plays that, and a program for something else can use it too: this package knows no renderer and no server.

```text
let book = effects.Book.new()
let complaints = book.read_effect_info(text)       // effectinfo.txt
complaints.append_move(book.read_cells(list))      // particles/particlefont.txt, if there's one
let number = book.find("TE_EXPLOSION")
```

An `Effect` has a name and some `Burst`s, and each of those is particles of one kind, or a light, or both. `cells` says which part of which picture each one shows.

A description says how a particle starts and how much changes in a second, and never what happens in a frame. So its age alone says where it is, and the number of frames a second makes no difference.

| | |
|---|---|
| `effectinfo.txt` | A line `effect NAME` starts a burst, and those after it say more about it. Several with one name come together. |
| `particles/particlefont.txt` | Which part of which picture has which number. Without it, `particles/particlefont` is a sheet of 8 by 8. |

What is wrong with a file comes back as lines for the console, and the rest of the file counts. A word that nobody knows is named once. There's room for 4096 bursts.

## Differences

- **A damaged line is left out.** DarkPlaces stops reading there, and all the effects after it are missing.
- **A burst that goes on without a `trailspacing` comes 60 times a second.** DarkPlaces has it come in every frame, so a faster computer makes a thicker flame.
- **What blood leaves on a wall (`stain…`) isn't there**, and neither are `lightcorona`, `lightcubemapnum` and `forcenearest`. They are read, and nothing shows them.
