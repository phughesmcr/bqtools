# shelf

What there is to play on this computer: where Quake and Hexen II are, and Quake II and Half-Life to look around in, which games and mods are there, and what their levels are called. It only reads.

```text
for home in shelf.find_homes(shelf.likely_places([here])) {     // every Quake and Hexen II there is, the best first
    for game in home.games() {                  // `hipnotic`, "Scourge of Armagon"
        let search = home.search([game.folder.clone()])?     // where its files are, for `disk` and `engine`
        shelf.read_levels(search)               // `hip1m1`, "The Pumping Station", from `hipnotic`
    }
}
```

| File | |
|---|---|
| [homes.blood](homes.blood) | Finds the folders with Quake or Hexen II in them, which this calls homes |
| [hexen.blood](hexen.blood) | What's different for Hexen II |
| [wander.blood](wander.blood) | Quake II and Half-Life, whose levels are only for looking around in |
| [shops.blood](shops.blood) | Where Steam, GOG and Epic put them |
| [games.blood](games.blood) | The games in a home, what they're called and where their files are |
| [levels.blood](levels.blood) | The levels of a game, with their names and what they're for |

## Where it looks

A home is a folder with `id1` in it, `data1` for Hexen II, `baseq2` for Quake II or `valve` for Half-Life, and that has to have a PAK or something else of a game. A folder with two of them is two homes. `likely_places` has these, and `find_homes` keeps all that it finds there:

1. The folders that it's given, such as the one that the player is in, and those that they are in. So a program works from inside of Quake's folder.
2. `$QUAKE_BASEDIR`, if that's set.
3. In the player's own folder: `.quake`, `quake`, `games/quake` and `.local/share/quake`, some of them in capitals too.
4. `games/quake` and `quake` in `/usr/share`, `/usr/local/share` or whatever `$XDG_DATA_DIRS` says, then `/usr/local/games/quake`, `/usr/games/quake`, `/opt/quake` and `/Applications/Quake`.
5. Steam, on a Mac or on Linux, also from Flatpak or Snap, with the folders on other disks that its list names.
6. What Heroic and Legendary have installed, which bring GOG's and Epic's games to a Mac and to Linux. Then a few places in Wine.
7. Hexen II after all of those, so that a player with both begins with Quake: `.hexen2`, `hexen2`, `Hexen II` and a few more in the player's own folder, the same places of the system, and Steam's `Hexen 2`. GOG's comes with the lists above.

8. Quake II and Half-Life last: `.quake2`, `quake2`, `half-life` and a few more in the player's own folder, `games/quake2` and `quake2` of the system, and Steam's `Quake 2` and `Half-Life`.

After each home come those in folders inside of it. The shops put the 2021 re-release into the folder `rerelease` of the old game, and there it's the re-release that comes first.

It doesn't look into `Documents` or `Downloads`, since a Mac would ask the player about that. A player with Quake somewhere else names the folder once, and an app can keep it.

## What a game is called

A mod can say it in the first line of `descript.ion`, or in a `mapdb.json` like the re-release's. There's a short list for the mission packs and a few mods that everybody knows. Any other goes by its folder. Hexen II's demo says so in the list, as it has no `village1`.

Where Quake and Hexen II share a folder, the program of a mod says which of them it's for. A mod without one is in both lists, and in that of Quake II if it's in the same folder. `hw` and `siege` are in none, as they only play on servers of HexenWorld.

A level's name is in its entities, or in Hexen II the number of a line in `strings.txt`, so `read_levels` looks into every level, but only at that part. All 75 of Arcane Dimensions with those of Quake take 7 ms on an M4 Pro. It uses one core, since more of them didn't make it faster. In a ZIP levels are compressed, so there it has to unpack them whole.

The entities also say what a level is for, which is `Level.purpose`: a quest, an arena for players against each other, or a horde. An arena has two places for a deathmatch or more, and no monsters, or fewer than those places and nowhere for players who go together. The re-release has a list of this in `mapdb.json`, but only for some of its games, and mods have none.

Levels that nobody can start in aren't listed. That leaves out the boxes of ammunition, which are levels to Quake too.

## What it trusts

Nothing. The lists of the shops, the names in them and the levels can say anything. A file that makes no sense counts as one that isn't there, and the others still count. `Home.search` takes the name of a game only if that's a folder right in the home, as somebody typed it.
