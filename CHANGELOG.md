# Changelog

What each version brings, for those who use it. The text of a version is also that of [its page](https://github.com/phughesmcr/bqtools/releases).

## 0.1.8

Not released yet.

`bqcc` compiles programs for FTEQW that are too big for id's format.

**For those who make things.**

- **Large programs for FTEQW.** With `-T fte`, `bqcc` takes [more than 65,536 globals](docs/reference/quakec-fteqw.md#programs-too-big-for-other-engines), and functions of more than 32,767 statements. Such a program comes in the format that `fteqcc` has for it. One that fits is the same to the byte as before. For the other engines it's still an error, which now names `-T fte`.
- **`bqcc --engines`** says so if a program has a jump that's too long for DarkPlaces.

## 0.1.7

Your weapons fire with the key in a game on another machine, in any mod. And a game in Blood can say which of its fields a player's machine gets, and draw with them.

**The game and its server.**

- **Weapons that fire at once.** With others, a shot waited until the server had said so. Now you [hear it, see the flash and have a round less](docs/playing/with-others.md#weapons-that-fire-at-once) in the picture after the key, however far away the server is. It works in any mod, and nobody has to change one for it. What you hit still comes from the server. Now and then you see a shot that it never fired, because you had just been killed. Some shots still wait, most of them in mods. Both ends need this version, and the same version of the mod. Hexen II and mods that draw their own weapon wait as before. `cl_predict_weapons 0` turns it off, and so does **Shoot at once** in the menu.
- **A shot that gets lost is heard.** If the packet with your own shot didn't arrive, the shot was silent. With weapons that fire at once, it isn't.
- **Files that a mod writes.** What a mod had written to a file without closing it was lost when you quit, went to another server, or came to a level with another program. Now it's kept.
- **Horde says how it's going.** In the upper right corner are the wave, how many machines are up, and how long the rest, quad damage and protection last. Your saves of Horde from 0.1.6 still load, but you hold the axe until you choose a gun.

**For those who make things.**

- **Shared fields in a game in Blood.** Write [`@qc.Shared(to: .Owner)`](docs/modding/in-blood.md#what-a-players-machine-shows) above a field, or `(to: .Everyone)`, and the player's machine has it. A `draw_hud` in the same files draws with it there. `bqcc` writes both programs, `progs.dat` and `csprogs.dat`, with all that sends and reads the fields. They also work in FTEQW, the only other engine that we tried. What's drawn is as late as the line is, while the gun fires at once. A test can run both sides, with a slow line that loses things, and needs no engine.
- **Structs in a game in Blood.** `bqcc` takes one [on an entity](docs/modding/in-blood.md#a-struct-on-an-entity), as a parameter and as a result, and functions on it. So all that a player shoots with can be in one place. [Horde's guns](examples/horde/weapons.blood) are written that way now, and play as before.
- **`mut` parameters in a game in Blood**, for numbers, text and structs. They become `__inout` in the QuakeC.
- **`__inout` with `--std=qcc`.** What a call passed there never arrived, and of a struct only the first three words did. `bqcc` passes all of it now.
- **Structs on entities, from QuakeC to Blood.** [`bqcc --emit=blood`](docs/reference/quakec-to-blood.md) takes `.Loadout loadout;`, `__inout`, and `__out` for a result. So Horde can go to QuakeC and back, and plays the same afterwards.
- **When a part of a struct is read.** In a game in Blood, `f(w.gun.kick, g(mut w))` passes the vector as `g` leaves it. Compiled, it passed the one from before, and now both do the same.
- **Sums of whole numbers.** With two global `int`s that have a first value, `N + M` came out wrong if a function had put both into a `float` before. `bqcc` says now, as it does without that, that the sum takes instructions that FTEQW added.
- **`sizeof(self.many[i])`** compiles however long the array is.
- **`bqcc --engines --json`** has `"has_all":false` for an engine that runs nothing of the program. For one that refuses it, there's only the reason.
- **Notes about recursion** from `bqcc --emit=blood` follow loops that may not run, `break` and `continue`. Some were missing, and some were wrong.
- **`bqcvm decompile`** gives up only on the function if sums nest too deep behind a pointer, and not on the whole program. If it can't write to a folder, it says which.
- **Tests of a game in Blood hear more.** `events` has [all that a builtin was given](pkg/qc/README.md), such as the channel and the volume of a sound, so a test that compares a whole line needs the rest of it. An effect keeps its number when a game asks again, and `findradius` rounds as Quake does.
- **A field without a default**, and a `think` or a `touch` that's no function, are refused by name when a game in Blood runs as Blood.
- **A full disk.** `bqcc` ended without a word if what it prints couldn't be written. It says so now, unless somebody has only stopped reading.

## 0.1.6

Hold a key to go back in time, play on from a replay, and see a map of where you've been. Captions say what there is to hear. Save a level in TrenchBroom, and the running game goes on in it. Large levels draw faster, and on Windows the graphics card can draw too. If you play a mod that has a `csprogs.dat` with others, please update together: the server and all players need this version.

**The game and its server.**

- **Go back in time.** Hold Backspace, and the level [goes by backwards](docs/playing/saves.md#going-back-in-time). Let go, press a key, and play on from there, also after a death. It's for a game without others.
- **Play on from a replay.** `savereplay` keeps [all that you did on a level](docs/playing/saves.md#play-on-from-a-replay). Watch it, press fire at any moment, and you play on from there. Others with the same game can do that with your file too. What a replay sets never gets into your config.
- **Captions.** Options, Sound, Captions says [in words what sounds near you](docs/playing/sound.md#captions), and from where: "Ogre sees you  behind, left". A mod can [say what its own sounds are](docs/modding/captions.md).
- **A map.** Press M, and you see [the level from above](docs/playing/picture.md#the-map), as far as you have seen it yourself. Press it again, and the map is small in the corner.
- **Levels from a ZIP.** Put the ZIP of a level [into `id1`](docs/playing/start.md#levels-that-you-download), and it's in the menu under Levels. `bqplay new.zip` starts it from anywhere, and you can drop one on the page in a browser.
- **Recordings in the menu**, under Single player: start one, play it, delete it. A recording goes to its file while you play, so nothing is lost if the game ends badly.
- **Saves.** The menu asks before it saves over another game, and Backspace deletes one. In a large level, F6 no longer stops the game for a moment.
- **Restart level** is in the menu. It takes you to the level's start, and `restart` in the console does too. Until now you were back at the last save, as after a death.
- **`Q` does nothing now.** It opened the question whether to quit, right beside `W`.
- **The picture page explains itself**: each line says what it does.
- **More of 1996 with [`classic 1`](docs/playing/like-quake.md).** Sounds are as rough as in Quake, and after quitting, the terminal shows the game's last page, as DOS did. `s_linearresample 0` has the sounds alone.
- **The time of a level** has thousandths at its end, for those who race. It was also 1/72 of a second short.
- **Between levels the view sways** a little, as in Quake.
- **Insert** can have something to do, as every other key that the window tells about.
- **A log.** With `-condebug`, what the console says is also in [a file](docs/problems.md#a-log), `qconsole.log`. It begins with the version, the system and what draws the level, and has the error that ended the game.
- **The graphics card on Windows.** It draws the level if you set `vid_renderer gl`, with OpenGL ES 3. While the card gets ready, or if it can't, the processor draws. It worked with an RTX 4090 and with the graphics inside a Ryzen 9900X, which were slower than that processor's cores, so the processor stays the default.
- **Commands on Windows.** `bqserver` reads what's typed while it runs, and `bqagent --with-others` goes on with the game while it waits for a line.
- **Joining over a bad line.** One lost packet could leave a guest with Quake's own protocol, where walking feels as late as the line is. Where a server knows both, a guest now always gets QuakeWorld's.
- **IPv6.** You can join, host and run a server by IPv6 as well as by IPv4, with one port for both: `connect [2001:db8::5]:26001`. The ban and the limit for one address take a whole house as one, which is a /64. A ban for an address of IPv4 holds in any way to write it. Searching for games still works by IPv4 alone.
- **Packets that get lost in a row.** When 3 to 19 from a player in QuakeWorld's protocol don't come, the server goes on with the last thing they did. Until now it left all but the newest three out, and the player's own machine pulled them back.
- **Recordings from FTEQW.** `playdemo` plays those with its replacement deltas, which it uses by default. Until now they didn't open. We tried it with a whole game that its server recorded, and with what its players recorded in QuakeWorld's protocol.
- **Less to send on FTEQW's servers.** In QuakeWorld's protocol, bqtools asks them for replacement deltas too: only what has changed comes, also for players. In a game for two, that was 2.4 KB a second instead of 4.3. Our own servers go on as before.
- **Large levels draw faster without a graphics card.** In a level of 290,000 triangles, the views that take longest are done in 15% less time. What's too small to cover the middle of a pixel now costs next to nothing.
- **Other levels draw faster too, most of all with smooth textures.** How much it is depends on the processor. On one core at 1280 by 720, the start of `e1m1` takes 23% less time than before on a Ryzen 9900X, and 10% less on an M4 Pro. With the smooth textures of `gl_texturemode ll` it's 40% and 28%.
- **From one game's level to another's.** A mod for QuakeWorld ran into an error in every frame after a level of Half-Life or Quake II, and in such a level its player got stuck. Hexen II had Quake's top speed if the game began on one. Each program now gets the rules and the settings that are its own, also with live code.
- **The view on stairs.** Without the mouse's look, so with `freelook 0`, your view tilts along stairs as in Quake. `sv_idealpitchscale 0` turns that off.
- **WAV files as music.** A track can be one too, and not only MP3, Ogg Vorbis, Opus or FLAC.
- **Screenshots as JPG**, with `screenshot NAME.jpg`, or `screenshot jpg` for the next number. `bind F12 "screenshot jpg"` has the key do that.
- **Tab finishes the name of a recording** after `playdemo` and `timedemo`, yours or the game's.
- **The glow of a candle.** The death knight's shots have it in Dimension of the Machine, which asks for it with the re-release's own flag. On another machine's screen they don't yet.
- **Found at last.** `slist` in Quake and in Ironwail got no address to join from a `bqserver` that listens at all of its own. Now it does, going by how those two read the answer. We haven't tried it with the two themselves.
- **A damaged mod** whose builtins claim to have huge parameters no longer stops the game. A server can send such a file too.
- **Many new levels in a row** no longer leave a player behind. Their machine waited for an answer that `bqserver` never gave, as it had asked too often.
- **A server's frame.** `sys_ticrate` says how many seconds one of `bqserver` lasts, from 0.004 to 0.1. It's still a 72nd of a second at the start.
- **Sounds get louder and quieter more evenly.** That takes 5 ms now, whatever the sound card asks for. In split screen, a sound right beside one player no longer comes as the other one hears it.
- **Recordings from more servers.** A recording in Quake's protocol stopped at a message that FTEQW adds if its server hadn't announced such. So it did at a sprite that DarkPlaces plays once, which we took for an achievement of the re-release.
- **What a player says about themself.** A value that's too long for `setinfo` or `serverinfo` leaves the old one as it was, and no longer deletes it. One with a backslash no longer spoils those after it.
- **Damaged textures** are missing now, where they showed a part of the next one.

**For those who make things.**

- **Compressed sounds.** What a mod plays with `sound` can be [an MP3, Ogg Vorbis, Opus or FLAC file](docs/playing/sound.md#sounds-of-a-mod), and `soundlength` knows how long it is. Until now only music could.
- **Fonts of your own.** A program on the player's side, or a menu, can [bring a TrueType font along](pkg/qcclient/README.md#differences) with `loadfont`, as in FTEQW and DarkPlaces, and write and measure its text with it. A picture of letters works too.
- **A small game that isn't Quake.** [Echo](examples/echo/README.md) has a font, MP3 files and a menu of its own, and needs none of Quake's files. It's there to read, to play and to start from.
- **Live levels.** Save a map in TrenchBroom, and the running game [goes on in the new level](docs/modding/live.md#a-level), with you at the same spot and the same monsters and doors around you. Start it with `bqplay --live mymap.map`. A map with a hole or a mistake changes nothing, and the game shows what's wrong. Others who play with you can get the new level from you.
- **Live code goes further.** What a [spawn function sets](docs/modding/live.md#with-your-own-mod) counts at once, so an ogre that's there gets the health that you've just given it. Others who allow it get your new `csprogs.dat`.
- **Only the host changes a game.** `live` tells so to whoever has joined, and a server refuses it over `rcon`.
- [Test a mod on GitHub](docs/modding/testing-on-github.md): each time you push, GitHub compiles your mod, builds its level and plays a script in it. It needs no files of Quake's.
- The game's download has `horde.wad`, the textures of Horde, for levels of your own. With it, [the first level](docs/mapping/first-level.md) needs only the downloads.
- A game in Blood can have functions on its own enums: `b2qc` makes `gun.name()` a plain `gun_name(gun)` in QuakeC. [Horde](examples/horde/weapons.blood) has its weapons, ammunition and machines that way now.
- **`bqserver check` finds more.** Each level now has [a player who roams and fires every weapon](docs/modding/testing.md#look-for-faults-on-every-level), so a mod that fails on a shot no longer passes. Something in a level that the mod has no spawn function for is a fault too, and named. Each level is played for 90 seconds by default, and not for 10.
- **Keys with a slip in them.** `bqbsp` and `bqlight` say of `_minligth` that it's ignored, and ask whether you meant `_minlight`. They stay quiet about keys that are near none they know.
- **A lamp on the edge of a brush without a shadow.** If the brush touches a wall and the lamp is exactly between the two, `bqlight` left its light out as soon as `bqvis` had been there. Now it's the same with and without.
- **A mod can have Escape.** If `CSQC_InputEvent` returns true for it, our menu stays closed, and the mod can show its own. Escape or a gamepad's menu button [held for a second](docs/playing/controls.md#the-menu) opens ours all the same.
- **Light from one side for a mod's own models.** `addentity_lighting` now heeds the direction it's given, as in FTEQW, so a model in a menu or a shop can be lit from where you like. Until now it was as bright from all sides.
- **QuakeC with the operators of C.** With `-F cpriority`, or `#pragma flag enable cpriority`, `bqcc` reads `a & b == c` [as C does](docs/reference/quakec.md#how-operators-bind), and as `fteqcc` does with the same flag.
- **`bqcc` says which name you meant**: "unknown name `heath`: did you mean `health`?" If a parameter hides a field that the function uses, the error says that, and with `-W F306` there's a warning of each one that could.
- **`bqagent` watches recordings.** After `do playdemo NAME`, every line got an error. Now `step`, `look`, `expect` and `picture` tell of whoever made it.
- **A crowd to measure with.** [`bqbench crowd`](bench/README.md#a-crowd-on-bad-lines) fills a server with 16 made-up players, each on a line that loses packets, and says what they cost in time, memory and bytes. In an hour of the game nobody had to go.
- **Weapons that fire with the key.** A mod's `csprogs.dat` can show a shot in the frame of the key press, also over a slow line. Its two halves can [tell each other](pkg/qcclient/README.md#what-works) which step they mean, with `servercommandframe` and `input_sequence`, and places and angles arrive in full. We tried a gun with 150 ms of delay, here and in FTEQW. For a mod with a `csprogs.dat`, server and players all need 0.1.6. So does a save of a mod whose program asks for `input_sequence`.
- **More for a `csprogs.dat`.** What it makes itself hears of `touch` and `blocked`. It can dress its things in skins, pictures and colours with `setcustomskin` and its like, as in FTEQW. `getlocaluserinfo` tells it what the player says about themself, and `setlocaluserinfo` changes that, unless a server sent the program. It can write in a game that has no letters of its own.
- **Lists of servers in a mod's menu.** `gethostcachevalue`, `refreshhostcache` and the nine that go with them show a `menu.dat` the games at home, and those of a master that you've asked yourself. FortressOne's menu lists four made-up servers so. A program that came from a server gets none, as it could tell that server who plays in your home.
- **Halves that don't fit.** If a `csprogs.dat` reads more or less of a message than the server wrote, the console says so, and of what.
- **More of `fteqcc`'s QuakeC.** `bqcc` takes a body for a builtin such as `anglemod`, `==` between fields, `typedef struct` and [more](docs/modding/from-fteqcc.md), without a flag. With `-F lax` it also takes a second value for a global, too many arguments, and a number beside a vector. KTX, OzTF and FTEQW's `simplecsqc` build now.
- **`#message` and `#pragma forcecrc`** do what they say. A `-F` flag that does nothing here gives a warning, and a program that needs FTEQW is told of `-T fte`.
- **An FGD from your code.** `bqcc --emit=fgd` writes one for TrenchBroom from the `QUAKED` comments in a mod, in QuakeC or in Blood. We checked it with our own reader, and not in TrenchBroom yet.
- **QuakeC in VS Code.** [The extension](editors/vscode/README.md) runs `bqcc lsp` and colours the code. It's in the repository, and not on the marketplace.
- **`bqagent` shows what a `csprogs.dat` draws.** `picture` has it, `drawn` lists its text with places, and `expect drawn TEXT` tests it in a script.
- **Mods that know who watches.** `SpectatorConnect`, `SpectatorThink` and `SpectatorDisconnect` run, as [in QuakeWorld](pkg/netserver/README.md#functions-for-those-who-watch).
- `sv_gameplayfix_grenadebouncedownslopes 1` has grenades go on down a slope, as some mods want it. It's off at the start.
- **`vlen` and `normalize` have the last bit that Ironwail gives a mod**, and so has Hexen II's `vhlen`. About one length in fifteen and most directions had another one.
- **`soundupdate` with an offset** goes ahead or back by as many seconds as they pass at the sound's new speed, as in FTEQW. If that's before its start, the sound waits.
- **Colours that glow** come from the table in `gfx/colormap.lmp`, as in FTEQW, and not from the last byte of that file. `bqpack` no longer unpacks a fence as a texture that glows.
- **`bqbsp --brush-list`** stops and says so if a brush has too many sides for the list. It wrote an empty list.

**Pages.**

- The [comparison of five engines](docs/reference/engines.md) is up to date. A test now holds our settings, their defaults and our commands against the program.
- New: [Draw a status line of your own](docs/modding/first-csprogs.md), from nothing to a mod that others can join, with [its code](examples/bar).
- The guides say [where `bqplay` is](docs/install.md#start-the-game-with-a-command) if you downloaded it, and `from-fteqcc.md` names all flags that `bqcc` doesn't take.
- For those who write Blood: [How the renderer uses SIMD](docs/developing/simd.md) shows the code that colours a wall, and the instructions it compiles to. [What Blood does here](docs/developing/blood.md) has new notes on linear handles for Metal's objects, and on how `gles` provides `std.Unsafe`.

**For those who build it.**

- bqtools is written for Blood 0.0.30 now. That takes Apple's Clang 17 or later on a Mac, and Clang 18 on Linux on ARM.
- **The packages promise more.** What doesn't fit in a file is refused and named, and no longer cut off: `bsp.ExtraLump.from_brush_list` and its like, and `progs.Writer.into_bytes`. `bsp.Level.check` looks at a level that you've changed by the rules for reading one. `vec` has the same methods in `f64` as in `f32`. Some names and types are new, so a program that uses `sound`, `miptex`, `progs`, `checksum`, `quakec` or `words` may need small changes.
- `wire` is a new package with what was in `protocol` and isn't about Quake's messages: `Datagram`, `ServerAddress`, `Queue` and lengths of time such as `SECOND`. In `render`, a `Thing` has an `overlay` in place of `adds`, as a `Sheet` does, so a model, a sprite or a door can also darken what's behind it. What only `render` itself uses is private.
- `quakec` has one walk over the definitions of a program, `walk`, and `File.to_source` prints a `case` inside another statement as it's written. It made labels and a `goto` of one before.

## 0.1.5

Quake moves as it does on id's own server, all of Hexen II is there to play, and `bqcc` says which engines your mod runs on. The game also comes for Windows, as an experiment.

- **Quake moves like Quake.** We ran id's 32 levels on id's own server and on ours, and compared [every field of every thing](pkg/qcserver/README.md#held-against-ids-own-server) in 400 frames of each. We mended what was wrong here, and say what's still different and why.
- **All of Hexen II**, and its mission pack, Portal of Praevus. We tried every level with each class, all weapons and artifacts, and every way out. Before, that was only the demo. Nobody has played either through yet, so please tell us what goes wrong.
- **More mods run.** A made-up player walked every level of 16 games and mods and of Brutalist Jam 3 for a minute, and all of them ran. Mods for QuakeWorld, such as FortressOne, play by QuakeWorld's rules.
- **It's quicker.** The busiest level of Brutalist Jam 3 that we measured takes a quarter of the time. At 144 pictures a second, a key moves you after 4 ms on average, and not after 11.
- **See where your mod runs.** `bqcc --engines` names [what FTEQW, Quakespasm-Spiked, Ironwail, DarkPlaces and bqtools lack](docs/reference/bqcvm.md#which-engines-have-it) of what it calls, with the place in the source. And `bqcc -O2` makes a mod faster: Copper runs 25% fewer statements.
- **On Windows** there's [the game](docs/install.md#on-windows) now, in `bqtools-game-0.1.5-windows-x86_64.zip`.

**How things move.** Most of this is for programs of version 6, as Quake's own are. Those of version 7 keep [FTEQW's way](pkg/qcserver/README.md#held-against-ids-own-server) in seven things.

- Monsters turn and step as in Quake, items have the same boxes, walls slow you down by as much, and lifts, nails and corpses do the same. Where Quake, Ironwail and Quakespasm-Spiked agreed, ours had followed FTEQW.
- What a door or a train is made of no longer turns for a mod that doesn't ask for it with `DP_SV_ROTATINGBMODEL`. In Quake only the picture turns, and levels can have something turned that would then be in the way. Programs of version 7 and Hexen II's still have it.
- `sv_maxvelocity` is 2000 by default, and was 10000. It also holds for a speed that a mod has just set.
- Something thinks once in a frame at most. In programs of version 7 and in QuakeWorld's it can think several times.
- `vectoangles` gives whole degrees, and `team` begins at 1.
- What you do counts before a mod's `StartFrame`, and not after it.
- For a frame, a player who steps up something still counts as standing on the floor below.
- When two things are in the same place, the one that Quake would pick is hit or touched first. Monsters that stand as far from you along one axis as along the other turn as in Quake, and `sv_aim 0.93` aims as high as it does there.
- The sky makes things splash, and what starts inside a wall knows that it does. The world has no size of its own, as a mod may look at the middle of it.

**Hexen II.**

- Golems hit you. They ask the engine what stops their step, and we named the floor behind you, so nearly every blow of theirs came to nothing. Eidolon had the same.
- Hydras follow you along the surface of the water, where they got stuck. The mission pack's pentacles crawl, where they flew. Wind doesn't throw monsters into the air, and fish don't drop out of the water. A grenade thrown with your back to a wall waits for its time.
- Doors that turn push you out of the way before they crush you, and go back when they hit somebody.
- We ran its 57 levels on the server of [Hammer of Thyrion](https://github.com/sezero/uhexen2) beside ours, with a player who makes the same moves, and compared [every field of every thing](pkg/qcserver/README.md#hexen-ii). What a monster, a spell or a fall does plays out the same.
- It plays the tracks of its CD if you have them, and no longer its MIDI music. On a Mac with both, **Options**, **Sound**, **Music from** chooses, or `bgmtype`.
- The mission pack also runs with the program of the unofficial patch 1.15, whose format we didn't read.

**Mods and levels.**

- In a mod for QuakeWorld you jump and climb ashore as there, weapons kick, chat makes its sound, and a level ends where the mod says. The game also finds a mod's code in `qwprogs.dat`. We tried FortressOne with all nine classes, its own menu and its own screen, and with six players on a server.
- [What mods still ask for](pkg/qcserver/README.md#what-mods-still-ask-for) is a short list.
- A door, lift or train asks who is near and no longer goes through everything in the level. Big fights in Arcane Dimensions take about half the time, as it's quicker to say which wall is nearest. All else stays the same: we compared every field of every thing in 472 levels.
- A mod for Quake can have levels in Half-Life's format, and they run the mod's code. Before, you could only look around in them. Levels whose clip nodes are shared load too, as newer compilers for Half-Life write them.
- You can look around in every level of Half-Life, Team Fortress Classic and Deathmatch Classic. Four of the 135 were refused as damaged, as nothing collides with their pools of water.
- A mod can have crosshairs of its own: `crosshair` with a number less than 0 is a letter of the game's font, as in Ironwail. Brutalist Jam 3 has one for each weapon.
- The names that a mod's menu gives its pages work from the start, and a mod's screen is laid out for your window from the first picture.
- If you turn the tints down with `gl_cshiftpercent`, Copper and the mods made from it draw their own again. They look for `gl_farclip`, which wasn't there.
- Where a level has its light only in the extra lump `RGBLIGHTING`, a mod that asks how bright a place is gets that. It got full brightness.
- A server can give you short commands of its own, and open pages of a mod's menu. It still can't touch your keys, settings or files.

**Picture, sound and keys.**

- A key moves you in the [next picture](docs/playing/picture.md#how-you-move), also when you play alone or host a game. When a picture takes long to draw, you still go on evenly. The game itself plays out the same. **Walk at once** in the menu turns it off, also on servers, and so does `cl_nopred 1`.
- [`classic 1`](docs/playing/like-quake.md) now also looks like Quake's own renderer. We ran that beside ours in the same places and demos. Explosions and shots give white light, also on walls that turn away from them, flames keep their colours, lamps jump, monsters have the light under them, and clouds and waves move as they did. To have only a part of that, there are `r_light_quake` and `r_flow_quake`. Without `classic`, all looks as before.
- Plain dots are squares, as in Quake: with `classic 1`, and with `r_particles 2`. They were round. The sparks of an explosion fall as slowly as there.
- Only the left button of the mouse fires. In bqplay the right and the middle one fired too, besides what they're bound to.
- `cl_movespeedkey` says how many times as fast it is to run.
- Music in FLAC files can have 32 bits a sample. Blood's own decoder reads them now, in less than half the time for the usual ones.

**For those who write QuakeC.**

- `bqcvm engines progs.dat` says the same as `bqcc --engines`, without the source. What a mod only calls after `checkextension` or another question to the engine is optional. So Arcane Dimensions lacks nothing in any of the five engines, and has 12 such calls that Ironwail doesn't know. It's read from the engines' code and not tried, and the page says what that leaves open.
- `bqcc -O1`, `-O2` and `-O3` [make a mod faster](docs/reference/bqcc.md#a-faster-program). They only left out names before. In Copper with every monster awake, the server runs 15% fewer statements with `-O1` and 25% fewer with `-O2`, and the file is 24% smaller than without `-O`, where it was 17%. The mod does the same: we compared every field of every thing in id's 32 levels. Without `-O`, programs are the same to the byte as before.
- Whole numbers in programs of version 7 are as fast as floats: a loop of them takes a fifth of the time that it did or less, and one with pointers less than half. Programs of version 6 run as fast as before or a little faster.
- A program can have as many globals as there's memory for, and those in FTEQW's 32-bit format run. 65,536 were the most. `bqcc` doesn't write that format yet.
- `bqcvm decompile` turns programs of version 7 back. Of FortressOne's three programs and Nazi Zombies: Portable, 1,259 of 4,540 functions stayed empty, and `bqcc` took none of the four sources. Now 80 are empty, `bqcc` takes all four, and [4,431 functions do the same](pkg/decompiler/README.md#how-well-it-works). The source is there at once. The check after that can take half a minute or more for programs so big.
- It also turns back what `bqcc -O` made, which is less like its source from `-O2` on, and a `struct` that was copied three words at a time. The source of Brutalist Jam 3 didn't compile for that.

**On Windows.**

- The game has mouse look, sound and gamepads, and draws with the processor. We tried it on one PC with Windows 11, with a PlayStation 5 controller by cable and by Bluetooth. Those of Xbox and PlayStation 4 should work too, but nobody has tried them. It isn't signed, so Windows may warn you.

**For those who build it.**

- bqtools is written for Blood 0.0.29 now.
- `bqagent` knows which doors and lifts of Hexen II's levels are there for its class and skill, and that a door can have its way in `angles`.
- `bqlevel check` finds faces without their light also in levels that have it only in an extra lump.
- The server and a player's prediction have [one copy](pkg/movement/README.md) of how a player speeds up, slows down and slides along walls.
- For games in Blood, `qc.Attenuation.None` is `qc.Attenuation.Everywhere`, which is what it does.
- `play` is smaller. Its menu is the package [`menu`](pkg/menu/README.md). Hosting, the search for games, passwords and `rcon` are [`lobby`](pkg/lobby/README.md), so an app hands `poll_network` a `lobby.Network`, and asks the session and not its round for `next_change`.

## 0.1.4

Explosions, shots and blood have a new look, rockets throw shadows, and fire and lamps glow. Mods show effects of their own, and you can change one while you play. If you host a game with a password and go to another with `game NAME`, please update: the next one was open to everyone.

**For players.**

- Quake has a new look: explosions are fire that turns to smoke, rockets leave smoke that hangs in the air for a second, and blood is drops and red mist. A mod's own effects come before ours. [`cl_particles_quake 1`](docs/playing/picture.md#what-it-shows) brings back the dots.
- The light of rockets, explosions and shots stops at walls, and up to four such lights at once throw shadows: of walls, doors, monsters and items. It went through walls, as in Quake. `r_dynamic_shadows` says how many do, and `r_dynamic_shadows 0` has it as it was. If the processor draws the level, two lights have shadows, and only of walls and doors.
- Fire, explosions, lava, teleporters and lamps glow faintly into what's around them. `r_bloom 2` has them glow more, and `r_bloom 0` not at all. It takes a graphics card, and on a phone's web page it's off.
- Explosions, shots and blood leave marks on walls, also on doors and lifts. They fade after a minute. `cl_decals 0` does without them, and `cl_decals_max` and `cl_decals_time` say how many there are and for how long.
- Mods show their own explosions, smoke and sparks, as DarkPlaces and FTEQW do. They describe them in `effectinfo.txt` or in `particles/NAME.cfg`, and Arcane Dimensions is one of them. Quake's light stays with a rocket or an explosion whose effect brings none. On a server of FTEQW's you see those that the server's program lets go off, but not what things leave behind them.
- A mod whose folder has nothing but effects is in the menu, and `-game` takes it.
- Horde has explosions of its own, with sparks, smoke and stains. Its boilers burst with steam, and what you pick up gleams. The web page has all of that too.
- [`classic 1`](docs/playing/like-quake.md) also brings back Quake's plain dots, its fireball and light that goes through walls. Nothing leaves marks or glows then. It changed only how the game feels. With it, the picture is that of 0.1.3 with `r_particles 2`, which has the dots plain instead of glowing, but for two repairs below: the light of explosions right on a floor or a wall, and the splash of lava.
- On a lift of somebody else's server, your feet stay on it. On one at 40 units a second, you sank in by 3.5 units on the way up and hung as far above it on the way down, and on one at 150 by up to 12.
- An explosion right on a floor, a wall or a lift lights that too, as in Quake. It stayed dark under every grenade that went off on the floor, also in Horde.
- Lava splashes when Chthon rises from it and when he dies, also for those who play over a network. That didn't show, as the splash begins just under the surface.
- The game no longer stands still for good if you go to another level while it looks up the addresses of several servers.
- A recording of a whole QuakeWorld game (`.mvd`) goes on after a gap, and also if it starts in the middle of a level.
- When the processor draws the level, as it usually does on Linux, a picture in it that a mod's program makes anew shows at once.

**For those who host a game.**

- [`game NAME`](docs/reference/console.md) keeps who may join, the port, the password and the one from `rcon_password`. The next game was open to everyone, on the usual port and without a password.
- `port 65535` works.
- Players with bqtools or FTEQW see a mod's own explosions and trails on your server too, if they have the mod. [All others](pkg/netserver/README.md#effects-of-a-mod) see Quake's.
- A third player can join from an address that two others had before. One of those two took the packets that were for the new one.
- Whoever gets the place of a player who left, such as a bot, sees all that the game shows. Some of it was hidden if that player had a program of the server's running.

**For agents, scripts and tests.**

- `bqagent` no longer stops when it's sent to a place very far outside the level.
- `explore` goes on from beside an open door. It took the player's own place for one that they hadn't seen yet, and ended there.
- A level with a door that has a huge `lip` no longer fills the memory.

**For mappers.**

- `bqlight` leaves out a damaged face in another light channel instead of stopping.
- The most memory that `bqvis` may take includes what it writes.

**For those who write QuakeC.**

- [Change an explosion while you play](docs/modding/effects.md): with `live` or `--live`, a change to `effectinfo.txt`, `particles/NAME.cfg` or a picture of theirs shows with the next effect. A mistake shows in a corner until it's gone, and the game goes on as it was. [All words](docs/reference/effect-files.md) that such a file can have are on one page.
- `particleeffectnum` takes any name, and [a file of the mod](pkg/scene/README.md#effects-of-a-mod) says what the effect looks like. It knew 12 names, and showed Quake's own particles for them. `checkextension` says yes to `FTE_SV_POINTPARTICLES`, so mods such as Arcane Dimensions use effects of their own.
- In `effectinfo.txt`, `type decal` and the lines that begin with `stain` leave marks on walls. A few [words of our own](pkg/effects/README.md#words-of-our-own) let a particle start late, change over its life, take the light of its place and end softly at a wall, and there are pictures for it that a mod needn't bring.
- `trailparticles` does something, and so do the fields `traileffectnum` and `emiteffectnum`, or `traileffect` and `emiteffect` in a map.
- In a program for players, `boxparticles` shows such an effect all over a box, and `particleeffectquery` gives its name.
- `pointparticles` no longer plays the sound of an explosion with `te_explosion`, as in FTEQW.
- `bqcc` goes on after a stray bracket in a function behind a `!`, and says where it is. It stopped with a fault of its own.
- An `accessor` for values of its own name, such as `accessor a : a`, is an error instead of a crash.
- `bqcc` gives a warning about what's behind an `&`, or set through a pointer, once and not twice.
- `bqcc lsp` no longer stops when an editor asks about line 4294967295.
- `bqcc lsp` no longer shows a use of `prior` where a file starts, and the lines for a debugger don't point there for code that `bqcc` adds itself.
- A program or an archive with thousands of names that were chosen to be slow to look up isn't slow any more.

**For those who write games in Blood.**

- `particleeffectnum` and `pointparticles` are there for a game in Blood, and [horde's effects](examples/horde/effects.blood) show how to use them.
- `bqcc` takes a `for` through all values of an enum, such as `for kind in Kind.values()`.

**On Windows.**

- `bqcc` compiles a game in Blood whose files are named with `\`, as in `game\package.blood`. It took that file for a part of the game, and stopped.
- `bqcc --emit=blood` calls the package after its folder. If the path had a `\` in it, the name was the whole path.

## 0.1.3

Agents and scripts can play, you move at once on servers of Quake's own protocol, and the programs for the command line are there for Windows as an experiment. If you play on servers of others, or run one, please update: strangers can do less harm.

**For agents, scripts and tests.**

- [bqagent](docs/reference/bqagent.md) plays Quake by lines of text, without a screen. It says what a player would notice, in words or in JSON, and time only passes when it's told to. It has no AI of its own.
- It draws what the player has seen of the level as a map of text, and what they see now as a picture, without a graphics card. `save` and `load` are for trying something again.
- [`bqagent --script`](docs/reference/bqagent.md#scripts) tests a mod. `expect` checks something, `wait` lets the game go on until it's so, and the exit status tells a failed check from a fault in the program.
- [`bqagent --live`](docs/reference/bqagent.md#with-code-that-changes) is for an agent that writes a mod. Once it has saved a file, the next command goes by the new code, or the answer says what's wrong with it.
- [`bqagent --mcp`](docs/reference/bqagent.md#as-an-mcp-server) is an MCP server, so that an agent can play with tools. One finished e1m1 with it.
- [`bqagent --with-others`](docs/reference/bqagent.md#with-others) plays with people, on servers of Quake and QuakeWorld or as the host. What others say is marked as from strangers, and our own servers tell everyone who is an agent.
- [`attack`, `hold` and `follow`](docs/reference/bqagent.md#orders-for-a-fight) lead a fight at each tick while the agent thinks. They turn, react and miss as a person does, and `--attack easy`, `medium` or `hard` says how well. `attack` and `hold` only work alone and on servers that allow them, with `serverinfo agent_attack 1`.
- [`duty`](docs/reference/bqagent.md#duties) says what the player does while the agent thinks: explore, follow somebody, go somewhere, guard a place or leave with all comrades, and fight, fetch and come back after death on the way.
- In co-op, bqagents go to what any of them has seen, make way for each other in narrow places, and share out the buttons of a door that takes several. Answers say where comrades are.
- On somebody else's server it knows id's dead monsters by the frames they lie in, so it doesn't go on shooting at them.
- bqagent plays [Hexen II](docs/reference/bqagent.md#hexen-ii) too, with its classes, mana and artifacts.
- It was tried in 39 levels of both mission packs, the re-release's episodes, Arcane Dimensions, Quoth, Copper and Alkaline, most of them for less than half a minute. It names the packs' weapons and powers, and finds what takes away a mod's lasers and walls.
- [`go to`](docs/reference/bqagent.md#finding-the-way) finds its way round walls, up stairs and lifts, over gaps and through water, and `explore` goes to what the player hasn't seen. If a door shuts the way, the answer says what opens it, as far as the player knows.
- `go to` makes way for a lift that somebody else is on, walks round barrels, or up to one that blocks the only way, and in co-op goes to comrades in sight too.
- Orders stop before lava and slime. Answers say what hurt the player and what a drop ends in.
- A fault in a mod's program names the function, and the file and line if the program has them.

**For players.**

- `bqwindow`, which plays the game, is called `bqplay` now. On Linux, delete the old one in `~/.local/bin` yourself.
- `bqterm`, which played in a terminal, is gone. [bqagent](docs/reference/bqagent.md) takes its place for agents and tests, and [0.1.2](https://github.com/phughesmcr/bqtools/releases/tag/v0.1.2) still has it.
- The console says a fault in a mod once in each level. Two in turn filled it.
- The levels of Quake 64, an add-on of the re-release, can be played. All 32 were loaded and walked in for a few seconds, and none was played to its end.
- A `.vis` file beside a level says what can be seen from where, as in other engines. With one from VisPatch, `r_wateralpha` works in levels that were made without see-through water. [`external_vis 0`](docs/playing/picture.md) goes without.
- [You move at once](docs/playing/with-others.md#join-a-game) on servers of Quake's own protocol too, and in Hexen II. At 100 ms there and back, a key moved the player after 12 ms and not after about 130. Levels with a gravity of their own, such as `e1m8`, are no exception. Your own jump sounds at once too, there and on servers of QuakeWorld. `cl_nopred 1` waits for the server as before.
- Other players move more evenly, also when packets come late or get lost. Once a hold-up is over, you see the present at once.
- A weapon key no longer gets lost with a packet on Quake's own servers. A shot at the same moment comes from the new weapon, unless that very packet gets lost.
- The screen says when a server has been silent for two seconds. If one refuses your copy of a level, the console names the file.
- [Files from a server](docs/playing/with-others.md#missing-files) only count while you're on that server, so they change neither your own levels nor those of other servers. If a server has a newer version of a level that it gave you, that one comes. The old folder `downloads` isn't read any more.
- `cl_downloads_mb` limits what the files from all servers take on your disk, 4096 MB at first. The console says when there's no more room, and where the files are.
- A mistyped `password` or `rcon_password` no longer goes to the server.
- A mod's program can only read the kinds of files that games have. So it can't read a console's log, which can have your password in it.
- On servers of FTEQW, you stay connected when the game names a model or a sound late, or shows particles of its own. You hear such a sound, but don't see such a model or such particles yet.
- QuakeWorld recordings of protocol 24 and 25 play, and so do recordings whose clock leaps.
- Nobody gets caught any more in a corner that's only a unit deep, as could happen on the first ramp of e1m1.
- In a deathmatch, those with about as many frags as you are listed beside the status bar, as in Quake.
- [`r_viewmodel_quake 1`](docs/playing/picture.md) holds your weapon where Quake did.
- [`classic 1`](docs/playing/like-quake.md), or **Feel** in the menu, has the weapon, the kick of your shots, monsters' movements and what comes after a death as in Quake. `classic 0` brings your own settings back.
- An archive without a number, such as `mymod.pak`, comes before `pak0.pak` and the others that have one, as in FTEQW. Before, the game's own files could win.
- Files that an archive names with `\` are found, and so are those of a ZIP with a program in front of it.
- Small damaged levels, WADs and archives that were made to fill the memory or to take seconds are refused, or read without what's damaged.
- A damaged FLAC file no longer stops the game, and a damaged Opus file no longer slows it down.
- Every TGA is read the same way, as in FTEQW: only the bits of a pixel say whether it can be clear. Grey ones with 16 bits are read too.
- A picture with a side of more than 8192 texels, or with more than 32 million in all, is refused, whatever its kind. A PCX of less than 1,000 bytes could take 330 MB.
- A model of the re-release turns to you if the old one does.
- A mod's status bar is painted faster if it draws large pictures small. A page made to be slow took 8 seconds, and now takes one.
- A program from a server can no longer keep your game busy with a small file that has a large picture in it, long separators or JSON. All of that counts as its work.
- A saved game can't bring an alias that takes the place of a command, and the name of a level can't run commands.
- The web page no longer freezes for seconds while a game starts, most of all in Safari. It says "Starting" until the first picture is there, and how far it is. Horde begins in less than half the time, as other threads unpack its pictures. Without WebAssembly, as in Safari's Lockdown Mode, the page says what's missing.

**For those who host a game.**

- `port 127.0.0.1` hosts a game that only programs on this computer can join, and `port 127.0.0.1:26005` does so on another port. Without the port, the address was ignored and the game open to your whole network. What's no port or address is refused now.
- `sv_antilag` also counts for players of Quake's own protocol, so that their shots hit what they saw. And no player can pick the moment that suits a shot best any more.
- Players can [`pause`](docs/playing/server.md#while-it-runs) a game on a server, but not a deathmatch. `pausable 1` allows it there too, and `pausable 0` forbids it everywhere.
- With [`spectator_delay 10`](docs/playing/server.md#while-it-runs), those who watch a deathmatch see it ten seconds later, so nobody can follow an opponent on a second machine.
- The server only tells a player of sounds, sparks and flashes that the player could notice. So a changed game can't show where everyone is by their sounds.
- A host or server needs far less time to work out what each player sees. In `shib1`, a level of 59 MB, a host with seven guests took 0.66 seconds of processor time each second, and now takes 0.1.
- Players of Quake's own protocol get fewer frames if their line can't take all of them, and no longer fall ever further behind. That was tried in a simulation, not on a real slow line.
- Whoever hasn't loaded a level after five minutes loses the place to others, but not while files still come from the server. Whoever was getting a file when the level changed gets into the next one.
- A teleporter's turn holds, also when a packet gets lost.
- A level with a long list of sounds or models no longer loses some of their names.
- Nobody can have a name that looks like a message, or one that somebody else has, watchers included. Everyone hears of a new name by `setinfo name`, and new names and pauses count as talk, so nobody can fill the screens of others with them.
- Engines that only have the letters of the game's font get more names and messages without question marks: `Nguyễn` comes as `Nguyen`.
- Passwords stay out of the server's log.
- Strangers can do less from made-up addresses. The number that they would have to guess has 56 secret bits instead of 32, each address gets only so many answers to requests to join, and no single packet can silence a player.
- A mod's program that never ends no longer holds up the game for long. After as much work as 500 million statements in one frame, or at the start of a level, its calls fail until the next frame. The most that we saw a mod do is 28 million.

**For mappers.**

- `bqlevel`, `bqvis` and `bqlight` read levels of Quake 64. What they write is a level of Quake, so `-o` has to say where it goes.
- `bqbsp` and `bqlight` find a map's WADs if their path has `\t`, `\n` or `\r` in it, such as `gfx\textures.wad`.
- Levels of Half-Life: Blue Shift, which have two tables the other way round, can be read. We only tried it with levels made for it.
- `bqpack` unpacks no file that Windows takes for a device, such as `con` or `aux.txt`. It also makes no ZIP that it couldn't read again: one of 4 GB, or with a file of more than 1 GB.

**For those who write QuakeC.**

- The field `viewzoom` zooms a player's view, as in FTEQW, QuakeSpasm-Spiked and DarkPlaces. It works on a server too, and in recordings.
- Sprites can have 32 bits for each texel, with any colour and half transparent.
- The bones of an `.md5mesh` are found by their names in the `.md5anim`, so the mesh can have more of them. It's refused if something hangs on a bone that the animation lacks.
- No model or `.skin` file takes long to load because of how it was made. One of 1 MB could take two seconds, and a `.skin` file six.
- An `.mdl` whose scale or origin isn't a number is refused.
- `json_parse` reads what FTEQW reads: comments, commas at the end, and numbers such as `01` and `0x10`.
- `sprintf` knows `q` for numbers of 64 bits, and `digest_hex` knows `SHA224`.
- `argescape` and `%S` write text as FTEQW does. `tokenize` and the console read it back whole, with quotes and line ends in it.
- `fseek` and `fsize` treat places as FTEQW does, also those of 64 bits. Writing after the end of a file fills the gap with zeros, and `fopen` only appends to a file that the program wrote itself.
- A program from a server can write a file again without the old version counting towards its 16 MiB.
- `bqcc` without `-g` deletes a `progs.lno` from before that would name the wrong lines.
- A fault at the start of a `csprogs.dat` names the function too, and one in new code no longer gets lost while the game takes that in.
- A number that stands for no string reads as an empty one, with a warning for each place in the program, as in FTEQW. It used to be a fault.
- A float that doesn't fit in a whole number becomes the lowest one, as in the engines, and `bqcc` works out constants the same way.
- A `switch` on a vector can have a range of cases from one corner of a box to the other, as in FTEQW.
- In Hexen II's programs, a call with one argument leaves the second as it was, as in the engines.
- The console warns of each place in a program only once, and cuts names after 1024 bytes.
- A program from `fteqcc` has its `StartFrame`, `PlayerPreThink` or `SetNewParms` called also if no QuakeC mentions them, as in FTEQW.
- A game in Blood that's written out as QuakeC plays the same when `fteqcc` compiles it: whole numbers stay whole.
- A function that sets itself as its own `think` stays one function when `bqcc` writes the game as Blood. It got a second one that called it.
- `bqcvm decompile` gets the arrays of `fteqcc`'s programs right: their names, their first values, those of vectors, and what the program reads before it changes them. It leaves out a function that looks into an array of a `struct`, and says so.
- What `bqcvm decompile` makes of a program from `bqcc -O 1` has the checksum that engines ask for. They refused some before. If it ever has another, `bqcvm` says so.
- `bqcvm decompile` no longer reads a part of a vector after the whole of it has changed, as in `a = v_z; v = v * 0;`.
- `bqcvm decompile` keeps all of a vector that a call passes, as in `setsize(self, '-16 -16 -24', '16 16 32')`. In programs such as Quoth's, and those from `bqcc -O 1`, it could write only the first number, and its own check didn't notice.
- `bqcvm decompile` keeps what a local still has from the function's last call, and writes `self.a = self.b = f();` so that it compiles.
- `bqcvm decompile` takes a fifth of the time for the program of horde: 0.02 seconds and not 0.1. Its check copied most of what it knew of a program at each step.

**For those who build it.**

- bqtools is written for Blood 0.0.28 now.
- Packages have names that say what they are: `strokes` is `drawcalls` now, `reel` is `glcommon`, `visit` `netclient`, `serve` `netserver`, `shelf` `installs`, `recover` `decompiler`, `sums` `checksum`, `damage` `corrupt`, `grip` `padcontrols` and `loader` `dynlib`.
- Many types, functions and constants have the names that Quake and other engines use, such as `protocol.ServerInfo`, `bsp.Lump`, `Vm.abs_bounds` and `BrushModel.head_nodes`. Structs of choices end in `Options`, and limits start with `MAX_`.
- `bqlevel info --json` says `lumps` and `extra_lumps` instead of `tables` and `blocks`, and the programs' messages call them lumps too.
- [agent](pkg/agent/README.md) is what `bqagent` is made of.
- [wayfinder](pkg/wayfinder/README.md) finds a way for a player through any level, with nothing but the level's file.
- [automap](pkg/automap/README.md) has the `Canvas` that `bqagent` draws its map on, for maps of your own.
- `net.Host.new` takes a `net.Settings` with all that you choose for a server, apart from how its game goes. `words.next` returns a view instead of a copy, and `Host.send` only borrows its message.
- `bsp.entities_place` takes a function that reads a part of the file, and returns `None` for what isn't a level.
- `engine.SaveFolder.for_server` has a folder for each server, and `keep_download` puts a file there in the place of an older one. `Game.use_downloads` says whose files count.
- An app that sets `is_repeatable` in its `play.App` gets the same game from the same input every time. `vm.fingerprint()` tells two states of a game apart by a number, which is the same again after a save is loaded.
- `vm.limits.work` counts all that a program has the engine go through, such as long texts, room for buffers and the lines of `traceon`, and stops it before the work is done.
- `vm.text` no longer fails. A number that stands for no string gives an empty one.
- Damaged programs and states that stopped the engine when a running game took over another program are refused or read safely. Names chosen so that they slow a look for them down no longer do.
- `words.truncated` makes whole numbers of floats as x86 does.
- `bqbench games DIR` plays every level of the games in a Quake folder and checks that nothing goes wrong, and that a save goes on as before. It [compares two versions or two computers](bench/README.md#trying-the-engine-on-real-games), and can join servers of FTEQW and mvdsv.
- `bqbench mutate COPY PACKAGE` changes any package of Blood in small ways, and [says which changes its tests don't notice](bench/README.md#what-the-tests-dont-notice).
- [sheets](pkg/sheets/README.md) has a game's own pictures and letters, and the `Mark`, `Font`, `Layout` and `Poster` that were in `play`. `play.read_art(game)` reads them.
- [hearing](pkg/hearing/README.md) says which sounds and which music a player hears. `Ears`, `Volumes` and `Music` were in `play` too.
- Values that belong together go together: `render.Size` says how large a picture or a window is, `collide.Course` where a box wants to go, `scene.Showing` and `scene.Arrival` what a view shows and when a frame came, and `play.Helpers` keeps the channels between a session and its tasks.
- `Session.menu_poster` takes the place of `menu_marks`, and gives a whole `Poster`.

**On Windows.**

- The programs for the command line are there for Windows too, as [an experiment](docs/install.md#on-windows). All tests pass on Windows Server 2025, and we tried no other Windows. The programs aren't signed.
- `bqserver` doesn't hear what's typed there, `bqagent --with-others` waits for the next line before the game goes on, and `bqbench` can't time other compilers.
- The game isn't in the download. It shows a level, but there's no mouse look, no sound and no gamepad yet.
- A mod's program can't write outside of its folder by a name with `\` or `C:` in it.

## 0.1.2

Repairs, two more formats for music, and code that is easier to use in parts.

**For players.**

- Music can be in FLAC and Opus files too, and goes round where their `LOOPSTART` says, as with Ogg Vorbis.
- With `noclip`, the beam of your lightning gun still shows when you're inside a wall or outside the level, and so do explosions and sparks.
- While a level loads, a server can't fill your memory any more with the names of teams and skins or with a level's rules. They count against the 32 MB that may wait.

**For mappers.**

- A texture whose name starts with `!` is a wall in levels for Quake and Hexen II, as it is for `bqbsp`, `bqlight` and id's engine. The engine drew it as a liquid, and `bqvis` had it sound like water or lava. In Half-Life it's still a liquid.

**For those who write QuakeC.**

- `isdemo` says 1 while a recording plays. It always said 0.

**For those who build it.**

- bqtools is written for Blood 0.0.26 now.
- More of it can be used on its own, and each of these packages needs less than what it was a part of:
  - [collide](pkg/collide/README.md) says whether a box can get from here to there in a level, without a server.
  - [scene](pkg/scene/README.md) has how a level looks to its player, apart from the keys, menus and settings of [play](pkg/play/README.md). [keys](pkg/keys/README.md), [automap](pkg/automap/README.md) and [lettering](pkg/lettering/README.md) come from there too: which keys are down, the plan of a level, and text in the letters of a game.
  - [nq](pkg/nq/README.md) is the connection of Quake's own protocol, and opens no socket. Neither does [netclient](pkg/netclient/README.md) any more, which plays on a server of others.
  - [miptex](pkg/miptex/README.md) reads and writes textures, so that [wad](pkg/wad/README.md) needs no format of levels.
  - [mapping](pkg/mapping/README.md) has what tools for levels share.
  - [music](pkg/music/README.md) reads MP3, Vorbis, FLAC and Opus, in place of `mp3` and `vorbis`. The decoders are those of [korotkoff](https://github.com/sithtoast/korotkoff) now.
- What means QuakeWorld is called `qw` now, and no longer `world`: `net.Host.speaks_qw`, for example.

## 0.1.1

A version of repairs. We read most of the code again, and tried damaged and hostile files on it. What stopped a program in 0.1.0, or went on for ever, now gives a reason. If you play on servers of others, or run one, please update.

**For players.**

- The game in a terminal is called `bqterm` now, and no longer `bqclient`.
- The logo and the icon have a Q of our own, as the one before was too close to Quake's. On macOS 26 the icon has a layer more.
- A mod can no longer put your keys back to how they came with `resetdefaults`, or fill the memory with names, texts, pictures or questions.
- A damaged save, recording or level no longer stops the game, and neither does a mod that sets a player's health as low as numbers go.
- What a server can have waiting on your machine is limited by its size.
- A short config can't take all of the memory any more, and a mod that sprays thousands of millions of particles doesn't stall the game.
- A level for Hexen II that you drop alone on the web page finds its own game.
- On an FTEQW server, the game notices that you're dead or have the axe in hand, and shows more than 255 of an ammunition.
- "The game goes on" shows only after a pause, and no longer whenever you join an FTEQW server.
- A recording or a server that says you see through the world's eyes no longer stops the game, and neither does a title whose recordings are over at once.
- In split screen, the first player keeps their place when another one starts a level for fewer.
- A setting that's no number, as a mod can write it, no longer changes the window for ever or holds up the picture in a terminal.
- A gamepad that was unplugged while it asked to play along can be the first player's again.
- In the menu you can choose "automatic" for the renderer and the language of the system. Before, that asked the game what they were set to, and changed nothing.
- A game with no letters of its own gets ours in the window too, for its menu, console, help and messages, as it did on the web page. In split screen, the console of one player no longer shows the text of another.
- If you join a server and lack its level, the game that you had goes on with its own program.
- A recording of QuakeWorld whose times run backwards no longer fills the memory.
- If the graphics card can't go on when the picture changes its size, nothing shows instead of a picture that was never finished.
- [A comparison](https://github.com/phughesmcr/bqtools/blob/v0.1.1/docs/reference/engines.md) of bqtools with FTEQW, QSS, Ironwail and DarkPlaces is new, with the settings, commands and QuakeC of each.

**For those who run a server.**

- What waits to be read is counted for each player, so that nobody can fill the queue and get the others dropped.
- The server writes each change of a thing once for a player with QuakeWorld's protocol, and builds the list of scores only when it has changed.
- One packet of a QuakeWorld player counts as one move, as on other servers, and skins that players name have 16 MiB together.
- Whoever knows the `rcon` password can no longer change the passwords from afar with `in` or `defer`. That was refused only without them.
- Who comes back to a full server with Quake's protocol, after QuakeWorld's, gets their own place again.
- Who joins again with QuakeWorld's protocol while still in the game gets in at once. They used to wait for nothing, and to leave a player behind whom nobody moved.
- Players with QuakeWorld's protocol who lack more than forty files of a game get into it, whether the server gives those or not. They used to wait at the forty-first.
- `ban` with an address bans that address, also if somebody plays who is called like it.
- Words from a map, a PAK or a game are printed so that they can't tell your terminal what to do.
- Nobody can write ten times as many messages to the others by never saying that they show the level.
- Players who are refused get the whole reason, and one of Hexen II stays one when they join again without the server's program.
- A program that has filled its buffers no longer slows the server each time it makes another one.
- When Hexen II changes to another program, what a mod may write to your disk stays limited to the same amount.

**For modders.**

- `bqcc --emit=blood` translates QuakeC to Blood, and `bqcc --emit=qc` Blood to QuakeC. They take the place of the programs `qc2b` and `b2qc`, and have bqcc's options, such as `-I` and `--json`.
- `bqcc` no longer stops on a `##` that joins nothing, or on `mod()` of the lowest whole number and -1, and no longer hangs on a stray byte between the paths of a pragma. Its editor support shows the place of a mistake also while the program can't be read.
- `bqcc` asks for `itof` where a vector meets an `int` that isn't known, as in `v * i`. It called whatever function came first before.
- Calls to functions that call nothing themselves are faster, once a program is compiled again with this `bqcc`.
- `bqcvm` turns programs with structs, arrays or `-O` from `bqcc` back into source that compiles, with calls in the order that they had.
- With `--std=qcc`, `bqcc` takes a list that names some members of a `struct` and leaves out a string, a vector or an entity before them.
- The translation to Blood says so when a constant has a number that the engine has no name for. It wrote one without a value before.
- `bqcc --emit=blood` no longer stops on a global whose first value has a `?:` in it, and takes one as a parameter's default too. A global that starts with a function always starts with that one.
- `bqcc --emit=blood` writes Blood that Blood's compiler takes for more programs: those with a sum of constants as a parameter's default, with `Colour::RED`, or with a `find` in a loop that goes on while a global is set. It refuses, with file and line, a call that passes one of the engine's functions something else than that takes.
- `bqcc --emit=blood` puts a long condition on several lines, and keeps to 120 columns where it can. Each file says which one it's from without the folders on your computer.
- `bqcc --emit=qc` declares an array or a struct that only another constant takes a part of, and gets arrays of arrays right.
- `bqcvm run` takes a function or a field by its name, and keeps all of a number with 64 bits.
- `bqcvm` turns a program with tens of thousands of fields back into source four times as fast, and no longer stops on one whose first field has a name.
- `bqcvm decompile` checks a function of a thousand variables in a moment, where it took minutes, and says so if one has too many to check.
- `bqcc --emit=blood` gives a variable or a function called `fail` another name, as that's a statement in Blood. What's called `__LINE__` or another word of `bqcc`'s own gets another one when a program becomes QuakeC.
- What a program writes with `WriteByte` after a sound, a light style, particles, a line of text, a sky or fog, in the same frame, now also shows for those who play on the machine that runs the game. We took all of it for one unknown message.
- A limit on the work of a program also counts `memalloc`, `hash_get`, `coredump` and `tracetoss`. Texts of `calltimeofday` are freed.
- A program for the client can make a picture anew in every frame. After 256 MiB of them, there were only empty ones before.

**For mappers.**

- `bqbsp --subdivide` with less than 48 no longer hangs on some sides, and something that turns around a far-off target no longer stops `bqbsp`.
- `bqbsp`, `bqlight` and the game take a map's WADs from the same key, and the message about a level that's too large names the block that is.
- `bqlight` refuses to compare levels for different games, and a level without models, with a reason. `bqvis` leaves notes alone that can't be right, and refuses a damaged `.prt` rather than ask for all of the memory.
- `bqlevel decompile` takes seconds for a floor of very many tiles, and not minutes.
- `bqlevel decompile` no longer stops on a side with very many textures, nor `bqbsp` on a map whose first thing has a class that starts with a letter such as `é`.
- `bqvis` prints the names of textures, and `bqlight` those of files, so that they can't tell your terminal what to do.
- `bqbsp room` finds `room.map` also where there's a folder `room` beside it, and so do `bqlight` and `bqvis` with `room.bsp`.
- `bqpack unpack` also ends with 1 for a PAK or a ZIP that has a name twice, as it does for a WAD.
- A program that can't go on names the file in the same way in all of them, and `bqvis` and `bqlight` say which part of a level is too large for its format.

**For Blood coders.**

- The packages, and `b2qc` with them, read and use Blood 0.0.25. `b2qc` refuses three things that it got wrong before: `..` after the options of a call, an array's first value of the wrong length, and a `match` of bare numbers whose type nobody says.
- The compiler and both translators are packages now, `qcc`, `b2qc` and `qc2b`, so a program can call them. `vec` has points and directions, and `visit` the side of a game that somebody else runs.
- Many packages have names that say more, or went into another. `card` is `metal`, `decompile` is `bsp2map`, and `keyboard` and `mouse` are `input`. `browser` is part of `net`, `wander` of `engine`, and `olden` of `tool`.
- Some names in them changed too. In `qc`, `Movetype.None` is `Movetype.Still`, and `traceline` takes a `qc.Trace` in place of a `bool`. In `qcvm`, a limit that isn't set is `.None`. In `play`, what belongs to one player is in `Session.seat`.
- What makes a value from something is called `from_*`, such as `qc.Solid.from_number`, and `b2qc` no longer reads `of`. `vec.Point` and `vec.Box` are those of `bsp` and `mapc`, `disk.SearchPath` takes a list of names, and `find_fitting("maps/*.bsp")` is what `find_all` was. `play.Wish` has an `App`, which says what the program around the game can do.

### Check a download

`SHA256SUMS` has the checksum of each file. In the folder with your downloads:

```bash
shasum -a 256 --check --ignore-missing SHA256SUMS
```

[What 0.1.0 brought](https://github.com/phughesmcr/bqtools/blob/v0.1.1/CHANGELOG.md#010) also says what the programs run on, and how to check who built them.

## 0.1.0

The first version with finished programs to download. A small game of our own, Horde, comes with the window and the web page: ten waves of machines in an old foundry. Its sounds are mixed from [recordings that people gave away](https://github.com/phughesmcr/bqtools/blob/v0.1.0/examples/forge/recordings/CREDITS.md). Playing Quake takes its files, or [LibreQuake](https://github.com/lavenderdotpet/LibreQuake/releases), which is free.

| Download | What it's for |
|---|---|
| `bqtools-game` | Plays Quake and Hexen II in a window: an app for the Mac, and a folder with `bin` and `share` for Linux |
| `bqtools-cli` | The programs for the command line: compilers, tools for levels and archives, a server, and the game in a terminal |
| `bqtools-web` | The game as a web page, for a website of your own. To play in ours, there's nothing to download: <https://phughesmcr.github.io/bqtools/> |

**For players.** Quake, its mission packs, the 2021 re-release and Hexen II, with menus, saved games, music, gamepads, split screen, and multiplayer on Quake and QuakeWorld servers. Walls and skins can have relief and gloss, and models are lit from where their light comes from. The sticks have a dead zone and a curve each, and `ignore` silences a player. The web page has touch controls.

**For modders.** `bqcc` compiles QuakeC as `fteqcc` does, warns of likely mistakes, and works in your editor, where it can also rename a function in every file. You can also rewrite a mod's code while the game runs: it uses each change that you save, without restarting the level. `bqcvm` debugs a program and turns it back into source. `bqserver check` plays every level of a mod and says what goes wrong.

**For mappers.** `bqbsp`, `bqvis` and `bqlight` make a level from the map of an editor, with coloured light. `--lux` also saves the directions that the light comes from. `bqlevel` looks into a finished level and turns it back into a map. `bqpack` makes PAK, PK3 and WAD files.

**For Blood coders.** You can read a compiler, a virtual machine, a renderer and a game server, none of which has C of our own. You can also write Quake mods in Blood.

### What it runs on

- **A Mac** with Apple silicon, and macOS 15 or later. The app and the programs are signed and notarised. macOS only asks, the first time, whether to open something that you downloaded.
- **Linux** with glibc 2.36 or later. We tried Ubuntu 24.04 and Fedora 43. On Debian 12 the programs for the command line work, but the window of the game stayed white with the driver that draws without a card. On x86-64 the processor needs AVX2, which Intel's Core has since its fourth generation, and every Ryzen. On arm64 it needs Armv8.2 with the dot product, which a Raspberry Pi 5 has, and a Raspberry Pi 4 hasn't.
- **Windows** isn't supported yet.

[Get the programs](https://github.com/phughesmcr/bqtools/blob/v0.1.0/docs/install.md) says how to install them, and which libraries the game takes on Linux.

### Known limits

- On Linux the processor draws the level, unless you set `vid_renderer gl`. The graphics card has only been tried with Mesa's software driver.
- The window is one of X11. On a desktop with Wayland it needs Xwayland.
- The web page has no multiplayer, and uses one core. It can be played by touch, but nobody has tried that on a real phone yet.
- `bqlight` doesn't know [a few keys of ericw-tools](https://github.com/phughesmcr/bqtools/blob/v0.1.0/docs/mapping/from-ericw-tools.md#keys-that-do-nothing) yet.
- This is a version before 1.0, so options and formats of our own can still change. So can saved games.

### Check a download

`SHA256SUMS` has the checksum of each file. In the folder with your downloads:

```bash
shasum -a 256 --check --ignore-missing SHA256SUMS
```

The files of a release can't change once it's there. With GitHub's own program, `gh release verify-asset v0.1.0 FILE --repo phughesmcr/bqtools` shows that yours is one of them. `gh attestation verify FILE --repo phughesmcr/bqtools` shows that GitHub built a file for Linux, or the web page, from this source. The files for the Mac have Apple's signature in its place: `codesign --verify --strict --check-notarization -R=notarized bqtools.app`.
