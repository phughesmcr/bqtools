# engine

A game that runs from level to level, as a library. [qcserver](../qcserver/README.md) has the rules but opens no file. This finds the program, the levels and the models that they need, loose or in PAKs, and keeps the game going. [play](../play/README.md) puts a player around it, and [bqserver](../../apps/bqserver/README.md) plays by a script.

## Using it

This program walks forward for a minute, from level to level if there's an exit in the way. Its package has `engine`, `qcserver` and `qcvm` among its `deps`, and it runs beside Quake's `id1` folder:

```rust
namespace walk

/// Walks forward for a minute, and prints which level that ends on.
pub fn main() fails { engine.Error, qcvm.Fault.Kind } {
    provide { std.sys.Host, qcvm.Console.Stdout } {
        let map = std.path.OsPath.from_str("id1/pak0.pak:maps/start.bsp")
        let .Some(program) = engine.find_program(map) else { return std.sys.Stdio.eprintln("no progs.dat") }
        let game = engine.Game.new(engine.read_program(program)?, engine.GameFiles.new(program, map))
        let player = game.server.join("ranger", 0)?
        let _ = game.enter(engine.level_name(map))?
        while game.clock < 60.0 {
            game.server.set_input(player, qcserver.Input { forward: 400.0 })?
            let _ = game.frame(qcserver.FRAME)?
            if game.wanted_level() is .Some(next) { let _ = game.enter(next)? }
        }
        std.sys.Stdio.eprintln("ended on ${game.map}")
    }
}
```

- **The host is in charge.** It says how much time goes by, sets what the players do with `game.server`, takes the events from there, and decides when to go to the level that the game wants.
- **A bad level doesn't end a game.** If a file is missing or damaged, `enter` fails, and the game can run on where it was.
- **Another program** takes over with `game.adopt(program)`, [on this level](../qcserver/README.md#another-program-while-it-runs) and on those that follow.
- **`message()` says in words** what an `engine.Error` is about.
- **Texts come last.** The re-release's programs and levels send keys, such as `$qc_entered`, and what to fill in. `game.read_translation("fr")` finds the words, and a `Translation` turns what the events carry into text: `tell` in that language, and `read` in English, for guests, recordings and programs. Without the re-release's files the keys show.

## Saving

```rust
let saves = engine.SaveFolder { path: std.path.OsPath.from_str("saves") }
let _ = saves.write(.Save, "quick", game.save("the Slipgate Complex")?)?
let lost = game.resume(game.read_save("quick", saves)?)?
```

`save` needs players at this machine only, all of them alive, in a level that isn't over. `resume` goes to the save's level. A damaged save leaves the game where it was. `lost` names what the program has no place for, if the program has changed or another engine made the save: [qcserver](../qcserver/README.md#saved-games) says which ones can. `start_save` takes the game as it is now, and leaves the writing to you, a few entities at a time.

A `SaveFolder` writes only in its own folder: `NAME.sav`, `NAME.cfg`, `NAME.txt` and recordings such as `NAME.dem`. Programs can ask for a save by any name, so a name that could lead elsewhere is refused. `saves.names()` lists the saves in it, and `saves.newest_names()` has the newest first.

`saves.for_server(address)` is a folder in it for one server alone, and `keep_download("maps/NAME.bsp", bytes)` puts a file from that server there. `saves.room_of_downloads()` says how much the files from all servers take on the disk. After `game.use_downloads(.Some(folder))`, the game finds in this folder what it has nowhere else, and after `game.use_downloads(.None)` nothing from any server.

`saves.start_log()` begins a file, `qconsole.log`, and `log.add(text)` adds to it. All of that is in the file whatever becomes of the program.

After `game.keep_files_in(saves)`:

- `game.read_save` and `game.read_config` look into the `SaveFolder` first, and then into the game's folders.
- Programs can write files, with `fopen` and the like, but only in `data`, a folder beside the saves. They read what is in it first, and then the game's own files, but only of the kinds that games have. Configs and an engine's logs can have a player's passwords, so programs don't get those. For this, provide `engine.ProgramFiles` after a layer that prints, such as `qcvm.Console.Stdout`.

## A game that runs elsewhere

`game.visit(map, title, models, sounds)` goes to a level whose game runs on another machine, or ran in a recording. Nothing of the program runs then, and `game.server` only knows its way around: where the water is, and what the models are called.

## Where it looks

`GameFiles.in_folders` takes the folders of a game, the best first. [installs](../installs/README.md) finds those of a mod or a mission pack, and `files.find_program()` the `progs.dat` or `qwprogs.dat` in them. The best folder that has one counts, and there `progs.dat` comes first. With `with_level`, a level from anywhere else can be played too, and the files around it count before all others.

`GameFiles.new` is for a level and a program that the player named. A level is looked for in the game folder of the first level, then in that of the program, then in `id1` beside the first level's folder. In each folder, loose files come before PAKs, and `pak1.pak` before `pak0.pak`. [disk](../disk/README.md) has the whole order. `find_program` finds the program of the level's own game, or else that of `id1`.

These files count too, from the same places:

| File | What it has |
|---|---|
| `maps/NAME.ent` | Entities in place of the level's own |
| `maps/NAME.vis`, or `id1.vis` in `id1` | What can be seen from where, so that water can be see-through. It only counts from the level's own folder or a better one, if it's for this version of the level, and if `external_vis` isn't 0 |
| `localization/loc_english.txt`, and five more languages | The texts of the re-release. `loc_english_mod.txt` has a mod's own |
| `bots/navigation/NAME.nav` | The ways through a level for [monsters](../qcserver/README.md#monsters-that-know-the-way). It only counts from the level's own folder or a better one |
| `strings.txt`, `maplist.txt` | Hexen II's texts, and which levels need another program than `progs.dat`. `enter` and `resume` change to that, and the players keep what they have |

In a game of Hexen II, `data1` takes the place of `id1`.

For a level of Quake II or Half-Life a game changes to [wander](wander/README.md), which lets players look around, and back for the next one of Quake's. `Game.for_wandering(files)` starts with it, `game.wanders()` says so, and `game.has_own_program = true` leaves all levels to the program that the game began with. A mod for Quake can have levels in Half-Life's format: one beside the mod's own program runs that. `GameFiles.around(level, game)` has the folder of such a level, with `baseq2` or `valve` beside it.

`game.read_map()` and `game.read_files(names)` are for a host that shows the level. A name that no place has is left out. `game.find_first(names)` says which of several files the game would take, such as a track of music as `.ogg` or `.mp3`.

## What a guest may have

`game.read_gift("maps/NAME.bsp")` reads a file for a player who lacks it, unless it's part of a game that people buy. These stay:

- What's in the folders of id's, Raven's and Valve's games and their mission packs, but for loose files in `id1`, where people put levels of their own.
- A loose file in `id1` if a PAK beside it has one of that name, or if there's no PAK to tell by.
- A mod's file if id's game has one of that name. Guests have that already.
