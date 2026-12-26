# qcserver

The rules of Quake around [qcvm](../qcvm/README.md), as a library: levels, monsters, physics, doors, weapons and players. It draws nothing, plays no sound and opens no file. Its host gives it levels and what players do, and gets back what they see, as values, and what happens, as events.

[bqwindow](../../apps/bqwindow/README.md) plays it in a window, [bqclient](../../apps/bqclient/README.md) in a terminal, and [bqserver](../../apps/bqserver/README.md) runs id Software's levels without a screen. It opens no connections: [serve](../serve/README.md) does that for players on other machines. The rerelease's texts leave it as the program sends them, for the host to put into words.

## Using it

```text
let server = qcserver.Server.new(progs.Program.from_bytes(program)?)
let player = server.join("ranger", 0)?
let _ = server.enter_level("e1m1", qcserver.Level.from_bytes(bsp)?)?
loop {
    server.set_input(player, qcserver.Input { forward: 400.0 })?
    let failures = server.frame(qcserver.FRAME)?
    for event in server.take_events() { .. }    // sounds, text, explosions, damage
    let view = server.view(player)?             // where everything is, health, ammunition
    server.end_flashes()
    if server.request is .Some(request) { .. }  // load that level, and call `enter_level` again
}
```

`server.lasting_events()` has the light styles, torches and ambient sounds that the level has sent, for a host that comes later. `server.model_names()` and `server.sound_names()` say what models and sounds the level uses, for one that shows and plays them, and `server.ambience_at(place)` how loud water and the sky are there.

A player's machine can run a program of its own, as [qcclient](../qcclient/README.md) does. After `server.set_program(player, true)`, things with a `SendEntity` are no longer in the view. `server.news(player)` has what each of them says about itself, once whenever that has changed. If a packet with some of it gets lost, `server.tell_again` has it come once more. `server.hear_plea(player, plea)` runs the function `CSEv_NAME_TYPES` that such a program asks for with `sendevent`. A message that starts with `SVC_CGAMEPACKET` comes as an `Event.Message`.

Somebody can also watch without being in the game: `server.view_from(place)` is what there is to see from there, and `server.view_through(player)` what that player sees.

For a level whose game runs on another machine, `server.visit_level` has it know all this without running anything, and `server.relay(event)` takes what the other machine says happened.

`server.state()` is all of a running level as plain data, and `restore` goes on from it, also with a program that was changed since. In the same one, the game goes on exactly as it would have. `state.to_save(program, "the Slipgate Complex")` turns it into a saved game, and `State.from_save(text, program)` turns that back: see [below](#saved-games).

Boxes of ammunition and health are levels of their own, in files like `maps/b_shell0.bsp`. Before `enter_level`, `server.missing_models(level)` says which of those it could use, and `add_brush_file` gives it one.

The caller provides a `qcvm.Console` for what programs print. [engine](../engine/README.md) finds the files and keeps such a loop going from level to level. [play/session/session.blood](../play/session/session.blood) is a small host around that.

`server.command("sv_gravity 100; map e1m2")` runs commands of [console](../console/README.md), as a player types them. It knows settings, aliases, the commands for levels and chat, and those to try things out: `god`, `notarget`, `noclip`, `fly`, `give` and `setpos`, with `viewpos` to say where the player is and `edict 7` to see what an entity has. `serverinfo NAME VALUE` is for what a program reads with `serverkey`, and `localinfo NAME VALUE` for what only `infokey(world, NAME)` finds. All the rest come back as events, for the host. A program gives commands with `localcmd`, which run at the end of the frame.

There is room for one player, or up to 16 after `server.command("maxplayers 16")`. Before the first level that counts at once, and later from the next level on. In Hexen II it waits until there's no level that the players can come back to, as the things in those lie right after the players.

## Differences from FTEQW that can matter

The game plays as in [FTEQW](https://github.com/fte-team/fteqw), in single player and with its default settings. To check that, we patched FTEQW's dedicated server to print 50 fields of every entity after each frame, and ran id's 32 single-player levels in both: for 100 seconds without a player, and with one who follows a script until it or the level ends, which is 9 to 99 seconds. All the numbers agreed to within 0.01, and the rest was the same.

These are the differences:

- `random()` has a fixed seed, so runs repeat exactly.
- A fault in one entity's code is recorded and the level goes on. FTEQW ends the game.
- `checkextension` only admits to what works. A game's code for the player's side, its `csprogs.dat`, runs in [qcclient](../qcclient/README.md).
- `sv_antilag 3` is the same as 2. In FTEQW a shot then also starts where the player was before a push that they haven't seen yet. [serve](../serve/README.md#shots-at-what-the-shooter-saw) says what 1 and 2 do.
- There is room for 16 players at most, and exactly as many as `maxplayers` says.
- The `pause` command goes to the host.
- Quad damage and the pentagram glow blue and red in every game. FTEQW leaves the one yellow glow that the rerelease's Capture the Flag has for both.
- `sound` takes FTEQW's speed, flags and time too, and `pointsound` the speed. A time counts to the thousandth of a second, where FTEQW drops what's after the point. A sound can be 16 times as fast, and in FTEQW 2.55.
- A level is refused if a node of its trees comes before its parent, since such a tree could go round in circles. Compilers number the parents first.
- A game can't be saved once its level is over, as in id's engine. FTEQW saves it, though a note in its source says that it probably shouldn't.
- An alias that a program made runs as the program's own command, whoever types it. In FTEQW that depends on how it was made.
- `edicts` has a line for each entity, and `edict NUMBER` all that one has in its fields. In Quake `edicts` prints all of all.
- `profile` counts statements, as in Quake, but only from when it's first said. FTEQW calls it `profile_ssqc`, and measures the time.
- `give a` gives the second mission pack its own armours. In Quake and Ironwail that would be its new nailguns. After `give`, the game itself says how much the weapon in hand has.
- `ex_walkpathtogoal`, which programs for the rerelease can ask for, finds a way: see [below](#monsters-that-know-the-way). FTEQW always says that there's none.
- In messages that a program writes itself, places reach 4096 units from the middle, as in Quake. FTEQW goes further on a level that is larger.

What FTEQW and DarkPlaces let programs ask for besides works as there, but for these:

- **Points and corners of a surface are where its door is now**, as in DarkPlaces. In FTEQW they are where the level's file has them.
- **The nearest point of a surface is exact.** FTEQW steps away from the surface where it should step onto it, so the point lies twice as far off.
- **`soundlength` works without speakers.** FTEQW's server says 0 for all of them.
- **`getlight` knows the light also without a screen.** FTEQW's dedicated server says the same grey everywhere.
- **Whatever hangs on something that is pitched and turned stays in its place there.** FTEQW and DarkPlaces do the two turns in the wrong order.
- **`rotatevectorsbytag` turns the program's directions as the bone has turned**, as the QuakeC does that `csqctest` has in its place. FTEQW turns them the other way round.
- **Bones go from any skeleton to any other**, whichever way each has them. FTEQW's `skel_copybones` leaves one of the two ways out.
- **A new skeleton is in the first pose** until the program says otherwise, and the number of a deleted one can come again at once. There can be 1024 of them.
- **A frame goes over into one other.** FTEQW has a third and a fourth, and Half-Life's controllers. `skel_build_ptr` does take four. Bones that fall by themselves, with `skel_ragupdate`, aren't there.
- **Rain and snow fall to the bottom of their box**, and no further.
- **The bursts that only those engines have are Quake's own particles**, in the colours that come closest. Those of quad damage look like the others.
- **A question to a player keeps them where they are.** The rerelease's Capture the Flag asks which team to join, with `ex_prompt`. The controls to walk go through the answers, and the one to step to the right takes one, as in FTEQW, but nobody would guess that. So each answer shows with a number, and the digit takes it. The mouse's wheel goes through them too, and firing or jumping takes one. All of them show, and not just three. It's the same for players elsewhere, whatever they play with.
- **A program that moves players itself, with `SV_PlayerPhysics`, always does so.** FTEQW has a setting against it. `SV_RunClientCommand` runs once in a frame, and not once for every packet.
- **A program doesn't hear the addresses of players**, and `logfrag` keeps no log.
- **Players on other machines don't see what a program puts into somebody's hand**, nor light alone, rain and snow. Quake's protocol has no way to say so.

## Monsters that know the way

`movetogoal` steps straight towards the enemy, and tries around when a wall is there. The rerelease has files with the ways through its levels, and its programs can have a monster walk by them, with `ex_walkpathtogoal(dist, place)`. [nav](../nav/README.md) reads them, and [physics/paths.blood](physics/paths.blood) does the walking. The answer is what id's Quake II has for it: 4 while the monster is on its way, 1 or 2 when it's there or as near as the ways go, 3 when something holds it up, and 0 when there's no way. After all but 4 a program goes on with `movetogoal`, so a level without such a file plays as ever.

- **A monster only walks.** It takes no way with a jump, a ledge, a lift or a teleporter, and wades but doesn't swim. What a door or a moving floor closes at times is tried when somebody asks.
- **It gives up for five seconds** when it comes no nearer for three, since others may stand in the way.
- **A saved game doesn't have who was where on the way.** Each finds it again at once.

The rerelease's own programs hardly use it. In `mg1` and `mg3` only a horde does, and the monsters that a horde sends lack the `allowPathFind` that it takes. Id's game leaves it out unless it's compiled with `USE_ADVANCED_PATHING`. To try it, we compiled that, put a player at three places in each of 14 levels without their doors, teleporters and exits, and sent all the monsters there that had a way. In 90 seconds 480 of 1193 came near or saw the player close by, and 215 without the files.

## Hexen II

A program for Hexen II or its mission pack Portal of Praevus says so in its header, and the server then plays by that game's rules. They follow the engine that Raven released, as [Hammer of Thyrion](https://github.com/sezero/uhexen2) keeps it, and live in `hexen/`:

- **Classes.** `playerclass 3` before a new game chooses the necromancer, and the numbers go from 1, the paladin, to 5, the mission pack's demoness. What's in a level depends on the class. Each player has their own: `Server.class_for` says which from what the player's machine sent.
- **Hubs.** Players go back and forth in a group of levels, and each stays as they left it, until the program says that the group is done. They take all that they have along. A saved game has all of the hub's levels.
- **Ways to move.** Things that go along with another, pass through monsters, get pushed or swim; players who fly, crouch, are hasted or look through another's eyes; monsters that hunt; gravity and friction for each thing.
- **What it shows.** Events have an enum of their own, `HexenEvent`: its effects, streams of lightning, plaques, tints and music. `view.status.hexen` has the mana, artifacts, rings and puzzle pieces, and `thing.looks` how big and how bright a thing is.

[engine](../engine/README.md) brings what else it needs: the texts, the sizes of the models, and the program that a level names. We ran the four levels of the demo from November 1997 with each of its four classes, by scripts that fight, change levels, save, load and die. One jumps from puzzle to puzzle and solves them, from the first level to the end. We don't have the whole game or the mission pack, so those are untried.

What differs from the original:

- What hovers does so at the same speed however long a frame is. In the original it depends on that.
- When a monster looks along a line, that's a line. In the original the world stops it as if it were as thick as the monster. FTEQW has mended that too.
- `restart` typed by hand does what the game does when a player dies: the level is again as it was when they came, and so is what they have. In the original it keeps their things and starts the level afresh.
- An effect that fades by itself isn't saved.
- Three flags that no program of Raven's uses aren't there: `FL_HUNTFACE`, `FL_NOZ` and `FL_SET_TRACE`.
- Players on other machines join over QuakeWorld's protocol: see [serve](../serve/README.md#hexen-ii). The original has protocols of its own for that, which aren't here.

## Levels of Quake II and Half-Life

These levels load too, for a program that knows their entities, such as [wander](../wander/README.md). `infokey(world, "*bspversion")` is `38` or `30` there, as in FTEQW.

- **Half-Life's** have trees for boxes of three sizes: 32 wide and 72 high, 64 and 64, and 32 and 36 for a player who crouches.
- **Quake II's** have solid pieces in place of those trees, so a box of any size fits. `traceline`, `tracebox`, walking and doors use them in the same way: [trace.blood](world/trace.blood) asks either. What can be seen goes by clusters.
- **What fills a place** has Quake's numbers, with those for ladders and currents that Half-Life added. A program sees both games alike.
- **What a level says about an entity** is also in the global `__fullspawndata` as the entity starts, for a program that has it. Half-Life's lists of what happens when have the names of things as their keys, and those are no fields. FTEQW has it too.

A test walks boxes through the same room in both forms, and they stop in the same places. We went through the levels of the two games' free demos, three of Quake II and ten of Half-Life.

The games' own programs aren't in QuakeC, and don't run here.

## Saved games

A save is version 5 of Quake's own format, the `.sav` that other engines write too. It has the skill, the level, the light styles, the program's globals and the entities. That isn't enough to go on exactly, so the rest follows after the last entity, in a `/* */` comment like the one that FTEQW writes. [saves/extras.blood](saves/extras.blood) lists what's in it.

To check that, we ran the levels of id's game, its two mission packs, the rerelease's games and LibreQuake for 8 to 30 seconds, alone and with a player, and `bqserver compare --reload 0.5` saved and loaded one of the two games every half second. No level played differently.

| Engine | Our saves in it | |
|---|---|---|
| FTEQW | Loads them, plays on and saves them again | Tried, with two saves on the rerelease's e1m1 |
| QuakeSpasm, Ironwail | Should load them, and pass over the comment | From their sources |
| The rerelease | Not known | It writes version 6 itself, and we couldn't try it |
| Quakespasm-Spiked | Should load them, with FTEQW's lines from the comment | From its source |
| id's original | Should stop with an error at the comment, as it would at that of FTEQW's saves | From its source |

The other way round, two saves that FTEQW made load here and play on. A save from another engine doesn't have everything, so the game goes on nearly as it was. Version 6, which the rerelease writes, is read as Ironwail's source has it: version 5 with the game's name on the second line. We had no such file to try.

- Saving takes about 1.4 ms on e1m1 and 50 ms on `ad_sepulcher` of Arcane Dimensions, which has the most entities of the levels that we have, over 4000, and makes a save of 2.7 MB. The disk takes 1 ms more. `state.start_save` spreads the writing over some frames, and then the longest hold-up is the 8 ms for `server.state()`. Loading takes about as long as starting the level.
- A save isn't trusted. A damaged one is a `SaveError` with the number of a line, and what the program has no place for comes back from `restore` as a list.
- FTEQW saves a game with several players as a folder of files, which isn't read here.

## The files

| Folder | What's in it |
|---|---|
| [server.blood](server.blood) | The server, and which part of it answers each builtin |
| `world/` | The level: its shape, with trees for boxes of four sizes or Hexen II's six, or Quake II's solid pieces, the entities it starts with, and who is where in it |
| `physics/` | How things move, and the steps of players whose machines take them first |
| `game/` | Starting levels, running frames, players |
| `view/` | What a player sees |
| `messages/` | The bytes that programs write to players, turned into events and back |
| `hexen/` | What only Hexen II has |
| `saves/` | The state of a level, to go on from later, and saved games |
| `builtins/` | What programs ask of a level |
| `testing/` | What the tests share |
