# qcclient

Runs the program that a game has for a player's own machine, its `csprogs.dat`, and the one for its menu, `menu.dat`. Most mods draw their status bar and the end of a level with one: Arcane Dimensions, Alkaline and Copper do. Some draw all that the player sees, such as a view from above. What it draws is a list of views of the level, and a page that lies over them. `paint` makes pixels of the page for a screen of any size, and [render](../render/README.md) draws the views. [play](../play/session/program.blood) starts and feeds a program, and [bqwindow](../../apps/bqwindow/README.md#the-status-bar) shows it.

```text
let client = qcclient.Client.start(program, folders, qcclient.Setting { map: "e1m1", seats: 1, engine: "mine" }, moment, mut game)?
client.draw(moment, qcclient.Wish { size: qcclient.spot(640.0, 400.0) }, mut game)?       // in every picture
let overlay = client.page.paint(client.gallery, 2.0)                                       // when the marks are others than before
```

A `Moment` is all that the program can know of the game: the player's health and ammunition, the counts of the level, everyone's frags, and the stats that the game's own program sends it with `clientstat`. `game` is the server that has the settings, since a program reads and changes the player's. If the game runs on another machine, `Setting.rules` has what its server says about itself, and `client.hear_rules` tells of changes. Then `deathmatch`, `coop`, `teamplay`, `skill` and other rules read as they are there.

A program that draws the view gets the level too, in `Setting.level`. Then `client.shots` has its views after each `draw`, with the things, lamps and eye of each. `client.hear_news` gives it what the game's things say about themselves, and `client.takes_key` and `client.change_input` let it have its say before the game does. A `Menu` is a client whose program is a menu, with the same page. It hears of keys and the mouse as long as it's open, and [play](../play/menu/game_menu.blood) says when that is.

What a program wants from others waits in `client.pleas`, `client.sound_changes`, `client.notices` and `client.host` until somebody takes it.

| File | |
|---|---|
| [client.blood](client.blood) | Starts a program, and calls what it has |
| [moment.blood](moment.blood) | What it's told, and what it can ask |
| [hearing.blood](hearing.blood) | The commands, texts and hits that it hears of first, and can keep to itself |
| [reading.blood](reading.blood) | What the game's things say about themselves, and messages |
| [keys.blood](keys.blood) | The keys, the mouse, and what the player does next |
| [asking.blood](asking.blood) | What it asks of the game's own program, and of the speakers |
| [living.blood](living.blood) | Its own things, as they move and think |
| [stranger.blood](stranger.blood) | A program that a server chose, and its limits |
| [views.blood](views.blood), [scene.blood](scene.blood) | Its views of the level, and where a place is on the page |
| [shapes.blood](shapes.blood) | What it makes itself, corner by corner, and pictures on walls |
| [drawing.blood](drawing.blood) | The builtins that draw |
| [menu.blood](menu.blood) | The menu that a game has of its own |
| [page.blood](page.blood) | What it has drawn |
| [gallery.blood](gallery.blood) | The game's pictures and letters, in Quake's own form or as PNG, TGA or JPEG |
| [paint.blood](paint.blood) | A page as pixels |

A program has a [server](../qcserver/README.md) of its own around it. So everything that does sums, texts, files and settings works as in the game's own program. If it draws views, that server has the level as well, and the program's own things move, think and bump into walls there. Otherwise what asks for a level is refused.

## What it can't do

When a program fails, or runs for more than 20 million statements in one call, the call says why, and whoever called shows a view and a bar of their own instead. It writes files only into the folder `data` of what the player keeps, its commands run as the game's and not as the player's, and of each list that it can fill, what goes beyond a bound is dropped. That's the same for every program, whoever made it.

A game on another machine can count on a program too, and its server may give it. Then the player hasn't chosen it, so `Setting.is_strange` holds it to [a stranger's limits](stranger.blood):

| | |
|---|---|
| Settings | It has a copy of them, without passwords and what `Server.hide_setting` names. What it changes there changes nothing for the player |
| Work | 5 million statements in one call. In all, it has 100 million at once, and 30 million more in each second. A builtin counts as several, by what it goes through |
| Memory | 64 MiB for its things, texts, files, and the settings and commands that it makes, 64 KiB for a single text, and 16 million pixels for its pictures |

Of the programs that we have, Arcane Dimensions' takes the most to start, 19 million. The most that one goes on with is 1.1 million a second, with 60 pictures in each, and none held more than half a megabyte after ten seconds. We also wrote 25 that do nothing but one thing all the time, such as looking for an entity among a thousand, sorting a list or drawing long texts. In a small room, with files in memory and on an M4 Pro that was busy with other work too, each was stopped within 1.1 seconds, and all but one within half a second. A builtin that's dearer than we know would take longer, as nobody looks at a clock.

## What works

| | |
|---|---|
| The program has | `CSQC_Init`, `CSQC_WorldLoaded`, `CSQC_UpdateView`, `CSQC_DrawHud`, `CSQC_DrawScores`, `CSQC_InputEvent`, `CSQC_Input_Frame`, `CSQC_ConsoleCommand`, `CSQC_Ent_Update`, `CSQC_Ent_Remove`, `CSQC_Parse_Event`, `CSQC_Parse_StuffCmd`, `CSQC_Parse_Print`, `CSQC_Parse_CenterPrint`, `CSQC_Parse_Damage`, `CSQC_Parse_TempEntity`, `CSQC_Event_Sound` |
| It's told | `time`, `cltime`, `frametime`, `clframetime`, `mapname`, `maxclients`, `deathmatch`, `coop`, `intermission`, `intermission_time`, `total_monsters`, `total_secrets`, `player_localentnum`, `player_localnum`, and the title of the level in `world.message` |
| It can ask | [`getstatf` and its relatives, and about players](../qcvm/table/clients.blood). `sendevent` asks the game's own program |
| It can draw | [Pictures, letters, lines and boxes](../qcvm/table/drawing.blood), turned, cut out or cut off, and text in lines that fit a box. A picture can be a frame of a sprite, or the program's own, from its memory or the bytes of a file |
| It can show | [Views of the level](../qcvm/table/views.blood), any number of them, with the game's things, its own, and lamps. A lamp can stay until the program changes it, and a thing can have light of its own |
| It can make | [Shapes, lines and ribbons](../qcvm/table/shapes.blood) in the level or on the page, and pictures on the level's walls |
| It can move | [The bones](../qcvm/table/skeletons.blood) of its things, if their models have any |
| It can change | Its own sounds while they play, with `soundupdate` and `stopsound`. `getsoundtime` says how far they are |

If a program has `CSQC_UpdateView`, that draws all that shows, and nobody calls its `CSQC_DrawHud`. That's as in FTEQW. Ironwail only knows the other two, so Arcane Dimensions, which has all three, draws its bar in another way there.

A `menu.dat` has `m_init`, `m_shutdown`, `m_toggle`, `m_draw`, `m_keydown`, `m_keyup`, `Menu_InputEvent` and `m_consolecommand`. It can ask about [the window, the game and the other games](../qcvm/table/menu.blood), and about keys and settings. It can't ask for servers to join, open a web page or load a font of its own. Our own menu has a page for the servers.

We tried Arcane Dimensions, Alkaline, Copper, Top-Down Quake and the example `csqctest` that comes with FTEQW, and the menus of Nuclide and of FTEQW's base game.

## Speed

A program that draws the whole view took between 0.04 and 0.6 ms for a picture, with 200 pictures each of Arcane Dimensions, `csqctest` and Top-Down Quake. That was on an M4 Pro that had much else to do. The level itself takes far longer, and is drawn on all cores.

On an M4 Pro, in a window of 2880 by 1800 pixels, the bar of Arcane Dimensions takes 0.02 ms to run. Painting it takes 0.2 ms, and that of Alkaline 0.25 ms, only when something on it changes. That's because all on them lies on whole units, so each unit is painted once and then made larger. If it doesn't, all 830,000 pixels of Alkaline's are painted by themselves, which takes 4.5 ms. That's little enough for one core.

## Differences

- **A picture that is larger stays sharp, and one that is smaller gets smooth.** Each pixel takes as much of each texel as it covers. In Ironwail and FTEQW that depends on settings for textures.
- **What's upright begins and ends between two pixels.** So letters are as sharp in a window of an odd size, and there's no gap between two pictures that touch.
- **Light that a program adds covers a little of what's behind it**, since nobody knows here what that will be. Over other things on the page it adds as elsewhere.
- **Lines and ribbons turn to the eye that the view has in the end**, wherever it was when the program made them. A ribbon is as wide from every side, and in FTEQW it gets thin for who looks along it.
- **A shape shows from its front**, unless its flags ask for both sides. In FTEQW a script of the game's for the picture can ask for that too. Such scripts aren't read here.
- **A shape whose picture is missing doesn't show.** FTEQW shows a pattern in its place.
- **A thing with light of its own is as bright from all sides.** FTEQW's `addentity_lighting` also takes a direction for it.
- **`r_uploadimage` takes red, green, blue and alpha, or a file.** FTEQW knows more forms, for the graphics card. A program's own pictures have room for 256 MiB.
- **Doors and lifts get no pictures on them**, only the level itself does, as in FTEQW. But a picture ends in the middle of nowhere here if its wall does, and leaves water and sky alone.
- **A line break begins a new line at the left edge of the text.** FTEQW goes on at the same distance from it.
- **`CSQC_Parse_Print` always hears of level 2**, as Quake's servers don't tell how important a text is.
- **The end of a level has no bar**, as in Ironwail, and the text of a story is the engine's.
- **The page lies over all of the views.** In FTEQW a picture that is drawn between two views is between them. What a later view would hide is left out here, so only one that shows on its edge looks different.
- **Escape always opens the menu**, so no program can keep a player in. FTEQW asks the program first.
- **A program that fails is off until the next level**, and the game goes on with its own view. FTEQW ends the game.
- **Escape always leads out of a game's menu too.** The program hears of the first one, since it may have a page to go back to. The second in a row closes the menu, and so does the first if the program never says by itself when it's open. In FTEQW a menu without a way out keeps the player.
- **A menu only draws while it's open**, and nobody calls its `m_drawloading`.
- **In a joined game, `cvar("teamplay")` is the server's**, and so are the other rules of a game. In FTEQW it's the player's own setting, for games of theirs, and a program has to ask with `serverkey`.
- **The page of a menu has at least 640 by 480 units**, and each is a whole number of pixels where there's room. In FTEQW that's up to the player's settings, and a menu for a larger page hangs over the edge.
- **What a program's own things touch** calls functions that have the builtins of the game's side only, so they can't draw or read messages.
- **A terminal runs no such program**, because its page is made of pixels. The game then sends its texts as to any player.
