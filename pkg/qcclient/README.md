# qcclient

Runs a mod's program for the player's own machine, `csprogs.dat`, and the one for its menu, `menu.dat`. Many mods draw their status bar and the end of a level with the first, and some draw all that the player sees. [play](../play/session/program.blood) starts and feeds a program, and [bqplay](../../docs/playing/picture.md#a-mods-own-bar-and-view) shows it.

```text
let client = qcclient.Client.start(program, folders, qcclient.StartOptions { map: "e1m1", seats: 1, engine: "mine" }, moment.clone(), mut game)?
client.draw(moment, qcclient.DrawOptions { size: qcclient.spot(640.0, 400.0) }, mut game)?       // in every picture
let overlay = client.page.paint(client.gallery, 2.0)                                       // when the marks are others than before
```

A program draws a list of views of the level, `client.views`, and a page that lies over them. [render](../render/README.md) draws the views, and `paint` makes pixels of the page for a screen of any size.

- **A `Moment` is all that the program can know of the game:** the player's health and ammunition, the counts of the level, everyone's frags, and the stats that the game's own program sends with `clientstat`.
- **`game` is the server that has the settings**, since a program reads and changes the player's. If the game runs on another machine, `StartOptions.rules` has what its server says about itself, such as `deathmatch` and `skill`, and `client.receive_rules` tells of changes.
- **A program that draws the view needs the level** in `StartOptions.level`. Without it, what asks for a level is refused.
- **`client.receive_news`** gives the program what the game's things say about themselves. `client.takes_key` and `client.change_input` let it have its say before the game does.
- **`client.page.writings`** says what can be read on the last page, and where.
- **A `Menu` is a client whose program is a menu**, with the same page. It hears of keys and the mouse as long as it's open.
- **`client.adopt(program, mut game)`** goes on with a program that was changed. [qcserver](../qcserver/README.md#another-program-while-it-runs) says what goes along. One from a server can't be changed.
- **What a program wants from others** waits in `client.client_events`, `client.sound_changes`, `client.notices` and `client.host` until the caller takes it.
- **A program that wants the games of others** says so with `client.wants_hosts()`. The caller looks for them, calls `client.expect_hosts()` as it starts, and hands over what it finds with `client.hear_of_hosts(hosts, is_over)`. Masks, the order and the keys of the list are the program's side. [play](../play/together/guests.blood) does this with the search of [lobby](../lobby/README.md).
- **A program has a [server](../qcserver/README.md) of its own around it**, so sums, texts, files and settings work as in the game's program, and its own things move, think and bump into walls there.

## What it can't do

A program fails if it breaks a rule or runs for more than 20 million statements in one call. The call says why, and the caller shows a view and a bar of its own instead. A program writes files only into the folder `data` of what the player keeps, its commands run as the game's and not as the player's, and each list that it can fill has a bound.

A program that came from a server is held to [a stranger's limits](stranger.blood), with `StartOptions.is_strange`:

| | |
|---|---|
| Settings | It has a copy of them, without passwords and what `Server.hide_setting` names. What it changes there changes nothing for the player |
| What the player says | It reads it with `getlocaluserinfo`, and can't change it with `setlocaluserinfo` |
| Keys | A key bound to a command with a password in it says nothing about it |
| Work | 5 million statements in one call. In all, it has 100 million at once, and 30 million more in each second. A builtin counts as several, by what it goes through |
| Memory | 64 MiB for its things, what they wear, its texts, files, and the settings and commands that it makes, 64 KiB for a single text, and 16 million pixels for its pictures. Smaller copies, for where they're drawn small, take a third more. Besides, 1,048,576 bones for its things in all views of one picture, 96 MiB of them, and 1,024 skeletons of up to 1,024 bones, 136 MiB or more if their names are long |

## What works

| | |
|---|---|
| The program has | `CSQC_Init`, `CSQC_WorldLoaded`, `CSQC_UpdateView`, `CSQC_DrawHud`, `CSQC_DrawScores`, `CSQC_InputEvent`, `CSQC_Input_Frame`, `CSQC_ConsoleCommand`, `CSQC_Ent_Update`, `CSQC_Ent_Remove`, `CSQC_Parse_Event`, `CSQC_Parse_StuffCmd`, `CSQC_Parse_Print`, `CSQC_Parse_CenterPrint`, `CSQC_Parse_Damage`, `CSQC_Parse_TempEntity`, `CSQC_Event_Sound` |
| It's told | `time`, `cltime`, `frametime`, `clframetime`, `mapname`, `maxclients`, `deathmatch`, `coop`, `intermission`, `intermission_time`, `total_monsters`, `total_secrets`, `player_localentnum`, `player_localnum`, and the title of the level in `world.message` |
| It can ask | [`getstatf` and its relatives, and about players](../qcvm/table/clients.blood). `sendevent` asks the game's own program |
| It can draw | [Pictures, letters, lines and boxes](../qcvm/table/drawing.blood), turned, cut out or cut off, and text in lines that fit a box. A picture can be a frame of a sprite, or the program's own, from its memory or the bytes of a file |
| It can show | [Views of the level](../qcvm/table/views.blood), any number of them, with the game's things, its own, and dynamic lights. One of those can stay until the program changes it, and a model can have light of its own, from all around or more of it from one side |
| It can dress | Its things in [pictures, skins and colours](outfits.blood) other than those of their models, with `setcustomskin` or `loadcustomskin`. The lines are those of a `.skin` file, and `qwskin`, `q1upper` and `q1lower`. Up to 128 of them can name pictures |
| It can make | [Shapes, lines and ribbons](../qcvm/table/shapes.blood) in the level or on the page, and pictures on the level's walls |
| It can set off | [Effects of a mod](../scene/README.md#effects-of-a-mod) by their names, at a place, along a way or all over a box |
| It can move | [The bones](../qcvm/table/skeletons.blood) of its things, if their models have any |
| It can change | Its own sounds while they play, with `soundupdate` and `stopsound`. `getsoundtime` says how far they are |

**A weapon that fires with the key**, and not once the server has answered, takes both halves of a mod. The server's half sends the weapon's state with `SendEntity`, as it is after `input_sequence`. The player's half starts from there, and goes through the steps that the server hasn't had: `getinputstate(step)` from `servercommandframe + 1` to `clientcommandframe`. Both call the same function for a step. In QuakeWorld's protocol, which players get from our servers, the news and the step it's about come together. [A test](../play/together/predicted_gun_tests.blood) has all of such a gun. With 150 ms to the server it fires in the picture of the key press, and its ammunition never goes back. The same source did that in FTEQW too.

If a program has `CSQC_UpdateView`, that draws all that shows, and its `CSQC_DrawHud` isn't called, as in FTEQW. Ironwail only knows `CSQC_DrawHud` and `CSQC_DrawScores`, so Arcane Dimensions, which has all three, draws its bar in another way there.

A `menu.dat` has `m_init`, `m_shutdown`, `m_toggle`, `m_draw`, `m_keydown`, `m_keyup`, `Menu_InputEvent` and `m_consolecommand`. It can ask about [the window, the game and the other games](../qcvm/table/menu.blood), about keys and settings, and about [servers to join](hosts.blood). It can't open a web page.

We tried Arcane Dimensions, Alkaline, Copper, Top-Down Quake and FTEQW's example `csqctest`, and the menus of Nuclide and of FTEQW's base game.

## Differences

These are from FTEQW, where Ironwail isn't named.

What programs may do:

- **A program that fails is off until the next level**, and the game goes on with its own view. FTEQW ends the game.
- **Escape held for a second opens our menu**, so no program can keep a player in. Otherwise `CSQC_InputEvent` decides each time, as in FTEQW: the menu opens unless it returns true.
- **A program from a server has no say in Escape.** It opens the menu there at once.
- **Escape always leads out of a game's menu too.** The program hears of the first one, since it may have a page to go back to. The second in a row closes the menu.
- **A menu only draws while it's open**, and its `m_drawloading` isn't called.
- **In a joined game, `cvar("teamplay")` is the server's**, and so are the other rules of a game. In FTEQW it's the player's own setting, and a program has to ask with `serverkey`.
- **A program from a server has no list of servers**, as it could tell that server who plays in your home. FTEQW gives it one.
- **A list of servers has the games at home**, and those of a master only if `cl_master` names one that the player has asked in our menu since the start. FTEQW has public masters. Our own game isn't in the list.
- **`refreshhostcache` starts a search at most every 30 seconds**, and not while the player's own search goes on. The program gets it as soon as it may. With `refreshhostcache(1)`, the list is empty from the start of that search. A server that doesn't answer a search is off the list after it.
- **A server passes the masks if it passes all of them**, and of those with 512 in their number one is enough. FTEQW goes through them in turn, so what comes before one with 512 counts less than what comes after it. There's room for 32 masks and 64 keys of a server's own.
- **What a server says can't end a command.** Its quotes, semicolons and control characters become other characters in the texts of `gethostcachestring`.
- **Some keys of a list say nothing**, as the search doesn't learn them: favourites, categories, bots and watchers are 0. Servers of Quake's own protocol have no rules and no names of players.
- **`CSQC_Parse_Print` always hears of level 2**, as Quake's servers don't tell how important a text is.
- **Places and angles come in full**, a place as a float and an angle in 65,536ths of a circle. FTEQW does the same on most of its servers. On the others, and on servers of bqtools before 0.1.6, a place has steps of an eighth and ends at 4096.
- **A program that reads a message wrong is told**, when it reads more or less than the game wrote: "CSQC_Ent_Update read 7 bytes, and the game wrote 9, the first of them 3, for entity 41, monster_ogre, by ogre_send". Each function hears it once for messages that begin with the same byte. FTEQW has less to say, and says it each time.
- **`touch` and `blocked` of a program's own things** are called once the move that met something is over, or at the end of the builtin that made it. In FTEQW that's in the middle of the move.

What the page looks like:

- **A picture that is larger stays sharp, and one that is smaller gets smooth.** In Ironwail and FTEQW that depends on settings for textures.
- **Edges lie between two pixels**, so letters are sharp in a window of an odd size, and pictures that touch have no gap.
- **Light that a program adds covers a little of the view behind it.** Over other things on the page it adds as elsewhere.
- **The page lies over all of the views.** In FTEQW a picture that is drawn between two views is between them. What a later view would hide is left out here.
- **A font is a TrueType file, or a picture with 16 rows of 16 letters.** One with outlines of the PostScript kind, as most `.otf` files have, is refused, and so is one above 32 MiB. What a font lacks comes from the game's letters. Letters are drawn at the size that they show, so the sizes that `loadfont` is given mean nothing here.
- **`findfont` returns -1 if no font has that name**, as in DarkPlaces. In FTEQW it's 0, and the number of a font that it finds is one too high for `drawfont`.
- **A game without letters gets ours**, such as a level on its own.
- **Letters that are red in Quake's font get a tint** in another one. The tint is FTEQW's.
- **A line break begins a new line at the left edge of the text.** FTEQW goes on at the same distance from it.
- **The page of a menu has at least 640 x 480 units.** In FTEQW that's up to the player's settings, and a menu for a larger page hangs over the edge.
- **The end of a level has no bar**, as in Ironwail, and the text of a story is the engine's.

What the views look like:

- **Lines and ribbons turn to the eye that the view has in the end**, and a ribbon is as wide from every side. In FTEQW it gets thin when seen along its length.
- **A thing that wears pictures of the program's shows the model that it names**, and no newer one in its place. A colour such as `0xff0000` becomes the nearest row of the palette that a player can wear. The lines `compose`, `geomset` and `h2class` count for nothing. A level has room for 64 models in other clothes, those of players among them.
- **A shape shows from its front**, unless its flags ask for both sides. Scripts for a picture, which can ask for that in FTEQW, aren't read.
- **A shape whose picture is missing doesn't show.** FTEQW shows a pattern in its place.
- **`particleeffectquery` gives the name of an effect**, but not the text that describes it.
- **An effect all over a box has velocities between the two that the program gives**, as in DarkPlaces. FTEQW only goes by the first.
- **`r_uploadimage` takes red, green, blue and alpha, or a file.** FTEQW knows more forms. A program's own pictures have room for 256 MiB.
- **Pictures on walls end where their wall does**, and leave water and sky alone. Doors and lifts get none, as in FTEQW.
