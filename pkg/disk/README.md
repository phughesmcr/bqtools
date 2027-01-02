# disk

Finds a game's files, reads them and saves new ones. Quake keeps nearly all its files in a few large ones, `pak0.pak` and so on, and here a path can lead into one: `pak0.pak:maps/e1m1.bsp`. The ZIPs that other engines and the re-release use, `.pk3` and `.kpf`, are read in the same way.

```text
let bytes = disk.read(path)?                            // a file, or one in a PAK
let start = disk.read_part(path, 0, 124)?               // only some bytes of it
let names = disk.members(pak)?                          // what is in a PAK or a ZIP

let game = disk.SearchPath { folders: [mod, id1] }
let files = game.read(wanted)                           // what there is of so many files
files.bytes                                             // by their names
files.damaged                                           // and why those here can't be read
game.find_broken()                                      // archives that nothing comes out of, and why
game.find_first(["music/track02.ogg", "music/track02.mp3"])   // the one that the game would take
game.find_matching("maps/*.bsp")                         // every level, and where it is
game.find_matching("sound/*/*.wav")                      // every file that a pattern fits, with its size

disk.with_ending(path, ".map")                         // `room.map` for `room`, if that's what there is
disk.save(path, bytes, sources)?

disk.files_under(folder)?                              // every file in a folder and those in it, in order
disk.pak_to_bytes(files)?                              // a new PAK of `disk.NewMember`s, each a path and its bytes
disk.zip_to_bytes(entries)?                            // a new ZIP, of what `member.compress()` gave for each
disk.stays_inside(name)                                // whether a name from an archive is safe to write to
```

**A `SearchPath`** looks where an engine would:

- The first folder wins, also with `find_first` if its file comes later in the list.
- In a folder, loose files come first. Then come the archives without a number, such as `textures.pk3` or `mymod.pak`, and then `pak1.pak` before `pak0.pak`. Among each of these two, a `.pk3` comes before a PAK. That's FTEQW's order, so an archive that somebody adds beats the game's own. Ironwail only opens `pak0.pak`, `pak1.pak` and so on.
- Of two archives without a number the later name wins, so `b.pak` beats `a.pak`. FTEQW takes the one that was written last, and goes by the names only if both are as old. For it, numbers also end at the first gap: a `pak3.pak` without a `pak2.pak` counts as one without a number.
- A `.zip` in a game's folder isn't part of the game, as in FTEQW, but its levels are there: `new.bsp`, `maps/new.bsp` and `new/maps/new.bsp` in it are all `maps/new.bsp`, and the sky, sounds, music, models and textures beside `maps` come along. Everything else counts before them. A ZIP with a program or an archive in it is a whole mod, and brings nothing. A `SearchPath` can have such a ZIP as one of its folders.
- Capitals don't matter, not on Linux either: Steam has `Id1/PAK0.PAK`, and mods ask for `progs/Ogre.mdl`.
- One damaged file doesn't keep the others from being read.
- `maps\e1m1.bsp` in an archive is `maps/e1m1.bsp`, as in FTEQW.
- A name that leads out of the folders, such as `../secret`, finds nothing. Neither does one that Windows has for a device, such as `con`, on any system.

**`save`** writes to a new file, which then takes the place of the old one, so the old one stays if something goes wrong. It refuses to write over a file that the new one was made from.

**A new archive** has its files in the order of their names and no dates, so the same files always make the same bytes. If there are names that a game couldn't find, such as two that differ only in capitals, `Unfit` lists them all. Each file is compressed in a call of its own, so [bqpack](../../apps/bqpack/README.md) does that on every core.

An archive isn't loaded whole to read one file. These are the limits, as archives also come from strangers:

- An archive whose files add up to more than it has is refused, since they would have to share their bytes.
- At most 1 GB comes out of ZIPs in one `read`, for one file or for all of them. What's past that is in `damaged`.
- A ZIP can have a program in front that unpacks it, as in FTEQW. One of more than 4 GB can't be read, and `zip_to_bytes` makes none. It also refuses a file of more than 1 GB.
