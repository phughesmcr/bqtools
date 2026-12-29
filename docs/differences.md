[All pages](README.md) / More

# What's different on purpose

A mod or a level that works with other tools and engines has to work here. Apart from that, some things differ because they're faster, look better or always give the same result this way. Here is one for each part. The links have the others, with the reasons:

| Part | Compared with | One of the differences |
|---|---|---|
| [bqcc](reference/quakec-and-qcc.md) | `qcc` | It keeps an assignment that `qcc` can lose |
| [bqcc](reference/bqcc.md#two-kinds-of-quakec) | `fteqcc` | A parameter's default can be a name, such as `FALSE`. `fteqcc` passes nothing for it |
| [recover](../pkg/recover/README.md#differences) | `fteqcc` | A decompiled program is compiled again, and what isn't the same is named |
| [qcvm](../pkg/qcvm/README.md#differences) | FTEQW | A program's pointers can't leave its own memory |
| [qcserver](../pkg/qcserver/README.md#differences-from-fteqw-that-can-matter) | FTEQW | A fault in one monster's code doesn't end the game |
| [Live QuakeC](../pkg/qcserver/README.md#another-program-while-it-runs) | FTEQW | A monster goes on when the code that it was about to run is gone |
| [nav](../pkg/nav/README.md#differences) | FTEQW | Monsters in the re-release's levels can find their way around corners |
| [qcclient](../pkg/qcclient/README.md#differences) | Ironwail and FTEQW | A mod's program that fails doesn't end the game |
| [play](../pkg/play/README.md#differences) | FTEQW | Enter in the console runs what's typed, and nothing else |
| [Hexen II](../pkg/qcserver/README.md#hexen-ii) | Raven's engine | `restart` brings back the level and what you had as they were when you came |
| [Quake II, Half-Life](../pkg/engine/wander/README.md#how-it-differs-from-the-games) | The games | Doors open for a player who comes near, as nothing else would open them |
| [console](../pkg/console/README.md#differences) | FTEQW | A condition goes from left to right: `10 - 4 - 3` is 3, not 9 |
| [bqterm](playing/terminal.md#differences) | FTEQW | The view goes through the terminal, two pixels to a character |
| [bqwindow](playing/from-other-engines.md#differences) | FTEQW | The game is silent while another window is in front |
| [models](../pkg/models/README.md#differences) | FTEQW | Where a model's corners are in each pose is worked out once, when it's read |
| [render](../pkg/render/README.md#differences) | FTEQW | Each pixel chooses the size of its texture, and lamps fade smoothly |
| [sound](../pkg/sound/README.md#differences) | FTEQW | A sound that gives way to another fades out, and doesn't click |
| [vorbis](../pkg/vorbis/README.md#differences) | FTEQW | A track can repeat from its middle, if its comments say so |
| [mp3](../pkg/mp3/README.md#differences) | `ffmpeg` | Sound that is too loud is cut off at the loudest number |
| [protocol](../pkg/protocol/README.md#differences) | Quake | A number that is too large becomes the largest, not a small one |
| [nq](../pkg/nq/README.md#differences) | Quake and FTEQW | What got lost is sent again as soon as the connection allows |
| [net](../pkg/net/README.md#differences) | Quake and QuakeSpasm | A stranger costs a server no memory until it has proved that it's there |
| [serve](../pkg/serve/README.md#differences) | Quake and QuakeSpasm | A player who loses the connection stands still, and doesn't run off a ledge |
| [movement](../pkg/movement/README.md#differences) | QuakeWorld and FTEQW | Looking straight down doesn't change where forwards is |
| [qw](../pkg/qw/README.md#differences) | QuakeWorld and FTEQW | A download doesn't hold up the next level |
| [net](../pkg/net/README.md#differences) | Quake | It asks each neighbour at home, and doesn't broadcast |
| [particles](../pkg/particles/README.md#differences) | FTEQW | A spark flies the same way at any number of frames a second, and glows |
| [bqlevel](reference/bqlevel.md#differences) | ericw-tools | A level stays in the formats of its game |
| [bqpack](reference/bqpack.md#differences) | `fteqcc`, QPakMan | The same files always make the same archive |
| [mapfile](../pkg/mapfile/README.md#differences) | ericw-tools | A slanted texture gets the nearest angle in Quake's format |
| [mapc](../pkg/mapc/README.md#differences) | ericw-tools | Nothing is drawn inside of solid |
| [bsp2map](../pkg/bsp2map/README.md#differences) | ericw-tools | A wall that looks like a teleporter stays a wall |
| [vis](../pkg/vis/README.md#differences) | id's `vis` | Two places see each other, or neither does |
| [light](../pkg/light/README.md#differences) | id's `light`, ericw-tools | Light that a wall throws back comes from where the wall is bright |

Some differences go through all of it:

- **Long work runs on every core**, and what comes out is the same on any number of them.
- **Files aren't trusted.** A damaged program, level, texture or save is refused, or read as far as it makes sense.
