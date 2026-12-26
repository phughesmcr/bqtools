# shelf

What there is to play on this computer: where Quake is, which games and mods are there, and what their levels are called. It only reads.

```text
for home in shelf.find_homes(shelf.likely_places([here])) {     // every Quake there is, the best first
    for game in home.games() {                  // `hipnotic`, "Scourge of Armagon"
        let search = home.search([game.folder.clone()])?     // where its files are, for `disk` and `engine`
        shelf.read_levels(search)               // `hip1m1`, "The Pumping Station", from `hipnotic`
    }
}
```

| File | |
|---|---|
| [homes.blood](homes.blood) | Finds the folders with Quake in them, which this calls homes |
| [shops.blood](shops.blood) | Where Steam, GOG and Epic put Quake |
| [games.blood](games.blood) | The games in a home, what they're called and where their files are |
| [levels.blood](levels.blood) | The levels of a game, with their names |

## Where it looks

A home is a folder with `id1` in it, and `id1` has to have a PAK or something else of a game. `likely_places` has these, and `find_homes` keeps all that it finds there:

1. The folders that it's given, such as the one that the player is in, and those that they are in. So a program works from inside of Quake's folder.
2. `$QUAKE_BASEDIR`, if that's set.
3. In the player's own folder: `.quake`, `quake`, `games/quake` and `.local/share/quake`, some of them in capitals too.
4. `games/quake` and `quake` in `/usr/share`, `/usr/local/share` or whatever `$XDG_DATA_DIRS` says, then `/usr/local/games/quake`, `/usr/games/quake`, `/opt/quake` and `/Applications/Quake`.
5. Steam, on a Mac or on Linux, also from Flatpak or Snap, with the folders on other disks that its list names.
6. What Heroic and Legendary have installed, which bring GOG's and Epic's games to a Mac and to Linux. Then a few places in Wine.

After each home come those in folders inside of it. The shops put the 2021 re-release into the folder `rerelease` of the old game, and there it's the re-release that comes first.

It doesn't look into `Documents` or `Downloads`, since a Mac would ask the player about that. A player with Quake somewhere else names the folder once, and an app can keep it.

## What a game is called

A mod can say it in the first line of `descript.ion`, or in a `mapdb.json` like the re-release's. There's a short list for the mission packs and a few mods that everybody knows. Any other goes by its folder.

A level's name is in its entities, so `read_levels` looks into every level, but only at that part. All 75 of Arcane Dimensions with those of Quake take 3 ms on an M4 Pro. It uses one core, since more of them didn't make it faster. In a ZIP levels are compressed, so there it has to unpack them whole.

Levels that nobody can start in aren't listed. That leaves out the boxes of ammunition, which are levels to Quake too.

## What it trusts

Nothing. The lists of the shops, the names in them and the levels can say anything. A file that makes no sense counts as one that isn't there, and the others still count. `Home.search` takes the name of a game only if that's a folder right in the home, as somebody typed it.
