# Playing

How to play Quake and Hexen II with bqtools. Three programs play the same games, and this page is for all of them:

- **[bqwindow](apps/bqwindow/README.md)** plays in a window. This page describes it where it doesn't name another.
- **[bqclient](apps/bqclient/README.md)** plays in a terminal, without a menu, sound, mouse or gamepad.
- **[bqweb](apps/bqweb/README.md)** plays in a web page, for one player.

Further down are [Hexen II](#hexen-ii), [gamepads](#gamepads), [games with others](#with-others), [the console](#the-console) and [all settings](#the-view).

## Start

Once you have [Blood and this repository](README.md#get-started):

```bash
blood build bqwindow.main
./bqwindow                                      # the menu
./bqwindow e1m1                                 # one level
./bqwindow -hipnotic                            # a mission pack
./bqwindow -game quoth +skill 2 +map start      # a mod, with console commands
./bqwindow mine/new.bsp                         # a level from anywhere
```

On Linux, build it [as its README says](apps/bqwindow/README.md#on-linux) instead. [What else the command line takes](#the-command-line) is at the end.

## Where the files go

Quake's own files aren't included. The programs find them where Steam, GOG or Epic put them, or in `~/.quake`:

```text
~/.quake/id1/pak0.pak       Quake. pak1.pak too, if you have the registered game
~/.quake/id1/music/         its music, as track02.ogg or track02.mp3 and so on
~/.quake/hipnotic/          a mission pack
~/.quake/quoth/             a mod
~/.hexen2/data1/            Hexen II
```

If Quake is in another folder, name the one that has `id1` in it, once: `basedir DIR` in the console. If you have no Quake, [LibreQuake](https://github.com/lavenderdotpet/LibreQuake/releases) is free. [shelf](pkg/shelf/README.md#where-it-looks) lists every place that counts.

Your saved games, recordings, screenshots and settings go to `~/.local/share/bqtools/id1`, or to the folder of the mod that you play. Nothing goes into the game's own folder. `$XDG_DATA_HOME` takes the place of `~/.local/share`.

## Keys

| Key | What it does |
|---|---|
| `W` `S` `A` `D`, Up and Down | Walk |
| Mouse, Left and Right | Turn |
| Left button, `F` or Ctrl | Fire |
| Right button, Space or Enter | Jump, or swim up |
| `Z` | Swim down |
| `1` to `8`, the wheel | Choose a weapon |
| `R` | Switch between running, which is the default, and walking |
| Shift | The other of the two while it's down |
| Page Up and Page Down, End | Look up and down, and straight ahead |
| F6, F9 | Save, and go back to that |
| Tab | Show the monsters, the secrets and the time, or who plays |
| `T`, `Y` | Say something to everyone, or to your team |
| `+`, `-` | Show less of the status bar, or more |
| F12 | Take a picture of the window |
| Pause | Hold the game |
| `?` | List the keys |
| `` ` `` or Shift and Escape | Open [the console](#the-console) |
| Escape | Open the menu |
| `Q` | Quit, after a question |
| Alt and Enter | Fill the screen, or go back to the window |

[Hexen II](#hexen-ii) and [gamepads](#gamepads) have tables of their own. In a terminal, [a few keys differ](apps/bqclient/README.md#keys).

Keys go by their place, and the table names them as on a US keyboard. On a French one, `W` `S` `A` `D` are the keys with `Z` `S` `Q` `D`. In the console and in the chat, each key types what it says.

The game waits while the menu, the console or the list of keys is open, and while another window is in front. `cl_inactive 1` lets it go on behind other windows. It never waits while somebody plays from another machine.

## The menu

The arrows, Enter and Escape work in it, and so do the mouse and a gamepad. Left and Right change a setting.

- **Single player** has a new game, your saves, and **Levels** with every level of the game by its name. Type a part of a name to find one.
- **Multiplayer** joins a game, opens one of your own, and has your name and colours. **Another player** adds somebody [at this screen](#at-one-screen).
- **Mods** lists the mods and mission packs beside your `id1`, and changes to one.
- **Options** has a page each for the keys, the mouse and gamepad, the picture, the view, the status bar, sound and the game. The foot of a page names the setting for [the console](#the-console). What you change is kept.
- On the page of keys, Enter waits for a new key, and Backspace takes all keys from a line. A line has three at most.

A mod can bring a menu of its own, in a `menu.dat`. Escape opens that one first, and Escape there leads back to the game. `menu_main` in the console opens ours, and `forceqmenu 1` in the config always does.

Without a level, the game's own recordings play behind the menu. `cl_startdemos 0` turns them off.

## Saved games

F6 saves as `quick` and F9 loads that. The menu has twelve more places, and `save NAME` and `load NAME` in the console take any name. A save has everyone who plays at your machine. You can't save while somebody plays from another one, or while a player is dead.

The game also saves by itself, as `auto-LEVEL`, about every half a minute. It waits until you stand still and haven't fought for three seconds. After a death, fire takes you to the newest save of the level, or to its start if there's none.

| Setting | Default | |
|---|---|---|
| `sv_autosave` | 1 | 0 turns off the saves that the game makes |
| `sv_autosave_interval` | 30 | About how many seconds lie between them |
| `sv_autoload` | 1 | 0 always goes back to the start of the level after a death |

Saves from other engines work too, [within limits](pkg/qcserver/README.md#saved-games). `load` also looks in the game's own folder, where many engines put theirs.

## Hexen II

If there's no Quake on the computer, bqwindow starts with Hexen II or its free demo. If there's both, `--basedir DIR` takes the folder that has `data1` in it, and so does `basedir DIR` in the console. `-game portals` is the mission pack Portal of Praevus.

**New game** asks for a class. In the console, `playerclass 3` before `map` chooses it: 1 is the paladin, 2 the crusader, 3 the necromancer, 4 the assassin, and 5 the mission pack's demoness.

These keys differ from Quake's:

| Key | On a gamepad | What it does |
|---|---|---|
| `1` to `4` | | Choose a weapon |
| `Z` or `C` | `GP_B` | Crouch, or go down in water and while flying |
| `[` and `]` | `GP_DPAD_LEFT`, `_RIGHT` | Choose an artifact |
| `E` or Enter | `GP_DPAD_UP` | Use it |
| `\` | | Drop it |
| Tab | `GP_VIEW` | Show the lower half of the bar: your class, armour and rings |
| `X` | `GP_DPAD_DOWN` | Show your puzzle pieces |
| `O` | | Show the tasks of the mission pack |

The levels of a hub stay as you left them, and a save has them all.

You can play it at one screen or over a network. Others need bqtools or FTEQW to join. A key only counts once the server has heard of it, so a server far away feels slow. A class that you change during a game counts from the next one. A recording lacks the numbers of your class: mana, artifacts and puzzle pieces.

Scripts played the demo of November 1997 through with all four classes. Nobody has tried the whole game or the mission pack here.

## The mouse

The mouse belongs to the game while you play, and is free in the menu and the console. It turns you by what it counts itself, without the system's acceleration. A Mac's trackpad and Magic Mouse keep theirs.

| Setting | Default | |
|---|---|---|
| `sensitivity` | 3 | How far a motion turns you. At 1, each count is 0.022 degrees, as in other engines |
| `m_yaw`, `m_pitch` | 0.022 | Degrees for a count, to the side and up and down. `m_pitch -0.022` turns up and down round |
| `freelook` | 1 | At 0, the mouse looks up and down only while the key of `+mlook` is down, and otherwise walks |
| `lookspring` | 0 | At 1 and with `freelook 0`, you look ahead again when `+mlook` ends |
| `lookstrafe` | 0 | At 1, the mouse steps to the side while `+mlook` is down |
| `m_forward`, `m_side` | 1, 0.8 | How fast the mouse walks, and steps to the side |
| `in_windowed_mouse` | 1 | At 0, the game leaves the mouse alone |

## Gamepads

Plug one in and play. The menu changes its buttons like keys. [gamepad](pkg/gamepad/README.md#the-buttons) has all their names.

| Button | What it does |
|---|---|
| Left stick, right stick | Walk, and look around |
| `GP_RTRIGGER` | Fire |
| `GP_LTRIGGER`, `GP_A` | Jump, or swim up |
| `GP_B` | Swim down |
| `GP_RSHOULDER` | The next weapon |
| `GP_LSHOULDER` | The wheel of weapons while it's down. A tap takes the weapon before |
| `GP_DPAD_UP`, `_RIGHT`, `_DOWN`, `_LEFT` | The rocket launcher, the lightning gun, the super nailgun and the double-barrelled shotgun |
| `GP_LTHUMB` | Walk instead of running while it's down |
| `GP_RTHUMB` | Look straight ahead |
| `GP_VIEW` | Show the monsters, the secrets and the time |
| `GP_MENU` | Open the menu. This one can't be changed |

In the menu, `GP_A` is Enter, `GP_B` goes back, and `GP_X` takes the keys from a line.

**The wheel of weapons** shows what you have in a ring. Point at a weapon with the right stick and let go. The game goes on meanwhile. It works with the mouse too, once a key has it: `bind MOUSE3 +weaponwheel`. A mod says what's on its wheel in `wwheel.txt`, as the 2021 re-release does. Hexen II has no wheel.

| Setting | Default | |
|---|---|---|
| `joy_sensitivity_yaw`, `joy_sensitivity_pitch` | 240, 130 | How fast a stick turns you at the most, in degrees a second |
| `joy_deadzone` | 0.175 | How far a stick moves before it counts, from 0 to 1 |
| `joy_invert` | 0 | 1 turns up and down round |
| `joy_swapmovelook` | 0 | 1 swaps the two sticks |
| `joy_rumble` | 0.5 | How strongly the gamepad shakes, from 0 to 1. It only does if you used it last |

We only tried this with made-up input so far, and not with a real gamepad.

## With others

**Multiplayer**, **Join a game** lists the games on your network at home. For one elsewhere, type its address. **Master** takes the address of a QuakeWorld master server and lists the games that it knows. bqwindow asks nobody outside your home until you do that.

In the console, `connect ADDRESS` joins, with a port if the server has another than usual, such as `connect 192.168.1.20:26001`. `slist` lists the games at home, `disconnect` leaves and `reconnect` goes back. Servers of Quake and of QuakeWorld both work. You need the same game files as the server.

On a server of QuakeWorld or of bqtools you move at once, however far away it is. On Quake's own servers you walk as late as a packet goes there and back. That's how the older protocol works.

| Command | |
|---|---|
| `name Ann`, `color 4 12` | Your name, and your shirt and trousers, each from 0 to 13. `topcolor` and `bottomcolor` change one of them |
| `team red` | Your team on a server of QuakeWorld. Elsewhere, players with the same trousers are a team |
| `skin NAME` | [What you look like](#skins) |
| `password WORD` | What the server asks for. Say it before `connect`, or before `reconnect` if a server has refused you |
| `setinfo NAME VALUE`, `userinfo` | Something else that a server wants to know about you, and all that you say |
| `serverinfo` | What the server says about its game |
| `rcon_password WORD`, `rcon COMMAND` | Run a command on a server that you look after |
| `say`, `say_team`, `tell NAME` | Say something to everyone, your team or one player |

A password goes over the network as it is, so don't take one that you use elsewhere. Only the server that you join next hears it. No config keeps it.

Some games ask which team you want. Press the digit of an answer, or choose with the arrows, the wheel or the d-pad and fire.

### Your own game

**New game** in the multiplayer menu opens one that you play in too. In the console, it's this:

```text
maxplayers 4; coop 1; map start
```

The console then says what the others have to type, such as `connect 192.168.1.5`. They can use bqtools, QuakeSpasm or FTEQW. If they aren't on your network at home, your router has to pass on UDP port 26000. For a game without a player at its machine, there's [bqserver](apps/bqserver/README.md).

| Command | |
|---|---|
| `maxplayers 4` | How many players the next level has room for, up to 16. `maxplayers 1` is for you alone |
| `coop 1`, `deathmatch 1`, `teamplay 1` | What kind of game the next `map` is. With room for others, the default is a deathmatch |
| `skill 2` | How hard the next `map` is, from 0 to 3 |
| `fraglimit 20`, `timelimit 15` | End the level after so many kills by one player, or so many minutes |
| `password WORD` | Let in only those who know it, to play or to watch. `password ""` lets everyone in again |
| `maxspectators 2` | How many can [watch](#watching), up to 16. The default is 8 |
| `status`, `kick NAME` | Say who is here, and show somebody out |
| `listen 0` | Let nobody else in. Guests who are here stay |
| `hostname "Ann's arena"` | What your game is called in the lists of others, from the next one on. By default it has your name |
| `port 26005` | Where others join, from the next game on |
| `sv_cheats 1` | Let everyone use `god`, `give` and the like |
| `sv_downloads 1` | Give guests the levels, models and skins that they lack. The files of the games that people buy [stay with you](pkg/engine/README.md#what-a-guest-may-have) |

### Talking to your team

In `say` and `say_team`, these words stand for what's true at that moment. So `bind h "say_team %h health and %a armour at %l"` tells your team how you are, with one key.

| | |
|---|---|
| `%h`, `%a`, `%A` | Your health, your armour, and its colour as `g`, `y` or `r` |
| `%w`, `%b` | The weapon in your hand, and the best that you have, both with their ammunition, such as `rl:12` |
| `%c` | Your cells |
| `%p` | What you have of `quad`, `pent` and `ring` |
| `%u` | What you need, such as `armor/rockets` |
| `%l`, `%d` | Where you are, and where you last died |
| `%x`, `%y`, `%t` | What you aim at, where that is, and both, such as `quad at bridge` |
| `%X`, `%Y`, `%i` | The same for what you took in the last 20 seconds |
| `%[h]`, `%[a]`, `%[p]` | Your health, armour and powers, in golden brackets if your team should see it at once |
| `$R`, `$G`, `$B`, `$Y` | A lamp in red, green, blue or yellow. A terminal doesn't show it |
| `$[`, `$]` | Golden brackets around what you like |

Places have their names from `locs/LEVEL.loc` in the game's folder, as QuakeWorld's players make them. Without that file, a place is called after the nearest weapon, armour or power. Hexen II only knows `%h`, `%a`, `%l`, `%d` and the words with `$`.

### Skins

A skin is a picture, `skins/NAME.pcx` in the game's folder. Only players who have the file see it. Skins show on servers of QuakeWorld and of bqtools, and not in Hexen II.

| Setting | Default | |
|---|---|---|
| `noskins` | 0 | 1 shows no skins, and 2 only those that you have, without asking the server for more |
| `baseskin` | | The skin for a player who has none, or one that you lack |
| `teamskin`, `enemyskin` | | What your friends or your enemies wear for you, whatever they chose |
| `teamcolor`, `enemycolor` | off | The same for their colours: `4`, or `4 12` for shirt and trousers |

So `enemycolor 4; teamcolor 13` shows all enemies in red and all friends in blue. The last four settings work in any game with others. A server of QuakeWorld can forbid them.

### Watching

`spectator 1; connect ADDRESS` joins only to watch. You take no player's place, and nobody sees you. It works on servers of QuakeWorld and of bqtools. You fly through walls, or see through a player's eyes:

- **Fire** looks through a player's eyes, or lets you fly on from there.
- **Jump** goes to the next player. While you fly, it takes you up.
- **`track NAME`** chooses a player, `track` the next one, and `track off` lets you fly.

`chase_active 1` shows the player from behind. To play after all, say `spectator 0; reconnect`.

### Missing files

With `cl_downloads 1`, or **Get missing files** in the menu, a server gives you the levels, models, sounds and skins that you lack. The default is 0, and then the console names the missing level. Quake's own servers can't give files.

What comes goes into `downloads` in the folder of your saves. It never replaces a file of yours, and you can delete the folder at any time. Configs never come. Programs only come if you ask for them [with another setting](#a-mods-own-bar-and-view).

### Strangers

Nothing that a server or a player says can touch your keys, your settings or your files. But as in Quake, anyone between you and the server can read and change what is sent.

## At one screen

Up to four can play in one window, together or against each other. Guests from the network can join them.

A player with a gamepad that nobody uses presses its menu button, `GP_MENU`, and is in the game. If the game has no room for more, a page asks whether the level may start again. **Players here** in the multiplayer menu's **New game** starts with as many as you choose.

- The keyboard and the mouse are the first player's. All others need a gamepad each.
- Each player has their own name, colours, `fov`, running and gamepad settings. In the console, those of the others begin with their number: `p2_fov 100`, `p2_cl_name Ann`. What a button does is the same for all.
- The menu belongs to the player who opened it. The game waits for everyone meanwhile.
- You hear what's near any of you.

| Command | |
|---|---|
| `playalong` | Add a player at this screen |
| `leave` | The player who says it leaves the game |
| `cl_splitscreen 1` | How many play here besides the first, from 0 to 3. The next level makes room for them. If the one that runs has none, the menu asks whether to start it again |
| `p2 impulse 9` | Have the second player do something. `p1` to `p4` work |

In a game on another machine, only one player at each screen can join.

## Recordings

`record NAME` records what you see from now on, over as many levels as you play, and `stop` ends it. `record NAME LEVEL` starts that level first. QuakeSpasm and FTEQW can play the file too.

`playdemo NAME` plays one of yours, or one that comes with the game, such as `demo1`. `demos` lists them. QuakeWorld's `.qwd` and `.mvd` files work as well. Unpack a `.gz` first. While one plays:

| Key | Command | |
|---|---|---|
| Left and Right | `demo_jump -10`, `demo_jump +10` | Go back or ahead by ten seconds. `demo_jump 1:30` goes to that time |
| Up and Down | `demo_setspeed 200` | Go twice or half as fast. The command takes a percentage |
| Space | `pause` | Hold it, until any key |
| Enter | `track` | See through the next player's eyes, in an `.mvd` |
| | `stopdemo` | End it |

`timedemo NAME` plays one as fast as it can, and says how many pictures that were in a second.

A recording can't bind keys, change settings or write files, though some have commands for that in them.

## The console

The key `` ` `` opens it, under Escape on most keyboards. It takes commands, settings with a new value or none, and several of these with `;` between them. `cmdlist`, `cvarlist` and `bindlist` list what there is. `find WORD` finds a name by any part of it.

| Key | What it does |
|---|---|
| Tab | Finish a name: a command, a level after `map`, a mod after `game`, a save after `load` |
| Up and Down | Lines from before, also from the last time |
| Page Up and Page Down | Look back at what was said. With Ctrl, Home and End go to the first and the last of it |
| Ctrl and `U` | Clear the line |
| Command and `V` or `C`, on Linux Ctrl | Paste, or copy the line. Without a line, it copies all that was said |

| Command | |
|---|---|
| `map e1m1`, `maps`, `restart` | Start a level, list them all, and start this one again |
| `game NAME`, `mods` | Change to a mod or back to `id1`, and list the mods |
| `god`, `notarget`, `noclip`, `fly` | Nothing hurts you, monsters don't notice you, you go through walls, or you fly. The same again ends it |
| `give 7`, `give h 100` | A weapon by its number, or health. `a` is armour, and `s`, `n`, `r` and `c` are shells, nails, rockets and cells |
| `bestweapon 8 7 5` | Take the first of these that you have and can fire. `impulse 8 7 5` does the same |
| `bind g "impulse 9"` | Give a key a command. `bind ctrl+s save` takes `ctrl`, `alt` or `shift` with it |
| `alias hi "say hi %1"` | Make a command. `%1` is the first word after it, and `%*` all of them |
| `toggle`, `cycle`, `inc`, `reset` | Change a setting: `cycle fov 90 110`, `inc fov 5`, `reset fov` |
| `sv_gamespeed 0.5` | Have your own game go half as fast, or up to ten times as fast |
| `randmap` | Start any other level |
| `screenshot NAME`, `condump NAME` | Write a picture of the window, or all that the console said, to a file |

A key that begins with `+`, such as `+forward`, counts for as long as it's down. Some mods use `+use` and `+button3` to `+button8`. The mouse has `MOUSE1` to `MOUSE5`, `MWHEELUP` and `MWHEELDOWN`. [console](pkg/console/README.md#the-language) has the rest of the language, with `if`, `in` and `$fov`.

**What you change stays**: when you quit, the game keeps your keys, your aliases and the settings on this page, whether you changed them in the menu or typed `fov 110`. A few start afresh, such as `coop` and `sv_gamespeed`. `seta NAME VALUE` keeps any other setting too, and `saveconfig` writes all of it at once. If there's an `autoexec.cfg` among your saves or in the game's folder, it runs after the config.

**A config from another engine** works as far as we have its commands. It passes over what QuakeSpasm, Ironwail and FTEQW write there by themselves, and the console names the rest that we lack. `exec NAME` runs one. Some settings go by their other names too, such as `cl_alwaysrun`, `host_maxfps`, `vid_gamma` and `show_fps`.

## The view

| Setting | Default | |
|---|---|---|
| `vid_fullscreen` | 0 | 1 fills the screen |
| `vid_width`, `vid_height` | 1152, 720 | The size of the window, in points. It opens in the size that you left it with |
| `vid_renderer` | | Who draws the level: `metal` or `gl` is the graphics card, and `sw` the processor. Without a value it's the card on a Mac, and the processor on Linux |
| `r_renderscale` | 1 | How many pixels to draw for each of the window's, across and down, from 0.1 to 2 |
| `vid_multisample` | 0 | 2 or 4 smooth the edges, if the card draws |
| `gl_texture_anisotropy` | 1 | Up to 16, for clear floors far away, if the card draws |
| `gl_texturemode` | nn | `nn` has sharp texels, `ll` smooth ones, and `nll` sharp ones near by. [render](pkg/render/README.md#smooth-textures) has them all |
| `cl_maxfps` | 0 | How many pictures a second at most. 0 is as many as the display shows |
| `gamma`, `contrast` | 0.7, 1.3 | How bright it is. Below 1, `gamma` makes the dark parts brighter. `contrast` multiplies all of it |
| `fov` | 90 | How many degrees a picture of 4 by 3 shows from left to right. A wider one shows more |
| `fov_adapt` | 1 | At 0, `fov` goes for the whole width of any picture |
| `zoom_fov` | 30 | The same while you look closer with `+zoom` or `togglezoom` |
| `chase_active` | 0 | 1 looks at you from behind |
| `chase_back`, `chase_right`, `chase_up` | 100, 0, 16 | Where that camera is |
| `crosshair` | 1 | 1 is a cross, 2 a dot and 0 nothing |
| `crosshaircolor`, `crosshairalpha`, `scr_crosshairscale` | 0xffffff, 1, 1 | Its colour, how solid it is, and its size |
| `r_drawviewmodel` | 1 | Your weapon. 0 hides it, and between 0 and 1 you can look through it |
| `r_viewmodel_fov` | 90 | The field of view for the weapon, whatever `fov` is. 0 is as `fov`, and so is `cl_gun_fovscale 0` |
| `cl_gun_x`, `cl_gun_y`, `cl_gun_z` | 0 | How far the weapon is moved to the right, up and ahead |
| `r_enhancedmodels` | 1 | Whether to show the re-release's newer models, if the game has them |
| `lang` | | The language of the re-release's texts: `en`, `fr`, `de`, `it`, `ru` or `es`. Without a value it's the system's |

**What moves the view:**

| Setting | Default | |
|---|---|---|
| `cl_bob`, `cl_bobcycle`, `cl_bobup` | 0.02, 0.6, 0.5 | How far you bob as you walk, how many seconds two steps take, and how much of that is on the way up. `cl_bob 0` keeps the view level |
| `cl_rollangle` | 2 | How many degrees the view tilts as you step to the side |
| `v_gunkick` | 2 | How your shots kick the view: 0 not at all, 1 at once as in Quake, and 2 smoothly |
| `v_kickpitch`, `v_kickroll`, `v_kicktime` | 0.6, 0.6, 0.5 | How far a hit throws your head, up or down and to the side, and for how many seconds |
| `r_waterwarp` | 1 | How far the view sways under water. 0 keeps it still |
| `v_idlescale` | 0 | How much the view sways while you stand |

**What it shows:**

| Setting | Default | |
|---|---|---|
| `r_dynamic` | 1 | Whether shots, rockets and explosions light up what's around them |
| `r_flatlightstyles` | 0 | 1 keeps the lamps of a level from flickering: each is as bright as it is on average |
| `gl_flashblend` | 0 | 1 shows those lights as balls instead, as the first GLQuake did |
| `r_shadows` | 0 | How dark the shadow under a monster or an item is, from 0 to 1 |
| `r_noshadow_list` | bolts and lasers | Models without one, with commas between their names |
| `r_particles` | 1 | 0 leaves out sparks, blood, smoke and trails |
| `r_lerpmodels`, `r_lerpmove` | 1 | 0 has models go from pose to pose, or from step to step, at once as in the first Quake |
| `r_nolerp_list` | | Models that always do, with commas between their names |
| `gl_overbright` | 1 | Whether light can make a wall brighter than it was painted |
| `gl_fullbrights` | 1 | Whether some colours shine in the dark, such as lamps and eyes |
| `r_fastsky` | 0 | 1 gives the sky one colour |
| `r_skyfog` | 0.5 | How much of the sky a level's fog hides |
| `r_wateralpha` | 1 | How much water hides, from 0 to 1, in levels that are made for it and don't say it themselves |
| `r_slimealpha`, `r_lavaalpha`, `r_telealpha` | 0 | The same for slime, lava and teleporters. 0 is as `r_wateralpha` |
| `gl_polyblend`, `gl_cshiftpercent` | 1, 100 | Whether the view gets a tint under water, after a hit and with powers, and how strong that is |
| `gl_cshiftpercent_contents`, `gl_cshiftpercent_damage`, `gl_cshiftpercent_bonus`, `gl_cshiftpercent_powerup` | 100 | The same for each kind alone: under water, after a hit, for what you pick up, and with powers |
| `con_notifytime`, `scr_centertime` | 3, 2 | How many seconds a message stays, and a text in the middle |
| `scr_showfps`, `scr_showspeed` | 0 | 1 shows how many pictures there are in a second, or how fast you go |
| `scr_clock` | 0 | 1 shows the time in the level, and 2 the time of day |

**How you move:**

| Setting | Default | |
|---|---|---|
| `cl_run` | 1 | 0 walks, and Shift runs |
| `cl_forwardspeed`, `cl_sidespeed`, `cl_upspeed` | 400 | How fast you run, in units a second. Walking is half of that. Up to 200 it's how fast you walk, and running is twice that, as Quake's old configs have it |
| `cl_backspeed` | | The same for walking back. Without a value it's as fast as ahead |
| `cl_yawspeed`, `cl_pitchspeed` | 140, 150 | How fast the keys turn you, and look up and down, in degrees a second |
| `cl_minpitch`, `cl_maxpitch` | -89, 89 | How far up and down you can look. In Quake it's -70 and 80 |

## The status bar

| Setting | Default | |
|---|---|---|
| `viewsize` | 100 | 110 hides the row with the weapons, and 120 the whole bar. `+` and `-` change it |
| `cl_sbar` | 1 | 1 has the bar below the level, 2 lets the level show through its ground, 0 leaves out the ground, and 3 has names and numbers instead of pictures |
| `scr_sbaralpha` | 0.75 | With `cl_sbar 2` and in most mods, how solid the ground is |
| `scr_sbarscale`, `scr_menuscale`, `scr_conscale` | 0 | How many pixels a texel is wide in the bar, in the menu, and in the console and messages. 0 goes by the size of the window |
| `scr_consize`, `scr_conalpha`, `scr_conspeed` | 0.5, 0.9, 2000 | How much of the window the console takes, how solid it is, and how fast it comes. At 0 it's there at once |

### A mod's own bar and view

Many mods draw the bar themselves, or the whole view, with a program called `csprogs.dat`. `cl_nocsqc 1` goes back to ours, from the next level on. A terminal can't show what these programs draw.

In a game on another machine, your own `csprogs.dat` runs. If the server counts on another one, yours only draws the bar. With `cl_download_csprogs 1`, or **Run their programs** in the menu, the server's program comes and runs instead. The default is 0, since it's code from somebody you may not know. [qcclient](pkg/qcclient/README.md#what-it-cant-do) says what such a program can't do.

## Sound and music

| Setting | Default | |
|---|---|---|
| `volume`, `bgmvolume` | 0.7, 0.3 | How loud the sounds and the music are, from 0 to 1 |
| `ambient_level`, `ambient_fade` | 0.3, 100 | How loud water and wind are, and how fast that changes as you walk |
| `snd_waterfx` | 1 | How much water muffles the sounds, from 0 to 2 |
| `s_mixahead` | 0.05 | How many seconds of sound are ready ahead of time, from 0.02 to 0.3. More helps if it stutters |
| `s_inactive` | 0 | 1 plays on while another window is in front |

The music is in `id1/music`: `track02.ogg` or `track02.mp3` and so on, as the re-release has it. Without those files there's no music. A mod's own files come first. Hexen II's MIDI music plays on a Mac, and elsewhere only [from recordings](pkg/play/README.md#differences).

| Command | |
|---|---|
| `music 4`, `music 4 6` | Play a track over and over, or one and then the other. A name such as `boss` works too |
| `stopmusic`, `music_pause`, `music_resume` | Stop it, hold it, and go on. `cd play 4`, `cd stop` and the like work as well |
| `play misc/talk`, `stopsound`, `soundlist` | Play a sound, end all of them, and list those that the game has read |

## Quake II and Half-Life

Their levels open too, but only to look around in. There are no monsters and no weapons. You walk, swim, climb and crouch, doors open, lifts move, and the way out leads to the next level. [wander](pkg/wander/README.md) has the list.

`./bqwindow base1.bsp` shows a file from anywhere. `basedir DIR` takes a folder that has `baseq2` or `valve` in it, and then **Levels** and **Mods** have what's there. Without the game's textures the walls are chequered.

We tried the free demos of both, and not the full games.

## For those who make levels

These help you look at a level. No config keeps the settings, and they do nothing while somebody else is in the game.

| Setting | |
|---|---|
| `r_fullbright 1`, `r_lightmap 1` | No light, or only the light |
| `r_drawworld 0`, `r_drawentities 0` | Leaves out the level, or all that's in it. `r_drawentities 2` leaves out only doors and other parts of the level, and 3 shows only those |
| `r_novis 1` | Draws what the table of visibility hides. What shows up then was wrongly left out |
| `r_showtris 1` | Draws the edges of all that's drawn, through walls too. With 2, walls hide them |
| `r_showbboxes 1` | Draws the box of each entity: red if it stops others, green if something happens when it's touched, and blue otherwise |
| `r_speeds 1`, `host_speeds 1` | Shows how much there is in a picture, and how many milliseconds it takes. Only in bqwindow |
| `scr_ofsx`, `scr_ofsy`, `scr_ofsz` | How far the camera is ahead of your eyes, to their right and above them |

| Command | |
|---|---|
| `viewpos`, `setpos X Y Z` | Say where you are, and go there |
| `pointfile` | Shows the way to a leak, from the file that [bqbsp](apps/bqbsp/README.md) leaves beside the level |
| `fog 0.03 0.5 0.4 0.3`, `sky NAME` | Change the fog and the sky until the next level |
| `edicts`, `edict 12` | List what's in the level, or all fields of one entity |
| `entities` | List what the game shows to you: number, model, frame and place |
| `profile` | Count what the functions of the game's program do. The second time, it lists the busiest. `profile off` ends that |
| `developer 1` | Show what the program says to its developers |
| `host_framerate 0.05` | Have each frame of the game take so long, whatever the clock says |
| `path` | List the folders and archives that the game is read from |

### Textures and models of your own

A picture in the game's folder `textures` takes the place of the texture with its name. In `textures/e1m1` it does so in `e1m1` only. It can be a PNG, TGA or JPEG of any size. `#` stands for the `*` of water. Beside it, these work too:

| File | |
|---|---|
| `NAME_glow`, `NAME_luma` | What shines in the dark |
| `NAME_norm`, `NAME_bump` | Which way each texel faces, or how high it is. It makes a wall look carved |
| `NAME_gloss` | What shines when light falls on it |

The last three only show in levels that say where their light comes from. `bqlight LEVEL --lux` writes that into a `.lux` file.

`progs/ogre.mdl_0.png` takes the place of the first skin of `progs/ogre.mdl`. An `.md3` or `.iqm` names its pictures itself, or in a text beside it, such as `progs/ogre.md3_0.skin`.

## For those who write mods

Save a file of your code, and the game that you play goes on with it, in bqwindow and in bqclient. The repository has [an example](README.md#live-code) that needs no game files.

```bash
./bqwindow -game mymod --live mymod/src/progs.src +map start
```

The console says how long it took: `progs.dat: compiled in 5.7 ms, moved in 2.1, shown 38.3 after the save`. If there's a mistake, it shows in a corner until it's gone, and the game goes on as it was. The compiler's warnings are in the console: all of them at first, and after a change only those that a file has more often than before.

| Command | |
|---|---|
| `live` | Start with the `progs.src` in the folder that you're in, or in the game's folder, or in its `src`, `qc` or `source` |
| `live FILE` | Start with this one. It takes [what `bqcc` takes](apps/bqcc/README.md): several files, a folder with a game in Blood, and options such as `-O2` |
| `live off` | Leave the game as it is now |

- **The level goes on where it was**, and [each thing in it](pkg/qcserver/README.md#another-program-while-it-runs) with what it was doing. What a spawn function sets counts from the next level on, or after `restart`.
- **A `csprogs.dat` or a `menu.dat` works the same way.** If a new `csprogs.dat` draws the view and the old one didn't, or the other way round, it starts anew.
- **A level's own file** needs a `progs.dat` beside it if you have no game, or one that `--program` names. The live code then takes its place.
- **Nothing is written.** When you're done, compile the program with [bqcc](apps/bqcc/README.md).
- **Those who play from other machines** get the game's new code too, but not the `csprogs.dat`.

## The command line

| Option | |
|---|---|
| `LEVEL` | A name, a `.bsp` file, or `PAK:maps/NAME.bsp` |
| `--basedir DIR` | The folder that has `id1` or `data1` in it. No other counts then |
| `--game NAME` | A mod or a mission pack. If one needs another, name both, and the last counts most |
| `--program FILE` | Another `progs.dat` than the game's, such as one that you have just compiled |
| `--live FILE` | [A `progs.src`](#for-those-who-write-mods), or a folder of Blood files, to compile and to go on with after each change. In quotes, it can have options of `bqcc` after it: `--live "progs.src -T fte"` |
| `--command TEXT` | A console command that runs before the game starts, such as `skill 2`. You can give several |
| `--saves DIR` | Where saves and settings go |

What launchers write for other engines works too: `-basedir`, `-game`, `-hipnotic`, `-rogue`, `-quoth`, and `+COMMAND` with its words.

| Option | |
|---|---|
| `-fullscreen`, `-window` | Fill the screen or don't, from now on |
| `-nosound`, `-nomusic`, `-nomouse` | Do without it this time. `-nocdaudio` and `-noextmusic` are the same as `-nomusic` |
| `-listen 4`, `-port 26005` | Make room for so many players, and say where they join |
| `-nolan`, `-noudp` | Let nobody join |

Options about memory and the size of the window, such as `-heapsize`, do nothing. For `-dedicated` there's [bqserver](apps/bqserver/README.md).

The exit status is 0 after quitting, 1 if the game couldn't start or go on, and 2 with a wrong command line, or without a window or a terminal.
