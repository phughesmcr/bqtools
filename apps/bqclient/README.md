# bqclient

Plays Quake and Hexen II in the terminal, seen from the inside or as a map from above. The game itself is a library, [play](../../pkg/play/README.md), and this is the screen and the keyboard. [bqwindow](../bqwindow/README.md) plays the same in a window.

A terminal with 256 colours or more starts with the view, and `M` changes to the map and back. This is the map:

```text

                              ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄
                            ▄▟          ▘         ▙▄
        ▄▄▄▄▄▄▄▄▄▄▄▄▄▄    ▄▟.   . ~~~~~~▘~~~~~  .   ▙▄    ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄
       ▐              ▌  ▐      ~~~~~~▀▀▘~~~~~~~      ▌  ▐                  ▌
       ▐.   .   .   . ▌  ▐  .   ~~~~~~~~▖~~~~~~~.   . ▌  ▐  .   .   .   .   ▌
       ▐              ▙▄▄▟O     ~~~~~~~~~~~~~~~~      ▙▄▄▟                  ▌
       ▐.  +.   .   .   .   .   . ~~~~~~▘~~~~~  .   .   .   .   .   .   .   ▌
       ▐   +                            ▖                                   ▌
       ▐.   .   .   . ▛▀▀▜  .   .   .  ▟█▖  .   .   . ▛▀▀▜  .   .   .   .   ▌
       ▐              ▌  ▐            ▗██▙            ▌G ▐                  ▌
        ▀▀▀▜. ▛▀▀▀▀▀▀▀   ▐  .   .   .   .   .   .   . ▌   ▀▀▀▀▀▀▀▀▀▜. ▛▀▀▀▀▀
           ▐  ▌           ▀▀▀▜                    ▛▀██▄▄▄▄▄▄▄▄▄▄▄▄▄▟  ▙▄▄▄▄▄▄▄▄▄
        ▄▄▄▟. ▙▄▄▄▄▄▄▄        ▀▀▀▀▀▀▀▜  . ▛▀▀▀▀▀▀▀ ▐
       ▐              ▌              ▐    ▌        ▐
       ▐.   .   .   . ▌              ▐  . ▌        ▐
       ▐              ▙▄▄▄▄▄▄▄▄▄▄▄▄▄▄▟    ▙▄▄▄▄▄▗▖▄▟        ~~~~~~~~~~~~
       ▐.   .   .   .   .   .   .   .   .   .   ▐▌          ~~~~~~~~~~~~
       ▐                                        ▝▘          ~~~~~~~~~~~~
       ▐.   .   .   . ▛▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▜
        ▀▀▀▀▀▀▀▀▀▀▀▀▀▀                              ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
 Health ████████ 100  25 shells  Shotgun
 1 2               Monsters 3/21  Secrets 1/4  1:15  The Rooms
```

That is a made-up level from the tests, as a terminal without colours shows it. The player is about to walk into a pool with a rocket ahead, between an ogre (`O`) and a grunt (`G`). With colours the map has light too: torches, rockets and shots brighten the walls around them.

## Starting it

```bash
blood build bqclient.main
./bqclient                                      # Quake from its beginning
./bqclient e1m1                                 # one of its levels
./bqclient -hipnotic                            # a mission pack
./bqclient -game quoth +skill 2 +map start      # a mod, with console commands
./bqclient mine/new.bsp                         # a level from anywhere
```

It looks for Quake in the folder that you're in and those around that, in the folder that you named last with `basedir` in the console, beside the program itself, and in `~/.quake`. Then come the places where Steam, GOG and Epic put it. [shelf](../../pkg/shelf/README.md#where-it-looks) has all of them. `--basedir DIR` names the folder that has `id1` in it, and no other counts then.

| Option | |
|---|---|
| `LEVEL` | A name, a `.bsp` file, or `PAK:maps/NAME.bsp` |
| `--basedir DIR` | The folder that has `id1` in it, or Hexen II's `data1`. With `baseq2` or `valve` it's for [looking around](../bqwindow/README.md#quake-ii-and-half-life) |
| `--game NAME` | A mod or a mission pack beside `id1`. If one needs another, name both, and the last counts most |
| `--program FILE` | Another `progs.dat` than the game's, such as one that you have just compiled, or a PAK that holds one |
| `--command TEXT` | A console command that runs before the game starts, such as `skill 2`. You can give several |
| `--saves DIR` | Where [saves and the config](#saves-and-the-config) go |

What launchers and guides write for other engines works too: `-basedir` and `-game` with one dash, `-hipnotic`, `-rogue`, `-quoth`, and `+COMMAND` with its words. So do these, for which there are settings and commands too:

| Option | |
|---|---|
| `-fullscreen`, `-window` | Fill the screen, or don't, from now on. [bqwindow](../bqwindow/README.md#full-screen) keeps that |
| `-nosound`, `-nomusic`, `-nocdaudio`, `-noextmusic`, `-nomouse` | Do without the sound, the music or the mouse this time |
| `-listen 4`, `-port 26005` | Make room for so many, 8 without a number, and say where they join: [see below](#your-own-game) |
| `-nolan`, `-noudp` | Let nobody join |

Options about memory and the size of the window, such as `-heapsize 256000`, do nothing. Neither do `-ip`, `-noipx`, `-sndspeed`, `-protocol` and `-fitz`, but the console says so. `-dedicated` is another program here: [bqserver](../bqserver/README.md#a-server-to-play-on).

`game NAME` in the console changes to a mod or back to `id1` while the game runs, `mods` lists those that there are, and `maps` the levels.

The exit status is 0 after quitting or when the game ends itself, 1 if the game couldn't start or go on, and 2 without a terminal or with a wrong command line.

## Keys

| Key | What it does |
|---|---|
| `W` `S` `A` `D`, Up and Down | Walk, whichever way the map lies: `W` goes where the arrow points |
| Left and Right | Turn |
| Page Up and Page Down | Look up and down. Walking a few steps levels your head again |
| End | Look straight ahead |
| Space or Enter | Jump, or swim up |
| `Z` | Swim down |
| `F` or Ctrl | Fire |
| `1` to `8` | Choose a weapon |
| `R` | Switch between running, which the player does at first, and walking |
| Shift | The other of the two while it is down |
| `M` | Change between the view and the map |
| `+` and `-` | Zoom the map |
| F6 and F9 | Save the game, and go back to that |
| Tab or `?` | Show the keys, and what the letters on the map stand for |
| `` ` `` or Shift+Escape | Open the console |
| `T`, `Y` | Say something to everyone, or to your team |
| `Q` or Escape | Quit, after a question |
| Ctrl-C | Quit at once |

[Hexen II](../bqwindow/README.md#hexen-ii) has a few keys of its own, for its artifacts and for what there is to read. There Tab shows how you are, so only `?` shows the keys.

Letters and digits count by their place on the keyboard where the terminal tells it. The game waits while a question, the list of keys or the console is open.

Each key runs a console command, and `bind g "impulse 9"` in the console gives it another. The names of commands and keys are the engines', so a line for one of them works here too, if the client has the command: `+forward`, `+back`, `+moveleft`, `+moveright`, `+left`, `+right`, `+moveup`, `+movedown`, `+lookup`, `+lookdown`, `+jump`, `+attack` and `+speed` go on for as long as the key is down. While `+strafe` is down, the keys to turn step to the side, and with `+klook` those to walk look up and down. `centerview` looks ahead, `togglemap` changes between the view and the map, and `sizeup` and `sizedown` zoom. [defaults.blood](../../pkg/play/keys/defaults.blood) has what the keys do at first.

Games want to know when a key is let go. Terminals with the [Kitty keyboard protocol](https://sw.kovidgoyal.net/kitty/keyboard-protocol/), such as Ghostty, kitty and WezTerm, say so. In others a tap is a short step, and a key that stays down takes one step, waits until the terminal repeats the key, and goes on. Ctrl and Shift alone only work with the protocol, so `F` and `R` do the same.

## The console

It opens over the top half of the screen, whatever that shows. It has all that the game has said, and runs the lines that you type: commands, settings with a new value or none, and aliases. `cmdlist`, `cvarlist` and `bindlist` list what there is, all of it or what starts with a word, and `find WORD` what has the word anywhere in its name.

| Key | What it does |
|---|---|
| Enter | Run the line |
| Tab | Finish a name, or list those that it could be. After `map` that's a level, after `game` a mod, and after `load` a save |
| Up and Down | Lines from before |
| Left, Right, Home, End | Move in the line, with Ctrl by a word |
| Ctrl-U | Clear the line |
| Page Up and Page Down | Look back at what was said, with Ctrl-Home and Ctrl-End for the first and the last of it |
| F1 to F12 | What they do in the game |
| `` ` `` or Escape | Close it. A line that you began stays |

Its language is that of [console](../../pkg/console/README.md). These help to try things out:

| Command | |
|---|---|
| `god`, `notarget` | Nothing hurts you, or monsters don't notice you. The same again ends it |
| `noclip`, `fly` | Go through walls, or fly |
| `pointfile` | For mappers: shows the way through a hole in the level, from the file that [bqbsp](../bqbsp/README.md) or another tool left beside it. It's in the view, not on the map |
| `give 7`, `give h 100` | A weapon by its number, or health. `a` is armour, and `s`, `n`, `r` and `c` are shells, nails, rockets and cells |
| `viewpos`, `setpos X Y Z` | Say where you are, and go there |
| `toggle`, `cycle`, `inc`, `reset` | Change a setting: `cycle fov 90 110`, `inc fov 5`, `reset fov` |
| `alias hi "say hi %1"` | A command of your own. `%1` is the first word after it, and `%*` all of them |
| `bind ctrl+s save` | A key together with `ctrl`, `alt` or `shift` |
| `echo $fov`, `if ($fov > 100) …`, `in 5 …` | Use a setting in a line, choose between commands, or run one later. [console](../../pkg/console/README.md#the-language) has the rest |
| `pause` | Hold the game, until Escape or the Pause key |
| `path` | List the folders and archives that the game is read from |
| `sv_gamespeed 0.5` | Have your own game go half as fast, or up to ten times as fast. `slowmo` and `host_timescale` are the same, and below 0.1 it's as fast as life. With guests it always is |
| `host_framerate 0.05` | Have each of the game's frames take so many seconds, whatever the clock says. 0 goes by the clock again |
| `developer 1` | Show what the game's program says to its developers over the view too, and not only in the console |
| `randmap` | Start a new game on any other level |
| `edicts`, `edict 12` | List what's in the level: the number, class and place of each, or all that one has in its fields |
| `entities` | List what the game shows to you: the number, model, frame and place of each |
| `profile` | Count what each function of the game's program does. The second time it lists the busiest, and starts afresh. `profile off` ends that |
| `writeconfig NAME` | The same as [`saveconfig`](#saves-and-the-config) |
| `version` | Say which `bqclient` this is |
| `condump` | Write all that the console has said to `condump.txt`, where the saves go |

## Saves and the config

`save NAME` saves the game and `load NAME` goes on from there. Without a name, and with F6 and F9, it's `quick`. Other engines' saves work too, as [qcserver](../../pkg/qcserver/README.md#saved-games) says: `load` also looks in the game's own folder, where many of them put theirs. `--command 'load quick'` starts from a save.

The game also saves by itself, as `auto-LEVEL`, about every half a minute. It waits for a good moment: you stand still, no fight for three seconds, and rather with much health, or with a secret just found. After a death, fire takes you to the last save of the level, yours or this one, and to the start of the level if there's none. `sv_autosave 0` turns off the one, `sv_autoload 0` the other, and `sv_autosave_interval` is the time in seconds.

`saveconfig` keeps your keys, your aliases, and the settings that you changed with `seta`. The next game starts with them. `exec NAME` runs a config, one of yours or one that comes with the game.

A config from another engine works as far as its commands exist here. Some settings go by its names too, such as `cl_alwaysrun`, `host_maxfps`, `vid_gamma`, `show_fps` and `scr_sbaralpha`. What QuakeSpasm and FTEQW write into every config, and does nothing here, goes by without a word. If there's more that doesn't exist here, one line says how many commands, and the console which.

All that is written goes to one folder: `~/.local/share/bqtools/GAME`, where `GAME` is the name of the game's folder, such as `id1`. `$XDG_DATA_HOME` takes the place of `~/.local/share`, and `--saves DIR` that of all of it. Nothing is written until you or the game save something or you type at the console, and nothing goes into the game's own folder unless `DIR` is that.

A game can keep things in the config itself, in `savedgamecfg` and in `saved1` to `saved4`. A mod that starts with the config of Quake leaves those out.

A game has commands of its own, and some mods save by themselves. They can use `save`, `load`, `bind` and `exec`, but no name leads out of the folder, `exec` only gives them the game's files, and `saveconfig` is yours alone. What they bind goes into no config.

The lines that you typed at the console are there the next time too, for every game. They're in the file `history.txt`, beside the folders of the games. Lines with `password` in them stay out of it.

## Recordings

`record NAME` records what you see from now on, and `stop` ends that. It takes a moment in the middle of a level as well as a start, any game that shows, and as many levels as you play. Without a name it's that of the level with a number, and `record NAME LEVEL` starts that level first. The file is a `.dem` in protocol 999, which QuakeSpasm and FTEQW play too, and it goes where the saves go.

`playdemo NAME` plays one of yours, or one that comes with the game, such as `demo1`. These work while it does:

| Key | Command | |
|---|---|---|
| Left and Right | `demo_jump -10`, `demo_jump +10` | Go back or ahead by ten seconds. `demo_jump 1:30` goes to that place |
| Up and Down | `demo_setspeed 200` | Twice or half as fast. The command takes a percentage |
| Space | `pause` | Hold it, until any key |
| | `stopdemo` | End it |
| Enter | `track NAME` | See through the next player's eyes in an `.mvd`. The command takes a name or a number too |

It also plays what others recorded in QuakeWorld: `.qwd` is what one player saw, and `.mvd` a whole game with everybody in it, as a server kept it. A name without an ending is for a `.dem` first. Unpack one that ends with `.gz`. What FTEQW records in a game on its own server only plays here if `cl_nopext 1` was set, as [qw](../../pkg/qw/README.md#differences) leaves out FTEQW's own way to say what's in sight.

`timedemo NAME` plays one without waiting for the clock, but shows each frame of it, and says how many that were in a second.

A recording comes from anywhere, so it can only do what shows or sounds. It can't bind a key, change a setting, write a file or start another level, though some have commands for that in them. One that broke off, as when an engine crashes, plays up to there.

## With others

`connect ADDRESS` in the console joins a game on another machine, and so does `./bqclient +connect ADDRESS`. The address is a name or an IP, with a port if the server has another than usual: `connect 192.168.1.20:26001`. Servers of Quake, such as [bqserver](../bqserver/README.md#a-server-to-play-on), and those of QuakeWorld all work, and you need the same game files as they have, but for what [a server may give you](#missing-levels). `slist` lists the games on your network at home. `disconnect` leaves, and `reconnect` goes back.

| Key | Command | |
|---|---|---|
| `T` | `messagemode` | Say something to everyone |
| `Y` | `messagemode2` | Say something to your team |
| Tab | `+showscores` | Who plays, how many each has got, and how many milliseconds their packets take. With teams, each side comes with its players. In the terminal, that's `+showscores` on any key |

`name Ann` says who you are, and `color 4 12` which shirt and trousers you wear, both from 0 to 13. The config keeps them, and all else that you say about yourself:

| Command | |
|---|---|
| `topcolor 4`, `bottomcolor 12` | Only the shirt, or only the trousers |
| `team red` | Your team, for servers of QuakeWorld. On ours, and on those of Quake, whoever wears the same trousers is in one team |
| `skin NAME` | [What you look like](#skins) on a server of QuakeWorld, and on ours |
| `setinfo NAME VALUE` | What else a server, its game or the others may want to know. An empty value takes it back |
| `userinfo` | All that you say |
| `serverinfo` | What the server says about its game, on those of QuakeWorld and on our own |

`bestweapon 8 7 5` takes the first of these weapons that you have and that has something to fire. `impulse 8 7 5` does the same.

### Talking to your team

`bind h "say_team %h health and %a armour at %l"` tells your team how you are with one key. When you say something, with `T` and `Y` too, these stand for what's true at that moment:

| | |
|---|---|
| `%h`, `%a`, `%A` | Your health, your armour, and its colour as `g`, `y` or `r` |
| `%w`, `%b` | The weapon in your hand, and the best that you have, both with what's left to fire, such as `rl:12` |
| `%c` | Your cells |
| `%p` | What you have of `quad`, `pent` and `ring` |
| `%u` | What you need, such as `armor/rockets`, or `nothing` |
| `%l`, `%d` | Where you are, and where you last died |
| `%x`, `%y`, `%t` | What you aim at, where that is, and both, such as `quad at bridge`. It can be a weapon, armour, a power, a pack or another player |
| `%X`, `%Y`, `%i` | The same for what you took in the last 20 seconds |
| `%[h]`, `%[a]`, `%[p]` | Your health, armour and powers, in golden brackets if your team should see it at once |
| `$R`, `$G`, `$B`, `$Y` | A lamp in red, green, blue or yellow. In a terminal it doesn't show |
| `$[`, `$]` | Golden brackets around what you like |

The names of places come from `locs/LEVEL.loc` in the game's folder, as QuakeWorld's players make them. Without such a file, a place is called after the nearest weapon, armour or power, such as `rl` or `quad`. In Hexen II there are only `%h`, `%a`, `%l`, `%d` and what begins with `$`.

In a game of QuakeWorld or on our own server, your own machine moves you at once, so you can play with somebody far away. On other servers of Quake you walk as late as a packet goes there and back, and only look around at once. That's how each of the two protocols works. Others move evenly in both, though some packets are late or get lost: the picture waits as long as the last 64 packets took, and no longer.

If there's no game, the console says why: nobody answers there, the server is full, or it has been silent for a minute.

Some servers ask for a password. `password WORD; connect ADDRESS` says it, and so does `password WORD; reconnect` once a server has refused you. Only that one server hears it, as often as you come back to it. It's in no config, so you type it again the next time you start. To watch, say the one for watching. The word goes over the network as it is, so don't take one that you use elsewhere.

### Skins

In QuakeWorld a player can wear a skin of their own. It's a picture, `skins/NAME.pcx` in the game's folder, and only those who have it see it. Many collections of them are around, and with `cl_downloads 1` a skin that you lack comes from the server, if that has it. You choose how it all looks to you:

| Setting | At first | |
|---|---|---|
| `noskins` | `0` | `1` shows nobody's skin, and `2` only those that you have, without asking the server for more |
| `baseskin` | | The skin of whoever has none, or one that's missing |
| `teamskin`, `enemyskin` | | The skin that your friends or your enemies wear for you, whatever they chose |
| `teamcolor`, `enemycolor` | `off` | The same for their colours: `4`, or `4 12` for the shirt and the trousers |

So `enemycolor 4; teamcolor 13` makes all enemies red and all friends blue. The last four work in any game with others, also in one of Quake's own. Your own body stays as it is. A server of QuakeWorld can forbid them.

### Watching

`spectator 1; connect ADDRESS` joins a game only to watch it. That takes no player's place, and nobody can see you or shoot you. It works on servers of QuakeWorld and on our own, if they have room for it. You fly through walls and all, with `+jump` to rise and `+movedown` to sink, or see through a player's eyes:

| Key | Command | |
|---|---|---|
| Ctrl | `+attack` | See through a player's eyes, or fly on from there |
| Space | `+jump` | Go to the next player. While you fly, it takes you up |
| | `track NAME` | See through the eyes of that player. `track` alone goes to the next one, and `track off` lets you fly |

You stay with that player over the next levels too. `chase_active 1` shows them from behind, and `record` records what you see. To play, say `spectator 0; reconnect`. The config doesn't keep `spectator`, so the next time you start, you come to play.

### Missing levels

`cl_downloads 1` lets servers of QuakeWorld, and our own, give you the levels, models, sounds and skins that you lack. At first it's 0, and then the console says which level is missing. Only such files come, and no configs, nor programs, which [bqwindow](../bqwindow/README.md#the-status-bar) asks you about. They go into `downloads` in the folder of your saves, and the console names the place. The game looks there last, so none of them ever replaces a file that you have, and you can delete the folder at any time.

From FTEQW's server, 50 ms away, a level of 1.3 MB took 3 seconds. A server that gives one piece at a time takes a minute and a half for that. The screen shows how much is there, and `disconnect` ends it. Quake's own servers can't give files.

`sv_downloads 1` does the same for guests of your own game, if they lack a level, a model or a skin that you have. id's levels and all else that people buy stay with you: [what a guest may have](../../pkg/engine/README.md#what-a-guest-may-have) is only what a mod or a mapper made.

### Your own game

A game with room for others is open to them, and you play in it too:

```
maxplayers 4; coop 1; map start
```

The console then says where the others find you, such as `connect 192.168.1.5`. They can come from bqwindow and bqclient, and also from QuakeSpasm or FTEQW. If they aren't on your network at home, your router has to pass on UDP port 26000.

| Command | |
|---|---|
| `maxplayers 4` | How many the next level has room for, up to 16. With more than one, it's a deathmatch unless you say otherwise, and `maxplayers 1` is for you alone. `maxplayers` says how many it is |
| `coop 1`, `deathmatch 1`, `teamplay 1` | What kind of game the next `map` is |
| `skill 2` | How hard the next `map` is, from 0 to 3 |
| `fraglimit 20`, `timelimit 15` | The level ends after so many kills by one player, or so many minutes. Both count at once |
| `listen 0` | Nobody else can come, and those who are here stay. `listen` alone says how many are |
| `maxspectators 2` | How many can come [only to watch](#watching): 8 at first, and up to 16 |
| `port 26005` | Where they join from the next game on |
| `password WORD` | Only those can come who know it, to play or to watch. `password ""` lets everybody in again |
| `status`, `kick NAME` | Who plays, and to show somebody out |
| `sv_cheats 1` | Lets everyone use `god`, `give` and the like |

While somebody else plays, nothing holds the game: neither a menu nor the console, and `pause` doesn't either. Alone it waits for you as always. A game with room for more than one can't be saved. For a game without anybody in front of it, there's [bqserver](../bqserver/README.md#a-server-to-play-on).

### Strangers

Nothing that a server or a player there says can touch your keys, settings or files. It's text, or what shows and sounds, and letters that would do something to a terminal are left out. As in Quake, anybody between you and the server can read and change everything.

## The view

A cell of the terminal shows two pixels, one above the other: the character `▀` in one colour on a ground of another. Each pixel is the average of 4 x 4 samples, added up as light and not as numbers in a file, so edges and far walls stay calm as you move. Where the terminal has 256 colours, each pixel gets the closest of those.

The game runs in 72 frames a second. The view goes on between them: whatever moves gets from where it was in the last frame but one to where it was in the last, and you turn at once. So all but your own turning shows a 72nd of a second late.

| Setting | At first | |
|---|---|---|
| `view_cols`, `view_rows` | 120, 38 | How large the view is at most, in cells. 0 is as large as the terminal |
| `view_maxfps` | 60 | How many pictures a second at most |
| `fov` | 90 | How many degrees a picture of 4 by 3 shows from left to right |
| `fov_adapt` | 1 | With 0, `fov` is all that you see from left to right, however wide the picture is. So a wide one shows less above and below |
| `zoom_fov` | 30 | The same while you look closer: `+zoom` does that as long as its key is down, and `togglezoom` until you say it again. You turn as much slower meanwhile |
| `chase_active` | 0 | 1 looks at you from behind, over your shoulder or your head |
| `chase_back`, `chase_right`, `chase_up` | 100, 0, 16 | How far that camera is from your eyes, if there's room |
| `r_drawviewmodel` | 1 | Whether the weapon in your hand shows. Between 0 and 1 you can look through it |
| `r_viewmodel_fov` | 90 | The field of view that the weapon is drawn for, whatever `fov` is, so that a wide view doesn't draw it out. 0 is as `fov` |
| `cl_gun_fovscale` | 1 | 0 does the same as `r_viewmodel_fov 0`. It's QuakeSpasm's name for that |
| `cl_gun_x`, `cl_gun_y`, `cl_gun_z` | 0, 0, 0 | How far it's moved to the right, up and ahead, in units |
| `cl_bob` | 0.02 | How far you bob up and down when you walk. 0 keeps the view level |
| `cl_bobcycle`, `cl_bobup` | 0.6, 0.5 | How many seconds two steps take, and how much of that is on the way up. `cl_bobcycle 0` keeps the view level too |
| `cl_rollangle` | 2 | How many degrees the view tilts when you step to the side |
| `v_gunkick` | 2 | How your own shots kick the view: 0 not at all, 1 at once as in Quake, and 2 smoothly |
| `scr_ofsx`, `scr_ofsy`, `scr_ofsz` | 0, 0, 0 | How far the camera is ahead of your eyes, to their right and above them. That's for pictures and films, so it does nothing with others in the game |
| `r_enhancedmodels` | 1 | Whether monsters and items look as in the rerelease of Quake, if the game has its newer models, or an `.md3` beside the old one. What a mod brings itself always wins over that |
| `r_dynamic` | 1 | Whether explosions, shots, rockets and powers light up what's around them |
| `gl_flashblend` | 0 | 1 shows those lights as balls in the air, as the first GLQuake did, and they light up nothing |
| `r_shadows` | 0 | 1 puts a soft round shadow on the floor under monsters and items, and less a fainter one. Doors and lifts get none on them |
| `r_noshadow_list` | bolts and lasers | The models without one, with commas between their names, such as `progs/bolt1.mdl`. Flames never have any |
| `r_particles` | 1 | 0 leaves out sparks, blood, smoke and trails |
| `r_lerpmodels` | 1 | 0 lets models go from one picture of their movement to the next at once, as in the first Quake |
| `r_nolerp_list` | | The models that always do, such as `progs/flame.mdl,progs/flame2.mdl` |
| `r_lerpmove` | 1 | 0 lets monsters jump from step to step, ten times a second |
| `gl_overbright` | 1 | Whether light can make a wall brighter than it was painted. 0 is duller, as in the first GLQuake |
| `gl_fullbrights` | 1 | Whether some colours shine in the dark, as lamps, eyes and buttons do |
| `r_fastsky` | 0 | 1 gives the sky one colour, that of its clouds, and leaves out its pictures |
| `gl_texturemode` | nn | How sharp textures are: `nn` is sharp, `ll` is smooth, and `nll` is sharp near by and smooth far away. [render](../../pkg/render/README.md#smooth-textures) has them all |
| `r_waterwarp` | 1 | How far the view sways in water, slime and lava. 0 keeps it still |
| `r_wateralpha` | 1 | How much water hides of what's behind it, from 0 to 1. That goes for levels that don't say so themselves, and where they are made for it |
| `r_slimealpha`, `r_lavaalpha`, `r_telealpha` | 0 | The same for slime, lava and teleporters. 0 is as much as `r_wateralpha` |
| `r_skyfog` | 0.5 | How much of the sky a level's fog hides |
| `v_kickpitch`, `v_kickroll` | 0.6, 0.6 | How far a hit throws your head, up or down and to the side. 0 keeps it still |
| `v_kicktime` | 0.5 | How many seconds it takes to come back |
| `gl_polyblend` | 1 | Whether the view gets a tint under water, after a hit, for something picked up, and with powers |
| `gl_cshiftpercent` | 100 | How strong those tints are, in percent |
| `gamma` | 0.7 | How bright the dark parts are: below 1 brighter, above 1 darker |
| `contrast` | 1.3 | How many times as bright all of it is, after that |
| `con_notifytime` | 3 | How many seconds a message stays over the view. The console keeps them all |
| `scr_centertime` | 2 | The same for a text in the middle |
| `cl_forwardspeed`, `cl_backspeed`, `cl_sidespeed`, `cl_upspeed` | 400 | How fast you run each way, in units per second, and walking is half of that. Up to 200 it's how fast you walk, and running is twice that. No text at all in `cl_backspeed` is as fast as ahead |
| `cl_yawspeed`, `cl_pitchspeed` | 140, 150 | How fast you turn, and look up and down, in degrees per second |
| `cl_minpitch`, `cl_maxpitch` | -89, 89 | How far up and down you can look, in degrees. In Quake that's -70 and 80, and on a QuakeWorld server it's no more than that |

Those who make levels have more. They'd show what others can't see, so they do nothing while somebody else is in the game, and no config keeps them:

| Setting | |
|---|---|
| `r_fullbright 1` | No light and no shadows: all looks as it was painted |
| `r_lightmap 1` | Grey walls, so that only the light on them shows |
| `r_drawworld 0` | Only what's in the level shows, and not the level itself |
| `r_drawentities 0` | Only the level shows. With 2, all but doors, lifts and other parts of it show too, and with 3 only those |
| `r_novis 1` | Draws what the level's table of visibility says is out of sight. What shows up then was wrongly left out |
| `r_showtris 1` | Draws the edges of all that would be drawn, through walls too: white for the level's faces, blue for doors and lifts, and yellow for the triangles of models. With 2, walls hide them |
| `r_showbboxes 1` | Draws the box of every entity, through walls too: red if it stops others, green if something happens when it's touched, and blue otherwise. One without a size is a cross |

`view_cols 0` in the console changes one, and `seta view_cols 0` with `saveconfig` keeps it.

`fog` and `sky` say what the level's fog and sky are, and change them until the next level: `fog 0.03 0.5 0.4 0.3` for its density and its colour, and `sky NAME` for the pictures of that name in the game's folder `gfx/env`.

A picture in the game's folder `textures` takes the place of the texture with its name, and one in `textures/e1m1` does so in `e1m1` only. It can be a PNG, a TGA or a JPEG of any size. `NAME_glow` or `NAME_luma` beside it shows what shines in the dark, and `#` stands for the `*` of water. `progs/ogre.mdl_0.png` does the same for the first skin of `progs/ogre.mdl`. An `.md3` or `.iqm` says itself what its pictures are called, and so does a text beside it, such as `progs/ogre.md3_0.skin` for its first skin.

`NAME_norm` in the same folder makes a wall look carved, by which way each texel faces. `NAME_bump` does so by how high each is, and `NAME_gloss` says what shines when the light falls on it. They only show in levels that say where their light comes from. `bqlight LEVEL --lux` writes that into a `.lux` file beside the level.

If a level can't be drawn, because the game has no palette for example, you get the map and a message. The same goes for a damaged model, and `M` then shows the view without it. The game itself goes on either way.

### Terminals that are slower than the game

Each time that you turn, nearly every cell changes. This is what that comes to on an M4 Pro, turning all the time in `e1m1`, with a small program in place of the terminal that only reads and counts. The rate is the best of three with `view_maxfps` out of the way, while the machine was busy with other work too:

| Terminal | View | Bytes a picture | Most pictures a second |
|---|---|---|---|
| 80 x 24, all colours | 80 x 22 | 56 kB | 900 |
| 80 x 24, 256 colours | 80 x 22 | 40 kB | 770 |
| 120 x 40, all colours | 120 x 38 | 144 kB | 450 |
| 120 x 40, 256 colours | 120 x 38 | 102 kB | 240 |
| 200 x 60, all colours, `view_cols 0` and `view_rows 0` | 200 x 58 | 353 kB | 170 |
| 120 x 40, all colours, a terminal that takes 1 MB a second | 120 x 38 | 144 kB | 7 |
| 120 x 40, all colours, answers after 50 ms | 120 x 38 | 144 kB | 32 |

So the client has all that it needs for 60 pictures a second, and a real terminal, which has to draw all this, is what sets the pace. When you stand still, only what flickers is sent, some 4 kB at a time.

Pictures never pile up on that way, because then you'd see the game as it was a while ago. [flow.blood](flow.blood) sees to that:

- The next picture is only drawn once all of the last one is written, from how things are by then. The game first runs the frames that came due meanwhile. If those are more than four, it goes on from here instead.
- After each picture goes a question that every terminal answers, `ESC [ c`. While two pictures have no answer yet, nothing is drawn. So this also works through `ssh`, where writing is done long before the terminal has it all. An answer that takes more than a second doesn't count any more, and a terminal that has never answered isn't asked.

If it's slow for you, a smaller `view_cols` and `view_rows` help most.

## The map

North is up, and the view follows the player. The map is a slice through the level at the height of the player's middle: walls are bright, a darker floor lies lower, and water, slime and lava have their colours. Doors and lifts lie on top. What stands on another floor is grey.

The server hands out only what might be in sight, like a server that a player connects to. So a monster in a room that can't be seen from here isn't on the map either.

The size of the terminal and what it can draw decide how fine the map is. 80 x 24 is enough. `NO_COLOR` works, and a terminal with 256 colours gets the closest ones.

## Differences

The game and the drawing take turns, though a level could be drawn on some cores while the game works on another. There's nothing to gain: on an M4 Pro a frame of the game takes 0.06 ms on average in `e1m1` and 1.4 ms at worst, and drawing the samples for 120 x 38 cells takes 0.3 ms on all cores. Like this no picture ever shows half a frame. All cores work on the picture itself, and it's the same on any number of them.

A level loads in a task of its own, so that keys still count meanwhile. If that takes longer than a quarter of a second, the terminal says so.

A keyboard turns the player and nothing else does, so `+lookup` and `+lookdown` are on Page Up and Page Down, and on the map you always look straight ahead, because you couldn't tell.

The view starts brighter than in FTEQW, where `gamma` and `contrast` are 1. Quake's levels are dark, and made for a screen that they fill. In a terminal the same picture is a small patch between bright windows, and with 1 and 1 most of `e1m3` looks black there. The two settings do the same as in FTEQW, but only to the view, as the terminal has its own for the text.

The rest is in [play](../../pkg/play/README.md#differences): the tints of the view, and the console.

## What it doesn't do

- There is no sound.
- There's no mouse.
- What a mod draws itself, with a `csprogs.dat`, doesn't show, since that's made of pixels. The bar is the client's own then, and the mod's texts come as any others do.
- The map doesn't know what a mod's own models are, unless their names have a word like `ogre` in them. The rest are plain marks.
