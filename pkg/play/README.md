# play

A game with somebody who plays it: the keys, the console, saved games, and the view and the sound, but no screen or speakers. [bqwindow](../../apps/bqwindow/README.md) puts it in a window, [bqclient](../../apps/bqclient/README.md) in a terminal and [bqweb](../../apps/bqweb/README.md) in a web page. [engine](../engine/README.md) runs the game below it, and [render](../render/README.md) draws.

```text
provide { std.sys.Host, std.tasks.PoolTasks, play.Printed.Console } {
    let wish = play.Wish { games: ["hipnotic"], has_menu: true }      // or nothing at all
    let s = play.Session.open(wish, .OnlyView, "seta fov 100\n", now)?
    let picture = render.Picture.new(1280, 720)
    loop {
        // Wait for a key, until `s.next_change()` at most.
        s.key(.Down(play.Key { name: .Some("w"), code: 'w', text: "w" }), now)
        let _ = s.advance(now)?                                 // the game's frames that are due by now
        if s.client.is_over { return }
        if s.draw(1.0, now, mut picture) is .Some(drawn) { .. } // show it with `picture.rgba_into(drawn.tone, mut bytes)`
    }
}
```

A time is any clock in seconds that only goes forward, and nothing here reads one. So a test plays a minute in no time, and always the same one.

- **Keys** come as strokes: down, again, up, or all up when the window loses them. A screen that can't tell when a key goes up says so with `s.keyboard.releases = .Guessed`.
- **A mouse** turns the player's head with `s.turn_by(right, down)`, in degrees. A stick does the same, or walks with `s.client.controls.stick_right` and `stick_forward`. While the wheel of weapons shows, it's the wheel's: `s.lean_on_wheel(right, down)` says so, and `s.client.wheel_marks(art)` what to draw.
- **What to show** around the view comes as values. `play.gauges(status)`, `play.weapon(status)` and the like say what there is and in which colour, and `s.client` has the messages, the console's text and how a level ended. The app decides how that looks.
- **The game's own pictures** are for a screen with enough pixels. `play.Art.load(s.game)` reads them, `s.client.bar_marks(art.pack())` says which belong on the status bar and where, and a `Sheet` has them drawn, each texel as a whole number of pixels.
- **A bar that the game draws itself**, with its `csprogs.dat`, takes the place of ours. `s.draw_program(width, height, now)` has it draw for a window, and `s.program` has the page then, for [qcclient](../qcclient/README.md) to paint. If the program fails, the console says so, and our own bar is back. `cl_nocsqc 1` does without it from the next level on.
- **A view that the game draws itself** takes the place of all that shows, in `s.draw` too. Then `s.has_program_view()` is true, and the app leaves out its own bar. The program hears of each key first, but for Escape, and `s.move_mouse(right, down, now)` says how much of a motion is left for turning. An app that can't show its page starts with `set cl_nocsqc 1`, and no program runs.
- **The menu** is for an app that says `has_menu: true`. A page is plain data, with what each line says and what it's for. What a key or the mouse does to it comes out as console commands, such as `seta volume 0.6`. `s.menu_marks(art, now)` says what to draw where, and `play.text_page(marks)` makes plain text of that.
- **A menu that the game has of its own**, its `menu.dat`, comes in front of ours. `s.draw_game_menu(width, height, now)` has it draw, and `s.game_menu` has the page. Escape leads out of it: to the level, or to our own menu if there's no level. If the program fails, the console says so and ours opens. `forceqmenu 1` does without it from the next game on, and `menu_main` always opens ours.
- **The view goes on between the game's frames**, of which there are 72 a second, or fewer in a recording and on some servers. `s.draw` takes any time, and `s.is_moving(now)` says whether another picture would differ from the last. What moves out of sight doesn't count. `drawn.is_new` says whether the picture has changed at all.
- **Sound** is for an app with speakers, which says so with `hears: true`. `s.listen(mut piece)` fills a piece with what the player hears next.
- **Music** is the track that the level or the game asks for, out of the game's own files. Only `listen` opens and decodes one, so an app without speakers never does. `s.look_for_music()` looks again, for an app whose files come late.
- **A recording** is a game too, with `record` and `playdemo`. An app does nothing for it, but for `s.is_watching()`, when the mouse has nothing to turn, and `s.is_timing()`, when each picture should come as soon as it can. 
- **A game on another machine** needs a `play.Wire`, which is the only thing here that touches a network. An app calls `s.exchange(mut wire, now)` in each turn of its loop, and `s.waits_for(now)` says what the player waits for, such as `Joining example.org`. `s.chat_line()` is what the player types to the others, and `s.client.board()` the list of them.
- **A game that others can join** opens by itself once `maxplayers` and `map` have made one with room for them. `s.exchange` has all that takes: it opens the port, hears the guests and tells them what they see. [host.blood](session/host.blood) is the player's side of it, and [serve](../serve/README.md) the guests'.
- **More players at one screen** are for an app that says `most_seats: play.MOST_SEATS`. A `Session` is one player's, as ever, and that's the first. The others wait in it, and `s.for_seat(1) { mut s => s.key(stroke, now) }` has one of them take the first one's place for a moment: all that you can do with a session is then about them. `s.in_turn` does something for each. `s.seats()` says how many there are, `s.client_at(seat)` who, and `s.reader()` whom the keyboard is for. [seats.blood](session/seats.blood) has it.
- **The search for such games** goes on while the menu's page for it shows, or after `slist` in the console. [lookout.blood](session/lookout.blood) has it, and `s.exchange` does the rest here too.
- **A window that isn't in front** says so with `s.look_after(false)`, and the game waits, unless others play in it too.
- **An app without a network** says `is_alone: true`. Then the menu has nothing about other players, and `connect` says why it does nothing.
- **At the end**, `s.finish(mut wire, now)` says goodbye to the server and keeps what the player recorded and changed.
- **The way to another level** can take up to a second. An app that says `goes_aside: true` has two tasks run `play.guide(errands, outcomes)`, which also reads what the player sees and hears first, and calls `s.travel(errands, outcomes, now)` over and over. The second is there because one can wait for seconds until somebody knows a server's address. The game stands still until it's there, from the first level on. Meanwhile `listen` and `draw` work as ever, and `s.is_loading(now)` says when it takes so long that the player should know. Otherwise the session goes there by itself, and keeps the app waiting.
- **An app's own settings and keys** go in with the commands that `Session.open` takes.

| Folder | |
|---|---|
| [session/](session/session.blood) | A game that goes on, [the players at one screen](session/seats.blood), [the way to another level](session/trip.blood) and [the task for that](session/travel.blood), [what a server gives for it](session/supplies.blood), what each key does to it, [the lines typed at the console](session/history.blood), and [the game's own program for players](session/program.blood) |
| [keys/](keys/keyboard.blood) | Which keys are down, and [what they do at first](keys/defaults.blood) |
| [commands/](commands/commands.blood) | What the console runs, saves and configs |
| [net/](net/told.blood) | What a game that runs elsewhere tells, [the connection to it](net/link.blood), and [recordings](net/film.blood) |
| [client/](client/client.blood) | What the player sees and does |
| [view/](view/stage.blood) | The level from the inside, and how it moves between two frames |
| [sound/](sound/ears.blood) | What the player hears, [the sounds of a shot or an explosion](sound/noises.blood), and [the music](sound/music.blood) |
| [map/](map/plan.blood) | The floor plan |
| [art/](art/art.blood) | The game's own pictures and letters: [the status bar](art/bar.blood), the end of a level, [how large they are](art/layout.blood), and [the bytes to show](art/slide.blood), made anew only when something changes. A game without letters gets [ours](art/letters.blood), and id's letters get the lamps of QuakeWorld's players |
| [menu/](menu/menu.blood) | The menu: [its pages](menu/page.blood), what each key does to them, and [where all of it is](menu/drawing.blood) |
| [show/](show/status.blood) | What there is to show around the view |
| [hexen/](hexen/client.blood) | What only Hexen II has: its status bar and [artifacts](hexen/satchel.blood), [what there is to read](hexen/pages.blood), [its effects](hexen/effects.blood), [its menu](hexen/menu.blood) and [its sounds](hexen/noises.blood) |
| [text/](text/messages.blood) | The game's text, made fit to show |
| [testing/](testing/games_tests.blood) | Small games for the tests, here and in the apps |

## How a game starts

`Session.open` finds Quake with [shelf](../shelf/README.md), or takes the folder that the player named. If there's a level to start on, it goes there. If not, an app with a menu shows that over the game's title, and any other begins at the level `start`. So a `Session` can be without a level, which `s.has_level()` says. Without any Quake there's only the menu, which says what to do.

These run first, each over the one before: the game's `quake.rc` with its `default.cfg`, our own keys and settings, the config that the player saved, `autoexec.cfg` of the game and then of the player, and the commands from the command line. A mod that has no config yet starts with that of Quake itself.

`game NAME` changes to a mod or a mission pack at any time, and `basedir FOLDER` to another Quake, which it remembers. Either makes a new `Session` in the place of the old one, and `s.changes` counts that, for an app that has read some of the game's files.

`play.plain_arguments` turns a command line as launchers and guides write it, `-game quoth +skill 2 +map e1m1`, into one for Blood's `cli`.

## One path to the screen

A game on this machine, one on a server and a recording look the same, because all of them go the same way from a `Snapshot` on. That's all there is to see at one moment, with what has happened since the last:

```text
our own server's frame ──────────────────────────────┐
                                                     ├─▶ Snapshot ─▶ Session.show ─▶ stage, ears, client
messages ─▶ a listener ─▶ Told ─▶ Queue, on time ────┘                    └────────▶ a recording
```

- **[QuakeListener](net/quake.blood) and [WorldListener](net/world.blood) each know the messages of one protocol.** What they make of them is a `Told`: a level to go to, a `Snapshot`, or a command. No number in it is left as a stranger wrote it: a place is on the map, a model is one that there is, and an unknown one is nothing.
- **[Queue](net/queue.blood) holds each until it's due**, and says how long the way there takes. So the view goes on between two of them at an even pace. [Lag](net/lag.blood) says how far behind a server the screen has to stay for that, from when the last 64 came.
- **[Session.show](session/session.blood) is the one place where a picture begins.** It hands the snapshot to the view, the ears, the status bar, and to the recording that the player makes.
- **Our server knows the level too** when the game runs elsewhere, with `Server.visit_level`, but runs nothing in it. It says where the water is, how large a door is and what a model is called, as it does for a game of its own.
- **On a QuakeWorld server, the player's own body is ahead** of all that. [WorldLink](net/world_link.blood) moves it with each step, over the level that's here anyway, and takes the steps again from where the server says that it was. If it was off, the eyes get to the right place within a tenth of a second.
- **[Whoever only watches](session/spectator.blood)** gets the same snapshots. While they see through a player's eyes, no body of their own is ahead of that, and `Snapshot.gaze` says where to look, as in a recording.
- **[A game's own program for players](session/program.blood)**, its `csprogs.dat`, starts with the first snapshot of a level, wherever the game runs. So it hears all that happens there. In a game elsewhere the server says which one it counts on, in `FarLevel.program`. That's the player's own if it's the same file. Otherwise it's one that the server gave, if `cl_download_csprogs` allows that, and then it runs as a stranger's. If it's neither, the player's own draws the status bar and no more. `s.has_program_for_server()` says whether the right one runs. What the server says about its game, such as `teamplay`, is what the program reads there. The server hears whether the right one runs. From then on its things describe themselves to the program, and the program can ask the server's with `sendevent`.
- **[What a stranger may have us do](session/visit.blood)** is a short list of commands that show or sound. Nothing from a server or in a recording can touch keys, settings or files.

## Differences

Being under water, a hit, something picked up and each power tint the view as in FTEQW, but for these:

- `gamma` and `contrast` don't change the tints. FTEQW brightens them along with the rest, and at 0.7 and 1.3 quad damage would paint every shadow blue.
- With your head inside a wall, as with `noclip`, there's no tint. FTEQW has that of slime there.
- `gl_polyblend 0` also turns off the colours that a game lays over the view by itself, with `v_cshift`. In FTEQW those stay.

The status bar follows id's and FTEQW's, but for these:

- It's as large as the window allows in whole steps, so that every texel is a square. FTEQW stretches it by any factor.
- With `cl_sbar 0` only the ground is gone, and all is where it was. FTEQW moves the weapons to the edge of the screen then.
- In Dissolution of Eternity, plasma and multi-rockets have the pictures that are drawn for them. In id's code and in FTEQW they are swapped.
- `viewsize` starts at 100, and there's nothing below that.

The menu follows id's, but for these:

- Its options are those that there are here, on a page for each thing that they're about. Each says what it's called in the console. Mods and Levels are new, and as in Ironwail, typing finds one of them.
- Its words are pictures, and there are none for those two. They're in the game's letters, twice as large.
- **New game** asks for the episode if the game has some, and any level from the lists for how hard it should be. In Quake a player walks through `start` for both, which **Start** still does.
- A change is in the config as soon as you leave the page. Engines write theirs when they quit.
- A command can have three keys, as some do at first. In Quake it's two.
- **Join a game** looks on the network at home as soon as it opens, and lists what answers with its level, its players and its distance in milliseconds. In Quake the player first chooses a protocol and a port. Of what a server says, only its address gets into a command.
- It asks a master only when the player presses Enter on one, and brings no address of any. FTEQW knows several and asks them by itself.
- **New game** for others begins as one for four who play together, and has only the rules that count in it. The next game for one player has none of them left. **Horde** is there where the game has levels for it, as `mg1` of the re-release does. A game that has only arenas, such as a capture the flag, begins as a deathmatch. The list has the levels first that are made for the kind of game. If the program can ask players for their team, that's the choice for teams.
- A name counts with Enter or on the way to another line, and a colour at once. Quake has a line to accept both.
- The list of saves has all that are in the folder, by any name, and no more than that. The newest is the first.

Whoever only watches a game changes eyes with the same keys as in QuakeWorld, but for these:

- `track` without a name goes to the next player, as in a recording. FTEQW says how to use it.
- What picks a player by itself, such as `cl_autotrack` or `cl_hightrack`, isn't there.

What the game says, the console and the list of players are in the game's own letters, as in FTEQW, but for these:

- A letter that the game's font lacks, such as an accent or a Cyrillic one, comes from the app, in the same size and colour.
- `^h` makes a letter darker. In FTEQW it's half see-through. And nothing blinks.
- A text in the middle that doesn't fit gets smaller letters until it does.

The list of players follows FTEQW's, but for these:

- The colours of a player are beside the frags, and not behind them, where white numbers on a white shirt are hard to read.
- With teams, each side has a line with all of its frags, and its players below that. In FTEQW the teams are a table of their own. In QuakeWorld the name of the team counts, and in Quake the colour of the trousers. In a capture the flag, whoever wears neither red nor blue is under "No side yet". Our servers and FTEQW's say whether there are teams, and so do our recordings. Quake's own servers don't, so there the list has none, except in a capture the flag.
- Those who only watch are at the end, below a line that says so.
- Hexen II has other colours for each class, which the list doesn't know, so it shows none there.
- Of a list that's too long for the window, the last line says how many are missing.

In a capture the flag that tells how it goes with `ctfscores`, as the 2021 re-release's does, both sides are above the right end of the bar as in FTEQW, but for these:

- With `cl_sbar 3` and in the terminal they are words. FTEQW has no such bar.
- With `viewsize 120` they go along with the bar. In FTEQW they stay.
- Any of the three pictures of a flag can be a `.png` or a `.lmp`, and gets the colours of the game's palette.

`pointfile` shows the way through a hole in a level, as in FTEQW, but for these:

- The dots are red, and 8 units apart however many points the file has. FTEQW draws every eighth point of the file, in shades of grey.
- It reads the `.lin` files of Quake II's tools too.
- Once the file is gone, the same command takes the dots away.

With `chase_active 1`, a camera follows the player. It looks at what the player aims at, as in QuakeSpasm, but for these:

- It stays off the walls and the doors behind the player. In QuakeSpasm it goes through doors, and right up to a wall it sees what's behind.
- It doesn't bob, tilt or shake with the player's head.

What stands in a level has a shadow with `r_shadows 1`, as in QuakeSpasm, but for this:

- It's a soft round spot, as wide as the monster is. QuakeSpasm lays the monster's own shape on the floor, as black as `r_shadows` says, and it can hang over a ledge.
- It gets fainter as a thing goes up. Things on a lift have none.
- `r_nolerp_list` is empty at first, so flames move smoothly too. QuakeSpasm lists them.

For those who make levels, `r_showtris`, `r_showbboxes` and `r_speeds` are as in QuakeSpasm, but for these:

- `r_showtris` shows the faces that the level's compiler made, and not how a graphics card cuts them into triangles. Doors and models have colours of their own. Sprites, particles and the weapon have no edges.
- The boxes of `r_showbboxes` have a colour for what they do. In QuakeSpasm they're white, and in FTEQW, red and green mean something else.
- `r_speeds` counts the same things whoever draws them, and says so in a corner. QuakeSpasm prints a line into the console for every picture.

The weapon in the player's hand keeps its shape whatever `fov` is. In Quake and FTEQW a wide view draws it out, unless `r_viewmodel_fov` says otherwise, and so it does here at 0.

The player's own game runs in 72 frames a second, as in QuakeSpasm, however many pictures there are. In FTEQW it has as many frames as there are pictures, until `sv_mintic` says otherwise. With `sv_gamespeed` or `host_framerate` a frame has more or less of the game's time in it, up to ten times as much. More than usual goes in several steps, so that nobody runs slower or jumps lower for it. With guests both settings do nothing, since their machines take steps at the speed of life.

`cl_forwardspeed` and its like are the speed of running if they're over 200, and of walking otherwise. Quake's menu writes 400 there for somebody who always wants to run, and here the player still walks with Shift then. In Quake and FTEQW it's twice as fast as that instead, if the server allows it.

The player can look almost straight up and down, as in QuakeSpasm. In Quake and FTEQW it's 70 degrees up and 80 down.

A shot kicks the view, as in Quake. In FTEQW it only does with `v_gunkick 1`.

What [sound](../sound/README.md#differences) does in another way is there.

The music comes from the files that FTEQW and other engines take, but for these:

- A track that plays already goes on when the next level asks for it, or the same one starts again. So it did on Quake's CD, and so it does in Ironwail. FTEQW starts it anew.
- A level whose track is missing is silent, as in Ironwail. In FTEQW the last level's track goes on.
- Ogg Vorbis and MP3 play. Of an Opus, a FLAC or a WAV file the console says that it can't. If a folder has a track in several of these, the `.ogg` counts first, and then the `.mp3`.
- At `bgmvolume 0` the track waits, and goes on where it was. It takes no time then.

Levels of [Quake II and Half-Life](../../apps/bqwindow/README.md#quake-ii-and-half-life) are for looking around in, with the small game of [wander](../wander/README.md#how-it-differs-from-the-games). Their textures and skies come from the game's own files: `textures/NAME.wal`, `env/` and the colours in `pics/colormap.pcx`, or the WADs that the level's world names, and `gfx/env/`. The configs in those folders don't run, since they are for other commands.

In [Hexen II](../../apps/bqwindow/README.md#hexen-ii) these things differ from the original:

- Its music is written as notes, in MIDI files. A recording in the folder `music` with the name of the notes comes before those, such as `casa1.ogg`. The notes themselves only play in a window on a Mac, with [the system's synthesiser](../midi/README.md). Without either the level gets its CD track, if there is such a file, and the console says what's missing.
- The menu has the pages Levels and Mods, as for Quake.
- In a terminal that can't tell when a key goes up, a page to read stays for four seconds.

A new level opens its track at once and lets the last one fade over a second meanwhile. Opening takes some 9 ms for the track of `e1m1` on an M4 Pro, and at the start of a level nobody misses them. After that, a 60th of a second of sound takes 36 µs with the decoding, and 0.12 ms at most.

Joining a server goes as in Quake and QuakeWorld, but for these:

- `connect` finds out which kind of server there is. It asks QuakeWorld's way first, at the ports of both, and Quake's own too if there's no answer within 0.4 seconds. The time in which this machine was too busy to listen doesn't count. Our own servers speak both. FTEQW does the same, and other engines know one kind or have a command for each.
- The picture is as far behind the server as the packets of the last seconds need, and no further. Quake shows one packet late at any time, and FTEQW has settings for it.
- Pings are on the list in Quake's own games too. Such a server only tells them to the console, so the client asks there every four seconds while the list shows, and keeps the answer from the screen.
- On stairs the eyes go on rising evenly while the feet are in the air for a moment. In other engines the view jumps by up to 12 units there.
- A server can have the client do no more than a recording can. In Quake, it can run any command, such as `bind`.
- A server's program for players runs only with `cl_download_csprogs 1`, as in FTEQW, but [with limits](../qcclient/README.md#what-it-cant-do) on its time, its memory and what it sees of the player's settings. There it can do all that the player's own can. Each server's program has its own folder for files, with room for 16 MiB.
- Programs talk to each other only over QuakeWorld's protocol. FTEQW can do that over Quake's own too. [On FTEQW's servers](../qw/README.md#differences) they can't talk to ours. A recording has nothing for a program.
- Files that are missing come from a QuakeWorld server only with `cl_downloads 1`, and go into `downloads` beside the saves. The game looks there last. FTEQW takes them unless `cl_downloads` is 0, and puts them among the game's own files.
- Quake's own servers have no way to give files. DarkPlaces and FTEQW added one, which isn't here. Our own servers give files over QuakeWorld's protocol, with `sv_downloads 1`.
- `rcon` is for the server that the player is in, and only sends a sum over the password. In FTEQW `cl_crypt_rcon 0` sends the password itself. Neither the config nor the game's programs get to see it.

We tried bqserver, QuakeSpasm 0.97.0, FTEQW and mvdsv 1.20-dev, all on one machine, with a relay in between that delays and loses packets. At 50, 100 and 200 ms there and back, and with 5 of 100 lost in each direction, someone who ran for 1.5 seconds in `e1m1` got ahead by 5.5 units from one 60th of a second to the next in the middle, and by less than 9 at most. Without a relay it's the same.

What players tell each other goes as in QuakeWorld and FTEQW, but for these:

- `%` and `$` stand for what [shorthand.blood](session/shorthand.blood) has, by FTEQW's rules for [aiming](session/aim.blood) and needs. `%e`, `%o` and their like aren't there, as they tell who is near even behind a wall. Nor are `$\` and `$x`, which can make a line look as if somebody else had said it.
- What you took last is told by what you have more of. So a weapon that you had already doesn't count, where FTEQW hears it by its sound.
- `%x` never names small health or ammunition. FTEQW has a setting for what counts, `tp_point`.
- A place is called after the nearest thing if there's no `.loc` file. In FTEQW it's then `someplace`.
- The list of who plays has the teams if `teamplay` is on.
- [Skins](view/skins.blood) are in the palette's colours only. FTEQW reads others too, and has `solid` and `block` among them, which are one colour all over.
- `teamcolor` and `enemycolor` take Quake's 14 colours. FTEQW takes any, such as `0xff8000`. Whoever only flies around and watches sees everyone's own, and at one screen each player has their own friends and enemies, where FTEQW forces nothing unless all are in one team.
- `password` is for the next server, and nobody else hears it. In FTEQW it's a setting, which goes to every server until it's empty. Here it's in no config, no program of a game can read it, and `setinfo` doesn't keep it. For whoever watches it's the one for watching, which other engines have in `spectator`.

Our own game for others goes as in Quake, but for these:

- `maxplayers` works at any time, and counts from the next level on. Quake refuses it while a game runs. Those who are here and find room come along.
- It only makes the game a deathmatch if nobody has said which kind it is. In Quake it does so even after `coop 1`.
- As long as the host is alone, a menu holds the game, and it goes on when somebody comes.
- Up to four can play at one machine, as in FTEQW with `cl_splitscreen` and in the re-release. Here anybody can come and go while the game runs, and a save has all of them. Other engines may refuse such a save.
- Each player at one screen has a program of their own from `csprogs.dat`, as if at a machine of their own. In FTEQW, one program draws all their views, and hears by number whose it is. So a program that knows only one player works here for all.
- If the port is taken, it's one of the next nine. Id's Quake ends with an error.
- While the next level loads, guests hear that the host is still there, and what they do meanwhile counts for nothing.

Recordings follow Quake's, but for these:

- `record` starts at any moment, in the middle of a level too. In Quake only before one.
- What it writes is what the player sees, in protocol 999, wherever the game runs. Quake writes the packets as they come.
- `demo_jump` and the arrows go back as well as ahead.
- A recording can't run any command but those that show or sound, since it can come from anybody. In Quake it can run them all.
- `cl_startdemos 0` leaves out the recordings behind the menu, as in QuakeSpasm.
- An `.mvd` always shows through some player's eyes. FTEQW can also fly around in a whole game, and show a few players at once.

We tried `.mvd` and `.qwd` on two games of up to 20 minutes, which are examples of [mvdparser](https://github.com/vikpe/mvdparser), on two that we made with FTEQW, and on one of mvdsv's. A jump over 20 minutes with eight players takes half a second on an M4 Pro.

The [re-release](../engine/README.md)'s texts are in the player's language, one of its six. `lang` says which, as in FTEQW, and without it the system's `LANG` does. These things differ:

- Guests, recordings and programs get them in English, because the game's own letters have no accents. FTEQW's server asks each guest for a language.
- The end of an episode is in the app's letters instead of the game's if it has an accent in it.
- A mod can bring its own words in `loc_english_mod.txt` and the like, as the re-release asks for. FTEQW doesn't read those.

The console follows FTEQW's, but for these:

- Enter runs what is typed. FTEQW may finish the name first, and run something else.
- `` ` `` closes the console also when a line has begun, instead of typing itself. To type one, paste it.
- A game's `quake.rc` runs at the start, but [our own keys](keys/defaults.blood) and settings go over those of its `default.cfg`, which are from 1996. What the game adds stays, such as a mod's keys for its weapons. Its `config.cfg` is what somebody had in another engine, so that doesn't run by itself, and `exec config` does it. See [start.blood](commands/start.blood).
- The config says which keys the player has bound, and leaves out the game's. FTEQW writes them all, so the keys of one mod end up in the next.
- A setting that you keep with `seta` stays as you have it when you load a save, but for `skill` and the other rules of a game.
- When a game asks for a command that isn't here, only the console says so.
- `quit` asks first if it comes from a key in the middle of a game. In Quake's own keys it's on F10, close to the one for loading. At the console, in the menu and without a level it quits at once. FTEQW doesn't ask at all.
- What a program says to its developers with `dprint` is always in the console, where mappers look for it. FTEQW leaves it out without `developer 1`. That setting shows it over the view here.

The game [saves by itself](session/autosave.blood), and goes back there after a death, as in Ironwail. FTEQW saves every five minutes, once the player stands still, even in the middle of a fight. This is different from Ironwail:

- It writes the save in the course of some frames, since that takes 50 ms on `ad_sepulcher` with its 4600 entities. Now the longest wait is some 8 ms, on an M4 Pro. Ironwail has a thread for that.
- `sv_autoload` is only on or off, and a `restart` that you type while alive always goes to the start of the level.
- Malice sends `v_cshift 0 0 0 40` without ending the line, so its next command is glued to the 40. As in FTEQW, that one runs too, but with its quotes, and before whatever the game sent after it.
