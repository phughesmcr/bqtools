# disk

Finds a game's files, reads them and saves new ones. Quake keeps nearly all its files in a few large ones, `pak0.pak` and so on, and here a path can lead into one: `pak0.pak:maps/e1m1.bsp`. Nearly every tool here reads its files this way.

```text
let bytes = disk.read(path)?                            // a file, or one in a PAK
let names = disk.pak_members(pak)?                      // what is in a PAK

let game = disk.SearchPath { folders: [mod, id1] }
let files = game.read(wanted)                           // what there is of so many files
files.bytes                                             // by their names
files.damaged                                           // and why those here can't be read
game.find_first(["music/track02.ogg", "music/track02.mp3"])   // the one that the game would take

disk.save(path, bytes, sources)?
```

A `SearchPath` looks where an engine would: the first folder wins, in a folder a loose file comes before one in a PAK, and `pak1.pak` before `pak0.pak`. With `find_first` a file in the first folder also wins if its name comes later in the list. One damaged file doesn't keep the others from being read. The names come from levels and programs, so one that leads out of the folders, such as `../secret`, finds nothing.

`save` writes to a new file, which then takes the place of the old one. If something goes wrong in between, the old one is still there. It refuses to write over a file that the new one was made from.

| File | |
|---|---|
| [pak.blood](pak.blood) | PAKs, and paths that lead into them |
| [search.blood](search.blood) | A game's folders |
| [save.blood](save.blood) | Sources that are text, and saving |

A PAK of hundreds of megabytes isn't loaded to read one file. Its directory says where that is.
