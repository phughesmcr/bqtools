# installs

Finds what there is to play on a computer: the folders of Quake, Hexen II, Quake II and Half-Life, the games and mods in them, and the names of their levels. It only reads.

```text
for install in installs.find_installs(installs.likely_places([here])) {     // every Quake and Hexen II there is, the best first
    for game in install.games() {                  // `hipnotic`, "Scourge of Armagon"
        let search = install.search([game.folder.clone()])?     // where its files are, for `disk` and `engine`
        installs.read_levels(search)               // `hip1m1`, "The Pumping Station", from `hipnotic`
    }
}
```

## Where it looks

An installation is a folder with `id1` in it, `data1` for Hexen II, `baseq2` for Quake II or `valve` for Half-Life, and with a PAK or other files of a game in that. A folder with two of them is two installations. `likely_places` has these places, and `find_installs` keeps all that it finds there:

1. The folders that it's given, such as the one that the player is in, and the folders around them.
2. `$QUAKE_BASEDIR`, if that's set.
3. In the player's own folder: `.quake`, `quake`, `games/quake` and `.local/share/quake`, some of them in capitals too.
4. `games/quake` and `quake` in `/usr/share`, `/usr/local/share` or whatever `$XDG_DATA_DIRS` says, then `/usr/local/games/quake`, `/usr/games/quake`, `/opt/quake` and `/Applications/Quake`.
5. Steam on a Mac or on Linux, also from Flatpak or Snap, with its folders on other disks.
6. Games from GOG and Epic that Heroic or Legendary have installed, then a few places in Wine.
7. On Windows, Steam and GOG where their installers put them, and what Epic says that it has installed. Where a player has put Steam somewhere else, only the registry knows, and this doesn't read it.
8. Hexen II: `.hexen2`, `hexen2`, `Hexen II` and a few more in the player's own folder, the same places of the system, and Steam's `Hexen 2`.
9. Quake II and Half-Life: `.quake2`, `quake2`, `half-life` and a few more in the player's own folder, `games/quake2` and `quake2` of the system, and Steam's `Quake 2` and `Half-Life`.

An installation inside another comes after it. Only the 2021 re-release, which the shops put into the folder `rerelease` of the old game, comes before it.

It doesn't look into `Documents` or `Downloads`, since a Mac would ask the player for permission.

## What a game is called

A mod can give its name in the first line of `descript.ion`, or in a `mapdb.json` like the re-release's. The mission packs and a few well-known mods are in a list here. Any other mod goes by its folder.

Where Quake and Hexen II share a folder, the program of a mod says which of them it's for. A mod without a program is in both lists, and in Quake II's if that is in the same folder. `hw` and `siege` are in none, as they only play on servers of HexenWorld.

A level's name is in its entities, or in Hexen II in a line of `strings.txt`. `read_levels` reads only that part of each level, except in a ZIP, where it has to unpack the whole.

`Level.purpose` says what a level is for: a quest, an arena or a horde. An arena has at least two places to start a deathmatch and no monsters, or fewer monsters than such places and no start for coop.

Levels in which nobody can start aren't listed, such as the boxes of ammunition.

## Damaged files

The lists of the shops, the names in them and the levels can hold anything. A file that makes no sense counts as missing, and the others still count. `Install.search` takes the name of a game only if that's a folder right in the installation.
