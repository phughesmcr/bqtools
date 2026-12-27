# bqpack

Lists, unpacks and makes the archives that a game's files are in: PAK, PK3 and WAD. It packs a finished mod, and turns pictures into textures for a map. It takes the place of QPakMan, and of `fteqcc` for archives.

```bash
blood build bqpack.main
./bqpack make pak0.pak mymod          # a PAK of all files in the folder mymod
./bqpack make mymod.zip mymod         # the mod with its PAKs, to hand it out
./bqpack make castle.wad pictures     # a WAD of the pictures in a folder, for an editor and bqbsp
./bqpack unpack castle.wad            # and pictures again, in the folder castle
```

[All commands](../../docs/reference/bqpack.md) have a page. [wad](../../pkg/wad/README.md), [pictures](../../pkg/pictures/README.md) and [disk](../../pkg/disk/README.md) read and write the files.
