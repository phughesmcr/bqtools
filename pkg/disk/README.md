# disk

Finds a game's files, reads them and saves new ones. Quake keeps nearly all its files in a few large ones, `pak0.pak` and so on, and here a path can lead into one: `pak0.pak:maps/e1m1.bsp`. The ZIPs that other engines and the rerelease use, `.pk3` and `.kpf`, are read in the same way. Nearly every tool here reads its files like this.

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
game.find_all("maps", ".bsp")                           // every level, and where it is
game.find_fitting("sound/*/*.wav")                      // every file that a pattern fits, with its size

disk.with_ending(path, ".map")                         // `room.map` for `room`, if that's what there is
disk.save(path, bytes, sources)?

disk.files_under(folder)?                              // every file in a folder and those in it, in order
disk.pak_to_bytes(files)?                              // a new PAK of `disk.NewMember`s, each a path and its bytes
disk.zip_to_bytes(entries)?                            // a new ZIP, of what `member.compress()` gave for each
disk.stays_inside(name)                                // whether a name from an archive is safe to write to
```

A `SearchPath` looks where an engine would: the first folder wins, in a folder a loose file comes before one in an archive, a `.pk3` before a PAK, and `pak1.pak` before `pak0.pak`. A `.zip` in a game's folder isn't part of the game, as it's more likely a download, and as in FTEQW only a path that names it leads into it. Capitals don't matter, on Linux neither: Steam has `Id1/PAK0.PAK`, and mods ask for `progs/Ogre.mdl`. With `find_first` a file in the first folder also wins if its name comes later in the list. One damaged file doesn't keep the others from being read. The names come from levels and programs, so one that leads out of the folders, such as `../secret`, finds nothing.

`save` writes to a new file, which then takes the place of the old one. If something goes wrong in between, the old one is still there. It refuses to write over a file that the new one was made from.

A new archive has its files in the order of their names and no dates, so the same files always make the same bytes. If there are names that a game couldn't find, such as two that differ only in capitals, `Unfit` lists them all. Compressing is what takes long, so each file is a call of its own, and [bqpack](../../apps/bqpack/README.md) makes them on every core.

| File | |
|---|---|
| [archive.blood](archive.blood) | Archives of any kind, and paths that lead into them |
| [pak.blood](pak.blood), [zip.blood](zip.blood) | PAKs, and ZIPs, which Blood's `zip` unpacks |
| [search.blood](search.blood) | A game's folders |
| [patterns.blood](patterns.blood) | Files by patterns such as `maps/*.bsp` |
| [pack.blood](pack.blood) | Makes PAKs and ZIPs |
| [save.blood](save.blood) | Sources that are text, and saving |

A PAK of hundreds of megabytes isn't loaded to read one file. Its directory says where that is, and nor is a ZIP. One of more than 4 GB can't be read. `fteqcc` writes a wrong number at the end of its ZIPs, and those are read all the same.
