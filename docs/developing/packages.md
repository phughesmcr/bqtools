[All pages](../README.md) / Developing

# Packages

What each package is for. They're in [pkg/](../../pkg/), and each has a README with an example and what it does differently. The [programs](../reference/programs.md) in [apps/](../../apps/) are built from them.

## QuakeC

| | |
|---|---|
| [quakec](../../pkg/quakec/README.md) | Parses, checks and writes QuakeC |
| [qcc](../../pkg/qcc/README.md) | Compiles it |
| [b2qc](../../pkg/b2qc/README.md) | Turns a game in Blood into QuakeC |
| [qc2b](../../pkg/qc2b/README.md) | Turns QuakeC into a game in Blood |
| [classes](../../pkg/classes/README.md) | Finds what a level can have in the comments of a program, and writes it for an editor |
| [progs](../../pkg/progs/README.md) | Reads, checks and writes compiled programs |
| [qcvm](../../pkg/qcvm/README.md) | Runs them: the virtual machine |
| [decompiler](../../pkg/decompiler/README.md) | Turns a program back into QuakeC, and compares two programs |
| [compat](../../pkg/compat/README.md) | Says which engines have what a program calls, from tables of what five of them have |
| [qc](../../pkg/qc/README.md) | Stands in for the engine when a game in Blood is tested |

## Levels

| | |
|---|---|
| [mapfile](../../pkg/mapfile/README.md) | Reads and writes the `.map` files of editors |
| [mapc](../../pkg/mapc/README.md) | Turns a map into a level |
| [mapbuild](../../pkg/mapbuild/README.md) | Finds what goes into a level, and takes it from its map to one with light in one go |
| [vis](../../pkg/vis/README.md) | Works out what can be seen from where |
| [light](../../pkg/light/README.md) | Works out the light |
| [bsp](../../pkg/bsp/README.md) | Reads and writes levels |
| [bsp2map](../../pkg/bsp2map/README.md) | Turns a level back into a map |
| [collide](../../pkg/collide/README.md) | Says whether a box can move from here to there in a level, and what can be seen from where |
| [nav](../../pkg/nav/README.md) | Finds ways through a level, by the re-release's files for its bots |
| [wayfinder](../../pkg/wayfinder/README.md) | Finds a way for a player through any level, from its file alone |

## The game

| | |
|---|---|
| [qcserver](../../pkg/qcserver/README.md) | Runs a level: physics, monsters and players |
| [seen](../../pkg/seen/README.md) | Has the values for what a player sees, hears and does, wherever the game runs |
| [engine](../../pkg/engine/README.md) | Takes a game from level to level, and saves it |
| [play](../../pkg/play/README.md) | Adds a player to it, for any screen |
| [menu](../../pkg/menu/README.md) | Has the pages of the menu, and what a key does on each |
| [agent](../../pkg/agent/README.md) | Plays a game by lines of text, for an agent, a script or a test |
| [qcclient](../../pkg/qcclient/README.md) | Runs a mod's own status bar, view and menu |
| [live](../../pkg/live/README.md) | Compiles a game's code or makes its level after each change, for a game that goes on with it, and watches the files of its effects |
| [console](../../pkg/console/README.md) | Commands, settings and key bindings |

## Picture

| | |
|---|---|
| [scene](../../pkg/scene/README.md) | Has all that a player sees in a level, at any time between two frames |
| [render](../../pkg/render/README.md) | Draws a level in software, on every core |
| [drawcalls](../../pkg/drawcalls/README.md) | Prepares the same picture for any graphics card |
| [metal](../../pkg/metal/README.md) | Draws with the graphics card of a Mac, with Metal |
| [glcommon](../../pkg/glcommon/README.md) | Has the steps and the shaders for OpenGL ES 3 and WebGL 2 |
| [gles](../../pkg/gles/README.md) | Draws with a graphics card on Linux and Windows, with OpenGL ES 3 |
| [automap](../../pkg/automap/README.md) | Has the plan of a level, seen from above |
| [sheets](../../pkg/sheets/README.md) | Puts a game's own pictures and letters over the view, as in its bar and its menus |
| [lettering](../../pkg/lettering/README.md) | Keeps the letters of a game's font in text, and the messages that show for a while |
| [models](../../pkg/models/README.md) | Reads monsters, items and sprites |
| [effects](../../pkg/effects/README.md) | Reads the files in which a mod describes effects of its own |
| [look](../../pkg/look/README.md) | Has the effects of plain Quake as a file, and draws the pictures for them |
| [particles](../../pkg/particles/README.md) | Moves sparks, blood, smoke and splashes, and plays the effects of mods |

## Sound

| | |
|---|---|
| [hearing](../../pkg/hearing/README.md) | Knows which sounds and which music a player hears in a game |
| [sound](../../pkg/sound/README.md) | Mixes what a player hears |
| [music](../../pkg/music/README.md) | Reads music from Ogg Vorbis, MP3, Opus, FLAC and WAV files |
| [midi](../../pkg/midi/README.md) | Plays MIDI music with a Mac's synthesiser |
| [speaker](../../pkg/speaker/README.md) | Sends sound to the speakers |

## Network

| | |
|---|---|
| [protocol](../../pkg/protocol/README.md) | The messages of Quake's servers and players |
| [wire](../../pkg/wire/README.md) | What every connection needs: the address of a server, packets, what waits to be sent, and lengths of time |
| [qw](../../pkg/qw/README.md) | The messages of QuakeWorld, and a player's side of the connection |
| [nq](../../pkg/nq/README.md) | The connection of Quake's own protocol, and a player's side of it |
| [net](../../pkg/net/README.md) | The server's side of the connections in both protocols, and a search for games to join |
| [netserver](../../pkg/netserver/README.md) | Opens a game to players on other machines, in both protocols |
| [lobby](../../pkg/lobby/README.md) | Lets others into a player's own game, looks for theirs, and keeps the passwords |
| [netclient](../../pkg/netclient/README.md) | Joins such a game, or plays a recording of one, for any screen |
| [movement](../../pkg/movement/README.md) | Moves a QuakeWorld player, the same way on both sides |
| [demo](../../pkg/demo/README.md) | Reads and writes recorded games |

## Input

| | |
|---|---|
| [input](../../pkg/input/README.md) | Holds the mouse in the window and measures how far it moves, and says where each letter is on the keyboard |
| [keys](../../pkg/keys/README.md) | Has what a key is called on any screen, and knows which are down |
| [gamepad](../../pkg/gamepad/README.md) | Reads gamepads, and shakes them |
| [padcontrols](../../pkg/padcontrols/README.md) | What a gamepad's buttons and sticks do in a game |

## Files

| | |
|---|---|
| [disk](../../pkg/disk/README.md) | Finds, reads and saves a game's files, also in PAK and ZIP archives |
| [installs](../../pkg/installs/README.md) | Finds the Quake, the mods and the levels on a computer |
| [tool](../../pkg/tool/README.md) | What our tools for the command line share |
| [mapping](../../pkg/mapping/README.md) | What those of them for levels share, such as the options of older tools |
| [wad](../../pkg/wad/README.md) | Reads and writes WAD files |
| [miptex](../../pkg/miptex/README.md) | Reads and writes textures, and has the palettes for them |
| [pictures](../../pkg/pictures/README.md) | Reads TGA, PCX, PNG and JPEG |
| [words](../../pkg/words/README.md) | Splits text into words and numbers, as the engines do, and reads the marks that colour its letters |
| [vec](../../pkg/vec/README.md) | Points, directions and angles, rounded as the engines do |
| [checksum](../../pkg/checksum/README.md) | The checksums by which engines compare files |
| [ear](../../pkg/ear/README.md) | Hears what's typed into a program that has other things to do |
| [dynlib](../../pkg/dynlib/README.md) | Finds the system's libraries for the packages that call them |
| [slot](../../pkg/slot/README.md) | Changes what lies in an `Option`, without a copy of it |
| [corrupt](../../pkg/corrupt/README.md) | Damages files at random, for tests |
| [answers](../../pkg/answers/README.md) | Has what FTEQW, fteqcc and ericw-tools make of our own QuakeC and maps, for tests |

## Rules

There's no C of our own. The packages for devices and graphics cards call the system from Blood, and no other package here uses a raw pointer. [vendor/](../../vendor) has copies of two libraries by others: [Blood's parser](../../vendor/blood_syntax/NOTICE.md) and [korotkoff](../../vendor/korotkoff/NOTICE.md)'s decoders for music.

## Examples

| | |
|---|---|
| [hop](../../examples/hop/README.md) | A small mod with all the parts of a large one, step by step |
| [bar](../../examples/bar/README.md) | A status line in a `csprogs.dat`, step by step |
| [hello](../../examples/hello/README.md) | The smallest program, in QuakeC and in Blood |
| [lamps](../../examples/lamps/README.md) | A light switch, translated there and back |
| [tour](../../examples/tour/README.md) | The parts of Blood that run on Quake's virtual machine |
| [slice](../../examples/slice/README.md) | A door and a dog from Quake, translated by hand |
| [horde](../../examples/horde/README.md) | A complete mod in Blood: ten waves of machines |
| [forge](../../examples/forge/README.md) | Makes horde's textures and models by rule, and mixes its sounds from recordings |
| [mason](../../examples/mason/README.md) | Builds the foundry, a level for horde, as a map for an editor |
| [echo](../../examples/echo/README.md) | A small game that isn't Quake, in QuakeC, with a font, MP3 files and a menu of its own |
