# qcclient

Runs the program that a game has for a player's own machine, its `csprogs.dat`, and the one for its menu, `menu.dat`. Most mods draw their status bar and the end of a level with one, and some draw all that the player sees, such as a view from above. [play](../play/session/program.blood) starts and feeds a program, and [bqwindow](../../apps/bqwindow/README.md#the-status-bar) shows it.

```text
let client = qcclient.Client.start(program, folders, qcclient.Setting { map: "e1m1", seats: 1, engine: "mine" }, moment, mut game)?
client.draw(moment, qcclient.Wish { size: qcclient.spot(640.0, 400.0) }, mut game)?       // in every picture
let overlay = client.page.paint(client.gallery, 2.0)                                       // when the marks are others than before
```

What a program draws is a list of views of the level, `client.shots`, and a page that lies over them. [render](../render/README.md) draws the views, and `paint` makes pixels of the page for a screen of any size.

- **A `Moment` is all that the program can know of the game:** the player's health and ammunition, the counts of the level, everyone's frags, and the stats that the game's own program sends with `clientstat`.
- **`game` is the server that has the settings**, since a program reads and changes the player's. If the game runs on another machine, `Setting.rules` has what its server says about itself, such as `deathmatch` and `skill`, and `client.hear_rules` tells of changes.
- **A program that draws the view needs the level** in `Setting.level`. Without it, what asks for a level is refused.
- **`client.hear_news`** gives the program what the game's things say about themselves. `client.takes_key` and `client.change_input` let it have its say before the game does.
- **A `Menu` is a client whose program is a menu**, with the same page. It hears of keys and the mouse as long as it's open.
- **What a program wants from others** waits in `client.pleas`, `client.sound_changes`, `client.notices` and `client.host` until the caller takes it.
- **A program has a [server](../qcserver/README.md) of its own around it**, so sums, texts, files and settings work as in the game's program, and its own things move, think and bump into walls there.

## What it can't do

A program fails if it breaks a rule or runs for more than 20 million statements in one call. The call says why, and the caller shows a view and a bar of its own instead. A program writes files only into the folder `data` of what the player keeps, its commands run as the game's and not as the player's, and each list that it can fill has a bound.

A server on another machine may give a program. The player hasn't chosen that one, so `Setting.is_strange` holds it to [a stranger's limits](stranger.blood):

| | |
|---|---|
| Settings | It has a copy of them, without passwords and what `Server.hide_setting` names. What it changes there changes nothing for the player |
| Work | 5 million statements in one call. In all, it has 100 million at once, and 30 million more in each second. A builtin counts as several, by what it goes through |
| Memory | 64 MiB for its things, texts, files, and the settings and commands that it makes, 64 KiB for a single text, and 16 million pixels for its pictures |

Of the programs of the mods that we have, Arcane Dimensions' takes the most to start, 19 million statements, and none goes on with more than 1.1 million a second.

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

If a program has `CSQC_UpdateView`, that draws all that shows, and its `CSQC_DrawHud` isn't called, as in FTEQW. Ironwail only knows `CSQC_DrawHud` and `CSQC_DrawScores`, so Arcane Dimensions, which has all three, draws its bar in another way there.

A `menu.dat` has `m_init`, `m_shutdown`, `m_toggle`, `m_draw`, `m_keydown`, `m_keyup`, `Menu_InputEvent` and `m_consolecommand`. It can ask about [the window, the game and the other games](../qcvm/table/menu.blood), and about keys and settings. It can't ask for servers to join, open a web page or load a font of its own.

Arcane Dimensions, Alkaline, Copper, Top-Down Quake and FTEQW's example `csqctest` have been tried, and the menus of Nuclide and of FTEQW's base game.

On an M4 Pro, running a program takes less than 1 ms for a picture. Painting a bar takes some 0.2 ms, or 4.5 ms if it doesn't lie on whole units, and only when something on it changes.

## Differences

What programs may do:

- **A program that fails is off until the next level**, and the game goes on with its own view. FTEQW ends the game.
- **Escape always opens the menu**, so no program can keep a player in. FTEQW asks the program first.
- **Escape always leads out of a game's menu too.** The program hears of the first one, since it may have a page to go back to. The second in a row closes the menu, and so does the first if the program never says when it's open.
- **A menu only draws while it's open**, and its `m_drawloading` isn't called.
- **In a joined game, `cvar("teamplay")` is the server's**, and so are the other rules of a game. In FTEQW it's the player's own setting, and a program has to ask with `serverkey`.
- **`CSQC_Parse_Print` always hears of level 2**, as Quake's servers don't tell how important a text is.
- **What a program's own things touch** calls functions that have the builtins of the game's side only, so they can't draw or read messages.
- **A terminal runs no such program**, because its page is made of pixels.

What the page looks like:

- **A picture that is larger stays sharp, and one that is smaller gets smooth.** In Ironwail and FTEQW that depends on settings for textures.
- **Edges lie between two pixels**, so letters are sharp in a window of an odd size, and pictures that touch have no gap.
- **Light that a program adds covers a little of the view behind it.** Over other things on the page it adds as elsewhere.
- **The page lies over all of the views.** In FTEQW a picture that is drawn between two views is between them. What a later view would hide is left out here.
- **A line break begins a new line at the left edge of the text.** FTEQW goes on at the same distance from it.
- **The page of a menu has at least 640 x 480 units.** In FTEQW that's up to the player's settings, and a menu for a larger page hangs over the edge.
- **The end of a level has no bar**, as in Ironwail, and the text of a story is the engine's.

What the views look like:

- **Lines and ribbons turn to the eye that the view has in the end**, and a ribbon is as wide from every side. In FTEQW it gets thin when seen along its length.
- **A shape shows from its front**, unless its flags ask for both sides. Scripts for a picture, which can ask for that in FTEQW, aren't read.
- **A shape whose picture is missing doesn't show.** FTEQW shows a pattern in its place.
- **A thing with light of its own is as bright from all sides.** FTEQW's `addentity_lighting` also takes a direction for it.
- **`r_uploadimage` takes red, green, blue and alpha, or a file.** FTEQW knows more forms. A program's own pictures have room for 256 MiB.
- **Pictures on walls end where their wall does**, and leave water and sky alone. Doors and lifts get none, as in FTEQW.
