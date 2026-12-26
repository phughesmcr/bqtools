# qcclient

Runs the program that a game has for a player's own machine, its `csprogs.dat`. Most mods draw their status bar and the end of a level with one: Arcane Dimensions, Alkaline and Copper do. It draws on a page, which is a list of marks, and `paint` makes pixels of that for a screen of any size. [play](../play/session/program.blood) starts and feeds one, and [bqwindow](../../apps/bqwindow/README.md#the-status-bar) shows it.

```text
let client = qcclient.Client.start(program, folders, qcclient.Setting { map: "e1m1", seats: 1, engine: "mine" }, moment, mut game)?
client.draw(moment, qcclient.Wish { size: qcclient.spot(640.0, 400.0) }, mut game)?       // in every picture
let overlay = client.page.paint(client.gallery, 2.0)                                       // when the marks are others than before
```

A `Moment` is all that the program can know of the game: the player's health and ammunition, the counts of the level, everyone's frags, and the stats that the game's own program sends it with `clientstat`. `game` is the server that has the settings, since a program reads and changes the player's.

| File | |
|---|---|
| [client.blood](client.blood) | Starts a program, and calls what it has |
| [moment.blood](moment.blood) | What it's told, and what it can ask |
| [hearing.blood](hearing.blood) | The commands, texts and hits that it hears of first, and can keep to itself |
| [drawing.blood](drawing.blood) | The builtins that draw |
| [page.blood](page.blood) | What it has drawn |
| [gallery.blood](gallery.blood) | The game's pictures and letters, in Quake's own form or as PNG, TGA or JPEG |
| [paint.blood](paint.blood) | A page as pixels |

A program has a [server](../qcserver/README.md) of its own around it, but without a level. So everything that does sums, texts, files and settings works as in the game's own program, and what asks for a level is refused. When it fails, or runs for more than 20 million statements in one call, the call says why, and whoever called shows a bar of their own instead.

## What works

| | |
|---|---|
| The program has | `CSQC_Init`, `CSQC_DrawHud`, `CSQC_DrawScores`, `CSQC_ConsoleCommand`, `CSQC_Parse_Print`, `CSQC_Parse_CenterPrint`, `CSQC_Parse_Damage` |
| It's told | `time`, `cltime`, `frametime`, `clframetime`, `mapname`, `maxclients`, `deathmatch`, `coop`, `intermission`, `intermission_time`, `total_monsters`, `total_secrets`, `player_localentnum`, `player_localnum`, and the title of the level in `world.message` |
| It can ask | [`getstatf` and its relatives, and about players](../qcvm/table/clients.blood) |
| It can draw | [Pictures, letters, lines and boxes](../qcvm/table/drawing.blood), turned, cut out or cut off |

A program that draws the view itself, in `CSQC_UpdateView`, needs more than that. If it has `CSQC_DrawHud` too, as Arcane Dimensions does, that draws its bar here, as in Ironwail.

## Speed

On an M4 Pro, in a window of 2880 by 1800 pixels, the bar of Arcane Dimensions takes 0.02 ms to run. Painting it takes 0.2 ms, and that of Alkaline 0.25 ms, only when something on it changes. That's because all on them lies on whole units, so each unit is painted once and then made larger. If it doesn't, all 830,000 pixels of Alkaline's are painted by themselves, which takes 4.5 ms. That's little enough for one core.

## Differences

- **A picture that is larger stays sharp, and one that is smaller gets smooth.** Each pixel takes as much of each texel as it covers. In Ironwail and FTEQW that depends on settings for textures.
- **What's upright begins and ends between two pixels.** So letters are as sharp in a window of an odd size, and there's no gap between two pictures that touch.
- **Light that a program adds covers a little of what's behind it**, since nobody knows here what that will be. Over other things on the page it adds as elsewhere.
- **A line break begins a new line at the left edge of the text.** FTEQW goes on at the same distance from it.
- **`CSQC_Parse_Print` always hears of level 2**, as Quake's servers don't tell how important a text is.
- **The end of a level has no bar**, as in Ironwail, and the text of a story is the engine's.
