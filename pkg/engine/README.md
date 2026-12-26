# engine

A game that runs from level to level, as a library. [qcserver](../qcserver/README.md) has the rules but opens no file. This finds the program, the levels and the models that they need, loose or in PAKs, and keeps the game going.

[play](../play/README.md) puts a player around it, for a window or a terminal, and [bqserver](../../apps/bqserver/README.md) plays by a script.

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
- **A bad level doesn't end a game.** `enter` starts the new level in a copy of the server, and only a level that works takes the place of the old one. If a file is missing or damaged, `enter` fails, and the game can run on where it was.
- **Errors are values.** `message()` says in words what an `engine.Error` is about.
- **Words come last.** The rerelease's programs and levels send keys, such as `$qc_entered`, and what to fill in. `game.read_translation("fr")` finds the words, and a `Translation` turns what the events carry into text: `tell` in that language, and `read` in English, for guests, recordings and programs. Without the rerelease's files the keys show.

## Saving

```rust
let saves = engine.SaveFolder { path: std.path.OsPath.from_str("saves") }
let _ = saves.write("quick", game.save("the Slipgate Complex")?)?
let lost = game.resume(saves.read("quick")?)?
```

`save` needs players at this machine only, all of them alive, in a level that isn't over. `resume` goes to the save's level, and a save that's damaged leaves the game where it was. `lost` names what the program has no place for. That is empty, unless the program has changed or another engine made the save: [qcserver](../qcserver/README.md#saved-games) says which ones can. `start_save` takes the game as it is now, and leaves the writing to you, a few entities at a time.

A `SaveFolder` writes only in its own folder: `NAME.sav`, `NAME.cfg`, `NAME.txt` and recordings such as `NAME.dem`. It also says where in there a picture of the window goes. Programs can ask for a save by any name, so a name that could lead elsewhere is refused. `saves.names()` lists the saves in it, and `saves.newest_names()` has the newest first. Configs and texts go there too. `saves.keep_download("maps/NAME.bsp", bytes)` puts what a server gave into `downloads`, a folder beside the saves, and leaves a file alone that's there already. After `game.keep_files_in(saves)` the game finds these files, but only those that it has nowhere else. `game.read_save` and `game.read_config` look there first, and then in the game's folders.

Programs write files as well, with `fopen` and the like. After `game.keep_files_in(folder)` they can do that in `data`, a folder beside the saves, and only there. They read what is in it first, and then the game's own files, but no configs, as those can have a player's passwords. `read_program_file` and the three beside it are what a layer of `qcvm.Console` calls for this. Without such a layer a program finds no files.

## A game that runs elsewhere

`game.visit(map, title, models, sounds)` goes to a level whose game runs on another machine, or ran long ago in a recording. Nothing of the program runs then, and `game.server` only knows its way around: where the water is, and what the models are called.

## Where it looks

`GameFiles.in_folders` takes the folders of a game, the best first. [shelf](../shelf/README.md) finds those of a mod or a mission pack, and `files.find_program()` the `progs.dat` in them. With `with_level`, a level from anywhere else can be played too, and what lies around it counts before all that.

`GameFiles.new` is for a level and a program that somebody named. A level is looked for in the game folder of the first level, then in that of the program, then in `id1` beside the first level's folder. The first level itself can be anywhere.

In each folder, loose files come before PAKs, and `pak1.pak` before `pak0.pak`.

More files are looked for in the same places. `maps/NAME.ent` replaces the entities of the level `NAME`, which is how the rerelease's `ctf` puts its flags into id's levels. `localization/loc_english.txt` has the words, as do those of five more languages, and in `loc_english_mod.txt` a mod has its own. `bots/navigation/NAME.nav` has the ways through a level for [monsters](../qcserver/README.md#monsters-that-know-the-way). It only counts if it's in the folder that the level comes from or a better one, since a mod can have another level of that name. If it's damaged, the console says so, and the level starts without.

In a game of Hexen II, `data1` takes the place of `id1`. There `strings.txt` has the texts, and `maplist.txt` names the levels that need another program than `progs.dat`: `enter` and `resume` change to that, and the players keep what they have.

Quake II and Half-Life have no program in QuakeC. For their levels a game changes to [wander](../wander/README.md), which lets players look around, and back for the next one of Quake's. `Game.for_wandering(files)` starts with it, `game.wanders()` says so, and `game.has_own_program = true` leaves all levels to the program that the game began with. `GameFiles.around(level, game)` has the folder of such a level, with `baseq2` or `valve` beside it.

`find_program` is for a level that comes without the name of a program. It takes the `progs.dat` of the level's own game, or else that of `id1`.

`game.read_map()` and `game.read_files(names)` are for a host that shows the level: the file of the level that the game is on, and whichever others it needs, from the same places. A name that no place has is left out. `game.find_first(names)` says which of several files the game would take, such as a track of music as `.ogg` or `.mp3`.

## What a guest may have

`game.read_gift("maps/NAME.bsp")` reads a file for somebody who lacks it, unless it's part of a game that people buy:

- What's in the folders of id's, Raven's and Valve's games and their mission packs stays, but for loose files in `id1`, where people put levels of their own.
- A loose file in `id1` stays too if a PAK beside it has one of that name, or if there's no PAK to tell by.
- So does a mod's file if id's game has one of that name. Guests have that already.

## The files

| File | |
|---|---|
| [engine.blood](engine.blood) | `Game`: entering levels and running frames |
| [files.blood](files.blood) | `GameFiles`: finding and reading what a game needs |
| [hexen.blood](hexen.blood) | The files that only Hexen II has |
| [ways.blood](ways.blood) | The ways through a level, for monsters |
| [wander.blood](wander.blood) | Levels of Quake II and Half-Life, for looking around in |
| [saves.blood](saves.blood) | Saving a game, and going on from a save |
| [gifts.blood](gifts.blood) | Which files a guest of the game may have |
| [configs.blood](configs.blood) | Finding files with commands for the console |
| [save_folder.blood](save_folder.blood) | `SaveFolder`: what a player keeps |
| [program_files.blood](program_files.blood) | The files that programs read, write and search for |
| [translation.blood](translation.blood) | `Translation`: the words for the rerelease's texts, in the player's language and in English |
| [error.blood](error.blood) | Why a game can't go on |
