# qcserver

The rules of Quake around [qcvm](../qcvm/README.md), as a library: levels, monsters, physics, doors, weapons and players. It draws nothing, plays no sound, and opens no file and no connection. Its host gives it levels and what players do. It gets back what they see, as values, and what happens, as events. [seen](../seen/README.md) has the types of both.

[collide](../collide/README.md) reads a level and says where its walls are, [engine](../engine/README.md) finds the files and takes a game from level to level, [netserver](../netserver/README.md) lets in players on other machines, and [play](../play/README.md) adds a player at this one.

## Using it

```text
let server = qcserver.Server.new(progs.Program.from_bytes(program)?)
let player = server.join("ranger", 0)?
let _ = server.enter_level("e1m1", collide.Level.from_bytes(bsp)?)?
loop {
    server.set_input(player, seen.Input { forward: 400.0 })?
    let failures = server.frame(qcserver.FRAME)?
    for event in server.take_events() { .. }    // sounds, text, explosions, damage
    let view = server.view(player)?             // where everything is, health, ammunition
    server.clear_muzzle_flashes()
    if server.request is .Some(request) { .. }  // load that level, and call `enter_level` again
}
```

The caller provides a `qcvm.Outside` for what programs print.

- **For a host that shows and plays the level**, `server.model_names()` and `server.sound_names()` say what it uses. `server.lasting_events()` has the light styles, torches and ambient sounds so far, and `server.ambience_at(place)` how loud water and the sky are.
- **Boxes of ammunition and health** are levels of their own, such as `maps/b_shell0.bsp`. Before `enter_level`, `server.missing_models(level)` says which of them it could use, and `add_brush_file` gives it one.
- **Commands** run with `server.command("sv_gravity 100; map e1m2")`, in the language of [console](../console/README.md). It knows settings, aliases, the commands for levels, chat and cheats, `serverinfo` for what a program reads with `serverkey`, and `localinfo` for what only `infokey(world, NAME)` finds. All others come back as events.
- **Players** are one, or up to 16 after `server.command("maxplayers 16")`. That counts from the next level on.
- **To watch** without being in the game, `server.view_from(place)` is what there is to see from there, and `server.view_through(player)` what that player sees.
- **A level whose game runs on another machine** comes with `server.visit_level`, which runs nothing. `server.relay(event)` takes what the other machine says happened.
- **A program on a player's machine**, as [qcclient](../qcclient/README.md) runs it, starts with `server.set_program(player, true)`. Then `server.news(player)` has what each thing with a `SendEntity` says about itself, and `server.tell_again` says it once more if a packet got lost. `server.run_client_event(player, event)` runs what the program asks for with `sendevent`.
- **To save**, `server.state()` is all of a running level as plain data, and `restore` goes on from it, also with a program that was changed since. `state.to_save(program, "the Slipgate Complex")` and `State.from_save(text, program)` are for [files](#saved-games).

## Held against id's own server

What Quake, Ironwail and Quakespasm-Spiked (QSS) agree on is right, and [FTEQW](https://github.com/fte-team/fteqw) for what only it has.

Mods of version 6 are made for Quake's oddities or work around them, so those stay. A program of version 7 is made for FTEQW, and gets FTEQW's better way in seven things:

| | Version 6 | Version 7 |
|---|---|---|
| `vectoangles` | Whole degrees | With the fraction |
| Something that asks to think again within a frame | Waits for the next frame, but not in a program for QuakeWorld | Thinks again at that time |
| Doors that turn | In the way only [if the program asks](#differences-that-can-matter) | In the way as you see them |
| What a player who steps up something stands on | For a frame, still the floor below | The step, at once |
| `sv_maxvelocity`, unless somebody sets it | 2000 | 10000 |
| The sky | Splashes, like a liquid | Is air |
| The box of the world itself | 0 | That of the level |

`vectoyaw` gives whole degrees in all of these engines, and so it does here. A frame of the game lasts a 72nd of a second however many pictures the screen shows, or what [`sys_ticrate`](../../docs/reference/bqserver.md#how-long-a-frame-lasts) says on a server. A `think` hears the very time that it asked for. So in version 6 only what's due more often than there are frames comes late.

A program for QuakeWorld, which has a checksum of its own, gets the rules of id's QuakeWorld server, whatever its version:

- Players walk, jump, climb ashore and step by the rules of [movement](../movement/README.md), at this machine and as bots too. If its field `maxspeed` or `gravity` is 0, that counts.
- `bprint` and `sprint` begin with how much a text matters. Here everyone gets all of them, whatever their `msg` says.
- What it writes itself is read as [QuakeWorld's messages](messages/quakeworld.blood), so a shot kicks and lights up, and a level ends where the program says.
- An 8 in a sound's channel only says that it has to arrive, and `setmodel` leaves the size of what isn't a brush model alone.
- What it puts in `newmis` moves at once, and `StartFrame` also runs before the level's things come.

A program with a checksum that nobody knows has Quake's rules. If its `bprint` begins with 1, 2 or 3 and a text follows, that's how much it matters.

Where such a difference is a value, [quirks.blood](quirks.blood) has it, and finds all of them from the program.

We ran id's 32 single-player levels on id's own server and on this one, with the same random numbers. After each of 400 frames we compared every field of every entity, bit for bit:

| | Exact | Within a hair | Different |
|---|---|---|---|
| As it is | 19 levels | 9 | 4 |
| With id's way to trace a line through a level | 29 levels | 0 | 3 |

A move that ends at a wall can end up to a 32nd of a unit sooner here, as in QSS and FTEQW. That makes most of the difference, as the second row shows. "Within a hair" is less than 0.0002 units, and on `e2m1` 0.013. In the three other levels one thing each differs, for these reasons:

- **Whoever rides on a lift stays on the ground**, as in QSS. In Quake an ogre on `e3m6` falls on its lift again in every frame, and a grenade would clatter there.
- **What starts inside something still hits what's ahead of it.** On `e2m5` a box of health falls out of the level in Quake, and here it's there. Who gets touched is as in Quake: a rocket fired right in front of somebody hits them, and not the wall behind.
- **The world faces nowhere.** Quake keeps the `angles` that `e3m3` gives it.

A player from a script, who runs, jumps and shoots at random, soon meets other random numbers than on id's server. With [the same walks](../answers/README.md) for both, a player, their rockets and a grenade stay within 0.02 units.

## Differences that can matter

- **Doors that turn** are in the way as you see them, and take their riders round, only if the program asks for `DP_SV_ROTATINGBMODEL`, is one of FTEQW's version 7, or is Hexen II's. In Quake and Ironwail only the picture turns, and the source of QSS says that many levels have something turned that would then be in the way. In FTEQW they always turn.
- `sv_aim` is off, so shots go where the player looks.
- `random()` is never 0 and never 1.
- Something that was `SOLID_NOT` when it was last put somewhere, and is solid now, can be hit at once, as in FTEQW. In Quake shots go through it until it's moved or put there again.
- **`sv_idealpitchscale 0`** leaves `idealpitch` to the program. Otherwise it's set on stairs, as in Quake.
- **To know what a player knows**, `server.is_in_view(eye, angles, e)` says whether something is in front of somebody and not behind a wall, and `server.walkway(player, yaw, most)` how far they could walk that way.
- A player who presses into a corner that's only a unit deep gets out of it. Quake lets out only those who press straight on, and FTEQW leaves them all there until they turn.
- A player whose field `maxspeed` is 0 goes as fast as `sv_maxspeed` allows, but not in a program for QuakeWorld. In FTEQW that's so in the water, and on foot the player stands still.
- `random()` has a fixed seed, so runs repeat exactly.
- A fault in one entity's code is recorded, and the level goes on. FTEQW ends the game.
- A program may do so much in one frame, and to start a level, as 500 million statements would. After that its calls fail until the next frame. The most that we've seen a mod do is 28 million. A host sets another limit with `server.vm.limits.work`. FTEQW has a limit for each call, which we have too.
- `checkextension` only admits to what works.
- `sv_antilag 3` is the same as 2. [netserver](../netserver/README.md#shots-at-what-the-shooter-saw) says what 1 and 2 do.
- There's room for 16 players at most, and exactly as many as `maxplayers` says.
- `pause` stops the game for everyone, unless `pausable` is 0. By default nobody can stop a deathmatch, as in FTEQW, and `pausable 1` allows it. A game that stands still can always go on.
- Quad damage and the pentagram glow blue and red in every game. FTEQW leaves the one yellow glow that the re-release's Capture the Flag has for both.
- `sound` takes FTEQW's speed, flags and time too, and `pointsound` the speed. A sound can be 16 times as fast, and in FTEQW 2.55.
- A game can't be saved once its level is over, as in id's engine.
- An alias that a program made runs as the program's own command, whoever types it.
- `edicts` has a line for each entity, and `edict NUMBER` all that one has in its fields. In Quake `edicts` prints all of all.
- `profile` counts statements, as in Quake, but only from when it's first said. FTEQW has `profile_ssqc`, which measures the time.
- `give a` gives the second mission pack its own armours. In Quake and Ironwail that would be its new nailguns.
- In messages that a program writes itself, places reach 4096 units from the middle, as in Quake.

What FTEQW and DarkPlaces let programs ask for besides works as there, but for these:

- **Points and corners of a surface are where its door is now**, as in DarkPlaces. In FTEQW they are where the level's file has them.
- **The nearest point of a surface is exact.** In FTEQW it lies twice as far off.
- **`soundlength` and `getlight` work without speakers and without a screen.** FTEQW's dedicated server says 0, and the same grey everywhere. A compressed sound that's too long to play, with more than 300 seconds, takes 0.
- **What hangs on something that is pitched and turned stays in its place there.** FTEQW and DarkPlaces do the two turns in the wrong order.
- **`rotatevectorsbytag` turns the program's directions as the bone has turned.** FTEQW turns them the other way round.
- **Bones go from any skeleton to any other.** FTEQW's `skel_copybones` leaves one of the two ways out.
- **A new skeleton is in the first pose** until the program says otherwise. There can be 1024 of them.
- **A frame goes over into one other.** FTEQW has a third and a fourth, and Half-Life's controllers. `skel_ragupdate` isn't there.
- **Rain and snow fall to the bottom of their box**, and no further.
- **The temporary entities that only those engines have are Quake's own particles**, in the colours that come closest.
- **`particleeffectnum` gives every name a number**, up to 1023 of them. The server doesn't read a mod's files, so it can't say that nobody describes an effect.
- **`pointparticles("te_explosion")` and the 11 others that Quake has something for make no sound**, as in FTEQW. `seen.Event.stand_ins` says what they look like without a file.
- **`ex_prompt` keeps a player where they are** while it asks, such as which team to join. All answers show with a number, and the digit takes one. In FTEQW three show, and the control to step to the right takes one. That works here too.
- **A program that moves players itself, with `SV_PlayerPhysics`, always does so.** FTEQW has a setting against it. `SV_RunClientCommand` runs once in a frame, and not once for every packet.
- **A program doesn't hear the addresses of players**, and `logfrag` keeps no log.
- **Players on other machines don't see what a program puts into somebody's hand**, nor light alone, rain and snow. Quake's protocol has no way to say so. [Effects of a mod](../netserver/README.md#effects-of-a-mod) reach some of them.

## What mods still ask for

A made-up player walked each level of 16 games and mods and of Brutalist Jam 3, for a minute. Of what they call, only `ex_draw_bounds` isn't there. It draws boxes for whoever looks for a mistake in `mg3`, and without it nothing else changes. The rest is what they ask for and don't get:

- **Solid things that turn in Dimension of the Machine and `mg3`** turn as a picture and stay in the way as they were made: fans, cogwheels and the rings of teleporters. Their program turns them itself and doesn't ask for `DP_SV_ROTATINGBMODEL`. It's the same in Ironwail and QSS. We couldn't see what the re-release's own engine does.
- **`EX_EXTENDED_EF`** works, but not over a network, where Quake's protocol has no room for the glow of a candle that the death knight's shots have in Dimension of the Machine. How large that glow is in the re-release, we couldn't see.
- **`EX_MOVETYPE_GIB`** is refused, and gibs bounce as in Quake.
- **`DP_SV_POINTPARTICLES`, `DP_GFX_FOG` and `FTE_PART_NAMESPACE_EFFECTINFO`** are refused, and Arcane Dimensions has another way for each. QSS says no to the first too, as mods that hear yes take the engine for DarkPlaces.
- **`QUAKE_EX`** is refused, as only the re-release's engine is that.

### FortressOne

FortressOne 1.0.4 has three programs of version 7, for QuakeWorld: the game's, the player's and the menu's. We played it with all nine classes on id's levels, as it comes without any, and on our server on 127.0.0.1 with six players at once, each with all three programs. Nothing went wrong on our side. What it asks for and doesn't get:

- **`setlocaluserinfo`** does nothing in a program that came from a server, which is how its guests have it. Only a program of the player's own can change what they say about themself. FortressOne keeps its own delay of packets there.
- **Its menu's list of servers stays empty**, as programs can't look for servers here. Ours has one.
- **`uri_get`** fails, as no program here reaches the network. FortressOne sends the results of matches to a server of its own with it, and lets players log in there.
- **Watchers** play no part in the program: nothing calls its `SpectatorConnect`, `SpectatorThink` and `SpectatorDisconnect`.
- **`bind` and settings from the player's own program** don't count while the game runs on another machine. The commands of a server come the same way, and none of those may touch keys and settings.
- **`sv_gameplayfix_grenadebouncedownslopes`** is there, and off until somebody sets it, as in FTEQW.

### Nazi Zombies: Portable

The version of 24 December 2026 has left FTEQW for an engine of its own. Its program is of version 6 with a checksum that no other engine knows. All 20 of its levels load and run for 20 seconds alone, and in 16 a player walked and shot for 40. It can't be played through, for these reasons:

- **It calls builtins of its own engine by numbers that are others' elsewhere.** Among them are 99, 108, 500 to 529 and 600 to 613, for its screen, its zombies' ways and its files. In FTEQW 99 is `checkextension`, 500 `putentityfieldstring` and 601 `setkeydest`. In the four other levels, `lexi_facility`, `lexi_house`, `lexi_overlook` and `lexi_temple`, 108 has to say which player joins. Without that the program stops there, and nobody gets into the level.
- **Points, rounds and what can be bought are up to its engine to show**, as the mod has no program for the screen. Here Quake's bar shows.
- **It uses some models and sounds without a precache**, which counts as a fault in Quake.

## Another program while it runs

`server.adopt(program)` goes on with a program that was changed, between two frames of a level. It takes 5 ms on a Ryzen 9 9900X for `e1m1`, and 134 ms for the 4,600 entities of Arcane Dimensions' `ad_sepulcher`. Nearly all of that goes into the spawn functions, as said below.

- **All that both programs have goes along**, by its name and its type: globals, fields, functions that wait to be called, texts, buffers, tables and open files. What's new starts as the source says.
- **A global that the game never changed takes the new first value**, so a number that you change in the source counts at once. If the game has written just the old first value there, nobody can tell, and it takes the new one too.
- **A monster whose next function is gone** goes on with its `th_run` if it has an enemy, with its `th_walk` if it's on its way somewhere, and otherwise with its `th_stand`. Whatever else waits for such a function stops. `adopt` returns a line about each, such as `monster_ogre: ogre_walk3 is gone, so it goes on with ogre_stand1`.
- **A program that lacks what every level needs is refused**, and the game stays as it was.
- **What a spawn function sets to something else now counts for what's there.** Its old version and its new one run in copies of the server that are thrown away, so nobody hears a sound or counts a monster twice. A thing takes what differs between the two. What the game itself has changed since stays, but for the health of whoever is alive. Things that the level doesn't list, such as a grenade, have no spawn function to ask.
- **Blocks of `memalloc` keep their bytes.** Nobody knows which of them are functions or texts, so those can be wrong afterwards.

FTEQW's `applycompile` writes the game out as text and reads it back, and a monster whose function is gone does nothing any more.

## Another version of the level

`server.adopt_level(level)` goes on in a level that was changed, between two frames. It returns what has started, how many things have gone, and who was in a wall.

- **A thing is the same if all its keys are**, and for a door, its shape too. It stays as it is, wherever it has gone to. So do the players.
- **What's new or has changed starts** as at the beginning of a level. Whoever knew the old one, by a field or a global, knows the new one if it has the same class and `targetname`.
- **What's gone** counts no more in `total_monsters` and `total_secrets`. What belonged to it goes too, such as the field in front of a door.
- **What has been removed while playing** doesn't come back.
- **Whoever would be in a wall** is moved to the nearest place that could be reached before, and that has room.
- **The world's spawn function doesn't run again**, as it would set up the whole game. Only the world's keys are new.

On the same machine it takes 3 ms for `e1m1`, and 22 ms for a level from a map of 7 MB. [mapbuild](../mapbuild/README.md) makes such a level in memory, and keeps the numbers of its doors and lifts.

## Monsters that know the way

`movetogoal` steps straight towards the enemy, and tries around when a wall is there. The re-release has files with the ways through its levels, which [nav](../nav/README.md) reads. A program can have a monster walk by them with `ex_walkpathtogoal(dist, place)`. FTEQW always says that there's no way.

| Answer | The monster |
|---|---|
| 4 | Is on its way |
| 1, 2 | Is there, or as near as the ways go |
| 3 | Is held up |
| 0 | Has no way |

After all but 4, a program goes on with `movetogoal`, so a level without such a file plays as ever.

- **A monster only walks.** It takes no way with a jump, a ledge, a lift or a teleporter, and wades but doesn't swim.
- **It gives up for five seconds** when it comes no nearer for three.
- **The re-release's own programs hardly use it.** In `mg1` and `mg3` only a horde does. Id's game leaves it out unless it's compiled with `USE_ADVANCED_PATHING`. In a test with that, on the 30 levels of its episodes and four places for the player in each, 698 of 6194 monsters reached or saw the player within 90 seconds, and 401 without the files.

## Hexen II

A program for Hexen II or its mission pack Portal of Praevus says so in its header, and the server then plays by that game's rules, as [Hammer of Thyrion](https://github.com/sezero/uhexen2) keeps them.

- **Classes.** `playerclass 3` before a new game chooses the necromancer. The numbers go from 1, the paladin, to 5, the mission pack's demoness. `Server.class_for` says which one a player on another machine has.
- **Hubs.** Players go back and forth in a group of levels, and each stays as they left it, until the program says that the group is done. A saved game has all of the hub's levels.
- **Ways to move.** Things can go along with another, get pushed or swim, players can fly, crouch or be hasted, and each thing has a gravity and a friction of its own.
- **What it shows.** `seen.HexenEvent` has its effects, lightning, plaques, tints and music. `view.status.hexen` has the mana, artifacts, rings and puzzle pieces.

Scripts played the four levels of the demo from November 1997 with each of its four classes, to the end. The 17 levels of the mission pack ran for 30 seconds each with every monster awake, without a fault, with its own program and with that of the unofficial patch 1.15. Then scripts tried those and the 42 levels of the whole game with every class: all weapons and artifacts, all 92 ways out, and saving and loading. A player who stood before each kind of monster lost health to all of them but the rats, which don't bite, and two that wait for something to wake them: the snake, and Eidolon's helpers. Nobody has played them through.

We ran those 57 levels on Hammer of Thyrion's server too, and on this one with the original's way to trace a line, as [for Quake](#held-against-ids-own-server). Both had the same random numbers and a player who made the same moves. After each of 400 frames, or until the level ended, we compared every field of every entity, bit for bit. In each of seven runs, with other moves and classes, 43 to 49 levels were exact. In the others no number was off by more than a ten-thousandth of its size, but for two levels: on `ravdm5` what rides on a pusher stays on the ground here, and on `meso5` rounding gave an entity another number.

For that we made its server round, count and number things as this one does, and do these things like this one too:

- Levels with more than 32,767 clip nodes are read right. In the original, golems fall through the floor there.
- A door that turns somebody does that once, and not again with each try to push them out of its way.
- A monster that takes a step is where it went for everybody at once. The original forgets that when a program asks for the step with `movestep`.
- Only walls hold what isn't solid itself.
- In the main game a fire imp comes up or down to you. Hammer of Thyrion takes a flag of the program's for one of the mission pack's, and leaves the imp at its height.

These differ as well:

- Who is caught in a corner gets out, as in Quake here.
- What hovers does so at the same speed however long a frame is.
- When a monster looks along a line, that's a line. In the original it's as thick as the monster. FTEQW has mended that too.
- `restart` typed by hand does what the game does when a player dies: the level and what they have are as when they came.
- An effect that fades by itself isn't saved.
- Players on other machines join over QuakeWorld's protocol: see [netserver](../netserver/README.md#hexen-ii). The original's own protocols aren't here.

## Levels of Quake II and Half-Life

These load too, for a program that knows their entities, such as [wander](../engine/wander/README.md). The games' own programs aren't in QuakeC, and don't run here.

- `infokey(world, "*bspversion")` is `38` for Quake II and `30` for Half-Life, as in FTEQW.
- Half-Life's levels have trees for boxes of three sizes: 32 wide and 72 high, 64 and 64, and 32 and 36 for a player who crouches. In Quake II's, a box of any size fits.
- What fills a place has Quake's numbers, with those for ladders and currents that Half-Life added.
- What a level says about an entity is also in the global `__fullspawndata` as the entity starts, as in FTEQW. Half-Life has keys there that are no fields.

## Saved games

A save is version 5 of Quake's own format, the `.sav` that other engines write too. That isn't enough to go on exactly, so the rest follows after the last entity, in a `/* */` comment like the one that FTEQW writes. [saves/extras.blood](saves/extras.blood) lists what's in it.

| Engine | Our saves in it | |
|---|---|---|
| FTEQW | Loads them, plays on and saves them again | Tried |
| QuakeSpasm, Quakespasm-Spiked, Ironwail | Should load them | From their sources |
| id's original | Should stop with an error at the comment, as it would at that of FTEQW's saves | From its source |
| The re-release | Not known. It writes version 6 | Not tried |

- **Other engines' saves load here.** We tried two of FTEQW's. They don't have everything, so the game goes on nearly as it was. Version 6 is read as Ironwail reads it, but we had no such file to try. FTEQW saves a game with several players as a folder, which isn't read.
- **A save isn't trusted.** A damaged one is a `SaveError` with the number of a line. What the program has no place for comes back from `restore` as a list.
- **A large level takes a moment**: 41 ms on an M4 Pro for the 4,600 entities of Arcane Dimensions' `ad_sepulcher`. `state.start_save` spreads the writing over some frames, and then the longest wait is 7 ms.
