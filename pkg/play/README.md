# play

A game with somebody who plays it: keys, console, menu, saved games, view and sound, but no screen or speakers. [bqplay](../../apps/bqplay/README.md) puts it in a window, [bqweb](../../apps/bqweb/README.md) in a web page, and [agent](../agent/README.md) plays it by lines of text. [engine](../engine/README.md) runs the game below it, and [scene](../scene/README.md) has how it looks. For players, there's [a manual](../../docs/README.md#playing).

```text
provide { std.sys.Host, std.tasks.PoolTasks, play.Printed.Outside } {
    let app = play.App { defaults: "seta fov 100\n", has_menu: true }
    let s = play.Session.open(play.StartOptions { app, games: ["hipnotic"] }, .OnlyView, now)?
    let picture = render.Picture.new(1280, 720)
    loop {
        // Wait for a key, until `s.next_change()` at most.
        s.key(.Down(keys.Key { name: .Some("w"), code: 'w', text: "w" }), now)
        let _ = s.advance(now)?                                 // the game's frames that are due by now
        if s.round.seat.client.is_over { return }
        if s.draw(1.0, now, mut picture) is .Some(drawn) { .. } // show it with `picture.rgba_into(drawn.tone, mut bytes)`
    }
}
```

A time is any clock in seconds that only goes forward. Nothing here reads one, so a test plays a minute in no time.

`s.round` is the game: its level, its players and what they have set, wherever it runs. It knows nothing of the rest. `s.camera` is what the players see and hear of it, and `s.covers` what can lie over that: the console, the chat and the menus. An app mostly talks to `s`, which hands the work on.

## What an app does

- **Keys** go in as the strokes of [keys](../keys/README.md): down, again, up, or all up when the window loses them. A screen that can't tell when a key goes up says so with `s.round.seat.keyboard.releases = .Guessed`.
- **A mouse** turns the player with `s.turn_by(right, down)`, in degrees. A stick walks with `s.round.seat.client.controls.stick_right` and `stick_forward`. While the wheel of weapons shows, `s.round.lean_on_wheel(right, down)` takes the stick.
- **The view** comes from `s.draw`, at any time between the game's frames. `s.is_moving(now)` says whether another picture would differ from the last.
- **A camera of its own** goes into `s.camera.lens`, for an app that shows the game from anywhere in the level. The player's body shows then, and the game goes on as if nobody watched. It works for a recording too.
- **The status** comes as values: `play.gauges(status)`, `play.weapon(status)`, and in `s.round.seat.client` the messages, the console's text and how a level ended. An app with enough pixels uses the game's pictures: `play.read_art(s.round.game)` reads them, and `s.over_view(art, size, now)` says which go where, as the player wants the status, and how much of the window is left for the view.
- **A mod's own bar or view**, its `csprogs.dat`, is drawn by `s.over_view` too. If that says so, `s.round.seat.program` has the page, for [qcclient](../qcclient/README.md) to paint. An app that can't show pages starts with `set cl_nocsqc 1`.
- **The menu** is that of [menu](../menu/README.md), for an app that says `has_menu: true`. `s.menu_poster(art, size, now)` says what to draw where. A mod's own `menu.dat` is drawn with `s.draw_game_menu(size, now)`.
- **Sound** is for an app that says `hears: true`. `s.listen(mut piece)` fills a piece with what the player hears next, music included.
- **The network** is a `lobby.Network`. The app calls `s.poll_network(mut network, now)` in each turn of its loop, and [lobby](../lobby/README.md) has what comes of it. That joins games, looks for them, and lets others into the player's own. An app without a network says `is_alone: true`.
- **More players at one screen** are for an app that says `max_seats: play.MAX_SEATS`. `s.for_seat(1) { mut s => s.key(stroke, now) }` has the second player take the first one's place for a moment.
- **Loading a level** takes up to a second. An app that says `loads_in_background: true` has a `play.Helpers`, runs `play.run_load_tasks(helpers.load_tasks, helpers.outcomes)` in two tasks, and calls `s.poll_loading(helpers, now)` over and over. `draw` and `listen` go on meanwhile. Otherwise the app waits.
- **Code that changes while it runs** is for an app that says `compiles: true`. It runs `live.work` of [live](../live/README.md) in a task, with the `requests` and `builds` of the same `helpers`, calls `s.update_live_code(helpers, now)` before each frame, and `s.round.note_shown(now)` after each picture.
- **Effects that change while it runs** are for an app that says `watches_effects: true` too. It runs `live.watch_files` in another task, with the `lists` and `saves` of `helpers`, and calls `s.update_live_effects(helpers, now)` before each frame.
- **Recordings** need nothing. `s.round.is_watching()` says that the mouse has nothing to turn, and `s.round.is_timing()` that each picture should come as soon as it can.
- **A window that isn't in front** says so with `s.look_after(false)`, and the game waits.
- **At the end**, `s.finish(mut network, now)` says goodbye to the server, and keeps what the player recorded and changed.

## What a session is made of

- **`Session.round`** is the game and its players, wherever it runs, without a picture or a sound. What needs no more than that takes a `Round`, so a script or a test can go without the rest. What belongs together there is in a part of its own: [a game elsewhere](together/elsewhere.blood), [who sits where](together/seats.blood), [the way to the next level](session/trip.blood), [saves](session/autosave.blood), [recordings](commands/recordings.blood), [the language](start/language.blood) and [how the game began](commands/start.blood).
- **`Session.camera`** is what the player sees and hears of it.
- **`Session.covers`** is what lies over that: the console, the chat and the [menu](../menu/README.md).
- **`Session.lobby`** is a [lobby](../lobby/README.md): guests, the search for games, and passwords. [guests.blood](together/guests.blood) is where the two meet.

## How a game starts

`Session.open` finds Quake with [installs](../installs/README.md), or takes the folder that the player named. Without a level to start on, an app with a menu shows that over the game's title, and any other goes to the level `start`. `s.round.has_level()` says whether there's one. Without any Quake, the menu says what to do.

These run first, each over the one before: the game's `quake.rc` with its `default.cfg`, our own keys and settings, the config that the player saved, `autoexec.cfg` of the game and then of the player, and the command line. A mod that has no config yet starts with that of Quake itself.

`game NAME` and `basedir FOLDER` make a new `Session` in the place of the old one. `s.round.changes` counts that, for an app that has read some of the game's files.

## One path to the screen

A game on this machine, one on a server and a recording look the same, because all of them become a `Snapshot` of [seen](../seen/README.md): all that there is to see at one moment, with what has happened since the last.

```text
our own server's frame ──────────────────────────────┐
                                                     ├─▶ Snapshot ─▶ Camera.show ─▶ stage, ears, client
messages ─▶ a listener ─▶ Told ─▶ Queue, on time ────┘                    └────────▶ a recording
```

- **[netclient](../netclient/README.md)** does all of the lower row, up to `Camera.show`: it listens to the server or the recording, and holds each snapshot until it's due.
- **[A short list](together/elsewhere.blood)** has what a server or a recording may have us do: only what shows or sounds. Nothing from a stranger can touch keys, settings or files. A server can also give its players aliases, which are gone when they leave. They may do as little as the server itself, and never take the place of the player's own.

## Weapons that fire at once

In a game on another machine, a shot usually takes as long as a packet goes there and back, unless the mod predicts its weapons itself. Here they fire with the key in any mod, if [netserver](../netserver/README.md#weapons-that-fire-at-once) is at the other end. [Foresight](together/foresight.blood) does it:

- **The player's machine runs the mod's own program**, in a small server with nobody else in it, [`qcserver.Twin`](../qcserver/foresight/twin.blood). It takes each of the player's steps as soon as there is one. So it knows nothing of any weapon, and nobody has to write anything for it.
- **The server tells it when it's wrong.** Then it goes back to what the server had after that step, and takes the later ones once more. Others, monsters and doors aren't there, so whatever they do to the player comes as such a correction.
- **Only the gun shows**: its sounds, its flash, its kick, its looks and its ammunition. What a shot does elsewhere is up to the server.
- **Nothing shows twice.** Each sound and each flash is noted with its step. When the steps run once more, or when the server tells of the same shot, it's found there. If a gun takes one of several sounds by chance, the two can differ, and the one that the player has heard counts.
- **A strange server can't do harm with it.** The program runs as any other does here, without files or the network, and with limits of work and memory. If it fails, the gun waits for the server until the next correction.

It needs the same program at both ends, and a player's machine only has the one in its own folder. It stays out of Hexen II, and of mods whose `csprogs.dat` draws the weapon or listens to each sound.

`bqbench guns` [says how well that goes](../../bench/README.md#guns-on-bad-lines).

## Differences

These are from FTEQW, where no other engine is named. [bqplay](../../docs/playing/from-other-engines.md#differences) has those of the mouse, the gamepad and the window, [sound](../sound/README.md#differences) those of the sound, and [qcclient](../qcclient/README.md#differences) those of mods' own programs.

**The view**

- `gamma` and `contrast` don't change the tints of the view. In FTEQW they do, and quad damage would paint every shadow blue.
- There's no tint with your head inside a wall. `gl_polyblend 0` also turns off the colours that a game sets with `v_cshift`.
- The weapon in your hand keeps its shape at any `fov`. `r_viewmodel_fov 0` draws it out, as Quake and FTEQW do.
- You can look almost straight up and down, as in QuakeSpasm. In Quake it's 70 degrees up and 80 down.
- A shot kicks the view, as in Quake. FTEQW needs `v_gunkick 1` for that.
- With `chase_active 1`, the camera stays off walls and doors, and doesn't bob or shake. QuakeSpasm's goes through doors.
- `r_shadows` draws a soft round spot, which gets fainter as a thing goes up. QuakeSpasm lays the monster's shape on the floor. Things on a lift have none.
- `r_dynamic_shadows` is a number of lights. FTEQW and DarkPlaces have `r_shadow_realtime_dlight_shadows`, which gives shadows to all lights or to none. Here a light without shadows still stops at walls.
- `r_bloom` is how strong the glow is, and it's on. FTEQW and DarkPlaces have it off, and take what's bright for what glows. Here it's what shines by itself, such as fire, lava and lamps, so a white wall in the light doesn't glow.
- `r_lerpmodels` is that of QuakeSpasm: with 1, the flash of a gun is there at once, and `r_nolerp_list` has the models that it lists. FTEQW knows Quake's own weapons by their names, and lets those corners jump that would go too far.
- `r_showtris` shows the faces that the level's compiler made, and not the triangles of a graphics card. `r_showbboxes` has a colour for what a box does. `r_speeds` shows in a corner, and not in the console.
- `pointfile` draws red dots, 8 units apart, until the next level, or until `pointfile` finds no file any more. It reads Quake II's `.lin` files too.

**The game**

- It runs in 72 frames a second, as in QuakeSpasm, however many pictures there are. FTEQW has as many frames as pictures.
- `cl_forwardspeed` and its like are the speed of running if they're over 200, and of walking otherwise. Quake's menu writes 400 for a player who always runs. In other engines Shift then doubles it.
- The game [saves by itself](session/autosave.blood) when nobody fights, as in Ironwail. FTEQW does every five minutes. `sv_autoload` is only on or off, and `restart` goes to the start of the level unless you're dead.
- A setting that you keep with `seta` stays when you load a save, but for `skill` and the other rules of a game.

**The status bar and the texts**

- The bar grows with the window in whole steps. FTEQW stretches it by any factor. `viewsize` begins at 100.
- With `cl_sbar 0` only the ground is gone. FTEQW moves the weapons to the edge of the screen too.
- In Dissolution of Eternity, plasma and multi-rockets have the pictures that are drawn for them. Id's code and FTEQW swap them.
- `^h` makes a letter darker, where FTEQW makes it see-through, and nothing blinks. A long text in the middle gets smaller letters until it fits.
- In the list of players, colours are beside the frags and not behind them. With teams, each side has a line with its frags and its players below. FTEQW has a table of its own for the teams. In Hexen II the list shows no colours.
- In a capture the flag, a flag's picture can be a `.png` or a `.lmp`, and the counts are words with `cl_sbar 3`.
- `lang` chooses the language of the re-release's texts, as in FTEQW. But guests, recordings and programs get English, as the game's letters have no accents. A mod can bring its own words in `loc_english_mod.txt`.

**The menu**

- [menu](../menu/README.md#differences) has those of its pages.
- A change is in the config as soon as you leave the page. Other engines write theirs when they quit.
- **Join a game** looks on the network at home as soon as it opens. It brings no address of a master and asks none by itself, as FTEQW does.

**The console**

- What you type comes out in the letters that you typed, as in `echo café żółw`. FTEQW stops at the first of the game's own letters. A server of ours or FTEQW's gets yours as they are, and any other the nearest that Quake has, such as `cafe zolw`.
- Enter runs what is typed. FTEQW may finish the name first, and run something else.
- `` ` `` closes the console also when a line has begun. To type one, paste it.
- [Our own keys](settings/defaults.blood) and settings go over those of the game's `default.cfg`, which are from 1996. The game's own `config.cfg` doesn't run by itself, as somebody had it in another engine. `exec config` does it.
- The config only has the keys that you bound. FTEQW writes them all, so the keys of one mod end up in the next.
- `quit` asks first if it comes from a key in the middle of a game. FTEQW doesn't ask.
- What a program says with `dprint` is always in the console. FTEQW needs `developer 1` for that, which shows it over the view here.

**Music**

- A track that plays already goes on when the next level asks for it, as on Quake's CD and in Ironwail. FTEQW starts it anew.
- A level whose track is missing is silent, as in Ironwail. In FTEQW the last level's track goes on.
- Ogg Vorbis, MP3, Opus and FLAC play, and count in this order. For a WAV file, the console says that it can't.

**Walking**

- A key moves the player in the next picture, also alone. The server runs 72 frames a second here, as in the other engines. Those show the player where its last frames had them, unless FTEQW plays a QuakeWorld mod or has room for others. Here the eyes go to where the [next frame](../qcserver/physics/foresee.blood) will have the player, with the keys that are down now. The server knows nothing of it, so a game and its recording are the same either way.
- A key can come late in a frame, and the server takes it as down for all of it. The eyes make up for the missing part in a tenth of a second, or a jump would start at twice its speed.
- If a mod moves players itself, with `SV_PlayerPhysics`, the view waits for the server as in other engines. `cl_nopred 1` always does.

**Joining a game**

- `connect` finds out whether a server speaks QuakeWorld's protocol or Quake's, as FTEQW does. Other engines have a command for each, or know only one.
- The picture is as far behind the server as the last packets need. Quake shows one packet late at any time.
- The player moves [at once](../netclient/README.md#moving-at-once) on servers of Quake's protocol too, where QuakeSpasm waits for the server. The sound of their own jump plays at once if it's the one of id's game, and another sound comes when the server says so. `cl_nopred 1` waits for the server with both.
- The player's weapons fire [at once](#weapons-that-fire-at-once) on our own servers, in any mod. Other engines leave that to the mod.
- Pings are on the list in Quake's own games too.
- A server's program for players runs only with `cl_download_csprogs 1`, as in FTEQW, but with [limits](../qcclient/README.md#what-it-cant-do). On FTEQW's servers, it [can't talk](../qw/README.md#differences) to the game's program.
- Missing files come only with `cl_downloads 1`, and go into a folder beside the saves that only counts on this server. `cl_downloads_mb` says how much those of all servers may take on the disk. FTEQW takes them by default, and puts them among the game's own files. Quake's own protocol can't give any, though DarkPlaces and FTEQW added a way.
- `track` without a name goes to the next player. `cl_autotrack` and `cl_hightrack` aren't there.

**What players tell each other**

- `%e`, `%o` and their like aren't there, as they tell who is near even behind a wall. Nor are `$\` and `$x`, which can make a line look as if somebody else had said it.
- `%i` and its like don't count a weapon that you had already. `%x` never names small health or ammunition, which FTEQW has `tp_point` for.
- Without a `.loc` file, a place is called after the nearest thing. In FTEQW it's `someplace`.
- Skins are in the palette's colours only. FTEQW reads others too, and has `solid` and `block`.
- `teamcolor` and `enemycolor` take Quake's 14 colours. FTEQW takes any, such as `0xff8000`.

**Your own game for others**

- [lobby](../lobby/README.md#differences) has what differs for the port, the passwords and `rcon`.
- `maxplayers` works at any time, and counts from the next level on. It only makes the game a deathmatch if you haven't said which kind it is.
- While you are alone, a menu holds the game. It goes on when somebody comes.
- Players at one screen can come and go while the game runs, and a save has all of them. Other engines may refuse such a save.
- `cl_splitscreen` makes just enough room on the next level by itself, and opens no door to the network. A game for one becomes a co-operative one then, unless `deathmatch` is on.
- Each player at one screen has a `csprogs.dat` of their own running. In FTEQW one program draws all their views, so it has to know about them.

**Recordings**

- `record` starts at any moment. In Quake it's only before a level.
- It writes what the player sees, in protocol 999, wherever the game runs.
- `demo_jump` goes back as well as ahead.
- A recording can only run commands that show or sound. In Quake it can run them all.
- An `.mvd` always shows through some player's eyes. FTEQW can also fly around in one.

**Hexen II**

- Its music is in recordings of its CD, and in MIDI files, which only play on a Mac, with [the system's synthesiser](../midi/README.md). The recordings come first, unless `bgmtype` is `midi`. One can also have the name of the notes, such as `music/casa1.ogg`.
- Where nobody can tell when a key goes up, a page to read stays for four seconds.

Levels of [Quake II and Half-Life](../../docs/playing/other-games.md#quake-ii-and-half-life) are for looking around in, with [wander](../engine/wander/README.md#how-it-differs-from-the-games). The configs in those games' folders don't run, since they are for other commands.
