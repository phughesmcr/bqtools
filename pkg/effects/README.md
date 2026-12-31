# effects

What a mod's own effects are: smoke, sparks and lights that come at the call of a name. It reads the files that say so for DarkPlaces and for FTEQW into one description. [particles](../particles/README.md) plays that, and a program for something else can use it too: this package knows no renderer and no server.

```text
let book = effects.Book.new()
let complaints = book.read_effect_info(text)       // effectinfo.txt
complaints.append_move(book.read_cells(list))      // particles/particlefont.txt, if there's one
let number = book.find("TE_EXPLOSION")

complaints.append_move(book.read_particles("weather", text, palette))   // particles/weather.cfg
let rain = book.find("weather.te_rain")
```

An `Effect` has a name and some `Burst`s, and each of those is particles of one kind, or a light, or both. `cells` says which part of which picture each one shows.

A description says how a particle starts and how much changes in a second, and never what happens in a frame. So its age alone says where it is, and the number of frames a second makes no difference.

| | |
|---|---|
| `effectinfo.txt` | A line `effect NAME` starts a burst, and those after it say more about it. Several with one name come together. |
| `particles/particlefont.txt` | Which part of which picture has which number. Without it, `particles/particlefont` is a sheet of 8 by 8. |
| `particles/NAME.cfg` | A block `r_part EFFECT { … }` for each burst, and one with a plus, `+EFFECT`, comes besides the others. Its effects are found as `NAME.EFFECT`. |

What is wrong with a file comes back as lines for the console, and the rest of the file counts. A word that nobody knows is named once. There's room for 4096 bursts, and as many cells, colours and stages, and up to 64 names in a row can bring each other along.

## Differences

- **A damaged line is left out.** DarkPlaces stops reading there, and all the effects after it are missing.
- **What a thing gives off in every frame of DarkPlaces comes 60 times a second.** A faster computer makes a thicker flame there.
- **FTEQW's effects are the same at any number of frames a second too.** Something that comes `perframe` comes 60 times a second.
- **Of what FTEQW's files can say, this is left out:** `sound`, `model`, `stains`, the text of a `shader`, `viewspace`, `rainfrequency` and with it rain from the textures of a sky, `spawntime`, `nostate`, `citracer`, `beamtexspeed`, and what filters a light. They are read, and nothing shows them. `if`, `r_effect`, `r_trail` and `spawnmode syncfield` are named as unknown.
- **What blood leaves on a wall (`stain…`) isn't there**, and neither are `lightcorona`, `lightcubemapnum` and `forcenearest`. They are read, and nothing shows them.
