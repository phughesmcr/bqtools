# bqwindow

Plays Quake and [Hexen II](#hexen-ii) in a window. The game itself is a library, [play](../../pkg/play/README.md), and this is the window: its keys, and what it shows around the view. Blood's own [ui](https://github.com/anomalyco/blood/tree/main/pkg/ui) opens it and draws the text.

```bash
blood build bqwindow.main
./bqwindow
```

It finds Quake by itself and opens with the menu. `./bqwindow e1m1` starts right on a level, and `./bqwindow -game quoth` or `-hipnotic` with a mod or a mission pack. [bqclient](../bqclient/README.md#starting-it) says where it looks and which options there are, and plays the same games in a terminal. Saves and configs are the same too, so you can go on in the other one.

The exit status is 0 after quitting or closing the window, 1 if the game couldn't start or go on, and 2 if there can't be a window or with a wrong command line.

It's made on a Mac, and it runs [on Linux](#on-linux) too.

## Full screen

Alt and Enter fill the screen, or give the game its window back. So does `vid_fullscreen 1`, which is in the options too. The system's own button for that works as well, and the setting follows it.

The window opens in the size that you left it with. `vid_width 1600; vid_height 900` in the console changes that, in points and as far as the screen has room. The text and the console grow with a window that's larger than at first. Where the window was isn't kept, as `ui` has no way to ask.

## An app to double-click

```bash
sh apps/bqwindow/app.sh
```

On a Mac this makes `bqtools.app` in the folder that you're in, with [our icon](../../assets/icon.svg). It needs nothing but Blood. Move the app where you like: into `Applications`, or beside `id1`, whose Quake it then takes first. Apple hasn't signed it, so a Mac that got it from elsewhere warns before the first start. Open Anyway in System Settings, under Privacy & Security, starts it all the same. If you build it yourself, there's no warning.

On Linux it takes [what the window is built with](#on-linux), and makes an archive such as `bqtools-0.1.0-linux-x86_64.tar.gz`. It has the program, the icon, the licences and an entry for the desktop's menu. This installs it for you alone, and with `sudo` and `/usr/local` it's there for everyone:

```bash
mkdir -p ~/.local
tar -xzf bqtools-*-linux-*.tar.gz -C ~/.local
```

To get rid of it, delete the files that `tar -tzf` lists. Another computer needs the same kind of processor, a Vulkan driver, and for an archive made on Ubuntu 24.04 glibc 2.38 or later. The other libraries are on most desktops. On an Ubuntu without a desktop, these did:

```bash
sudo apt install libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6 \
  libvulkan1 mesa-vulkan-drivers libx11-6 libxi6 libxfixes3 libasound2t64 libasound2-plugins
```

## Mouse and keys

The mouse turns your head. The game takes it when it starts, and lets it go for the menu, the console and the list of keys, or when you go to another window. Move the pointer over the game to give it back. So to resize the window, open the menu first.

The turn goes by what the mouse itself counts, without the system's acceleration: 0.022 degrees for each count at `sensitivity 1`, as in other engines with raw input. A Mac's trackpad and Magic Mouse keep the acceleration.

The keys go by their place, and the table has what a US keyboard types there. On a French keyboard, `W` `S` `A` `D` are the keys with `Z` `S` `Q` `D`, and `bind w` is for the one with `Z`. In the console, each key types what it says.

| Key | What it does |
|---|---|
| `W` `S` `A` `D`, Up and Down | Walk. The middle button goes forward too |
| Left and Right | Turn |
| Page Up and Page Down | Look up and down. Walking a few steps levels your head again, unless the mouse moved it last |
| End | Look straight ahead |
| Space or Enter, or the right button | Jump, or swim up |
| `Z` | Swim down |
| `F`, Ctrl or a click | Fire |
| `1` to `8` | Choose a weapon |
| Wheel | The next weapon, or the one before |
| `R` | Switch between running, which the player does at first, and walking |
| Shift | The other of the two while it is down |
| F6 and F9 | Save the game, and go back to that |
| Tab | Show the monsters, the secrets and the time while it's down, or who plays |
| `T`, `Y` | Say something to everyone, or to your team |
| `+` and `-` | More of the level, or more of the status bar |
| `?` | Show the keys |
| `` ` `` or Shift+Escape | Open [the console](../bqclient/README.md#the-console) |
| Escape | Open [the menu](#the-menu) |
| `Q` | Quit, after a question |

The game waits while the menu, the list of keys or the console is open, and while another window is in front. If others play too, it never does. With `cl_inactive 1` it goes on behind other windows. The menu changes what most keys do, and `bind MOUSE1 +jump` in the console has a click do anything else. Some mods know more buttons, which are `+use` and `+button3` to `+button8`. The buttons are `MOUSE1` to `MOUSE5`, and the wheel is `MWHEELUP` and `MWHEELDOWN`. Command and V, or Ctrl and V on Linux, paste wherever you type. In the console, Command and C copy the line that you've begun, or without one all that the console has said. `scr_consize` and `scr_conalpha` are its height and how much it hides, and both are in the options.

| Setting | At first | |
|---|---|---|
| `sensitivity` | 3 | How far your head turns for a motion of the mouse |
| `m_yaw`, `m_pitch` | 0.022 | The same to the side, and up and down. With `m_pitch -0.022`, up is down |
| `freelook` | 1 | At 0, the mouse only looks up and down while `+mlook` has its key down. Without that it walks ahead and back, as in 1996 |
| `lookspring` | 0 | At 1 and with `freelook 0`, your head gets level as `+mlook` ends |
| `lookstrafe` | 0 | At 1, the mouse steps to the side instead of turning while `+mlook` is down |
| `m_forward`, `m_side` | 1, 0.8 | How fast the mouse walks where it does, and steps to the side |
| `in_windowed_mouse` | 1 | At 0, the game leaves the mouse alone |
| `nomouse` | 0 | At 1, the same until you quit, as with `-nomouse` |

## A gamepad

Plug one in and play. These are its buttons at first, by [their names in `bind`](../../pkg/gamepad/README.md#the-buttons), and the menu changes them like keys:

| Button | What it does |
|---|---|
| Left stick, right stick | Walk, and look around |
| `GP_RTRIGGER` | Fire |
| `GP_LTRIGGER`, `GP_A` | Jump, or swim up |
| `GP_B` | Swim down |
| `GP_RSHOULDER` | The next weapon |
| `GP_LSHOULDER` | Show [the wheel of weapons](#the-wheel-of-weapons) while it's down. A tap takes the weapon before this one |
| `GP_DPAD_UP`, `_RIGHT`, `_DOWN`, `_LEFT` | The rocket launcher, the lightning gun, the nailgun and the double-barrelled shotgun |
| `GP_LTHUMB` | Walk while it's down |
| `GP_RTHUMB` | Look straight ahead |
| `GP_VIEW` | Show the monsters, the secrets and the time |
| `GP_MENU` | Open the menu. That can't be changed |

In the menu, the d-pad or the left stick goes up and down, `GP_A` is Enter, `GP_B` goes back, and `GP_X` takes the keys from a line.

| Setting | At first | |
|---|---|---|
| `joy_sensitivity_yaw`, `joy_sensitivity_pitch` | 240, 130 | How fast a stick turns your head at the most, in degrees per second |
| `joy_deadzone` | 0.175 | How far a stick moves before it counts, from 0 to 1 |
| `joy_invert` | 0 | At 1, up is down |
| `joy_swapmovelook` | 0 | At 1, the right stick walks and the left one looks |
| `joy_rumble` | 0.5 | How strongly the pad shakes, from 0 to 1 |

The pad shakes when you're hit, when you shoot, and when something explodes near by. It does so only if you used it after the mouse and the keyboard, and not while it lies on the table.

Nobody has tried this with a real gamepad yet, only with made reports. So nobody has felt how strong 0.5 is.

### The wheel of weapons

All your weapons show in a ring for as long as the button is down. Point at one with the stick that looks around, and let go. You still walk meanwhile, and the game goes on. It works with the mouse too, if you give it a key: `bind MOUSE3 +weaponwheel`, or **Choose a weapon** in the menu's list of keys.

The games of the 2021 re-release say in `wwheel.txt` what's on their wheel, and so can a mod. For any other game it's Quake's own weapons and those of the two mission packs, but for the proximity mines, which share a key with the grenades. Hexen II has no wheel, so there `GP_LSHOULDER` always takes the weapon before.

### When the game asks something

The 2021 re-release's Capture the Flag asks which team you want. **New game** in the multiplayer menu turns that on, and so does `teamplay 1027` in the console. Press the digit of an answer. Or go to it with the arrows, the mouse's wheel, the d-pad or the left stick, and take it with Enter, `GP_A` or whatever fires. You stand still until then. `impulse 100` in the console asks you again. Above the right end of the status bar is how often each side has taken the flag of the other, and where the flags are: at home, taken or dropped. A white line is around your side.

## The menu

Escape opens it. The arrows, Page Up and Page Down, Enter and Escape get you around, and so do the mouse and its wheel. Left and Right change a setting, or drag its slider. It has the game's own pictures and letters, or plain text for a game without those.

Without a level, the menu lies over the game's own [recordings](../bqclient/README.md#recordings), as in Quake, or over its title if it has none. `cl_startdemos 0` turns them off. `disconnect` in the console leads back there. The window also opens with the title if the first level is a large one, and says that it loads after a quarter of a second. On an M4 Pro the window takes 0.15 seconds to open, and the levels of Quake are in its first picture. `ad_sepulcher` of Arcane Dimensions comes half a second later.

- **New game** starts with the level `start`, or with an episode if the game has some. A game without either begins on the level that you named.
- **Multiplayer** has the games with others. [More on that](#with-others) is below.
- **Levels** has every level of the game, with the name that its maker gave it. Type a part of either to find one, and Escape to see all again. Then choose how hard it should be.
- **Mods** has the mods and mission packs beside your `id1`, for each Quake that it found, and changes to the one that you choose.
- **Save** has twelve places, `s0` to `s11`. **Load** has the newest save first, and also those that you made with F6 or in the console, and [those that the game makes by itself](../bqclient/README.md#saves-and-the-config).
- **Options** has a page for each thing: the mouse and gamepad, the picture, the view and your weapon, the status bar and text, sound, and the game. The end of a page says what the setting is called in the console. **Reset to defaults** asks first. `menu_options` opens such a page too, with `mouse`, `picture`, `view`, `hud`, `sound`, `game` or `reset` after it.
- **Keys**: Enter waits for a new key, and Backspace takes all keys from a line. A line has three at most.
- What you change there goes into your config as you leave the page, along with what you changed in the console. So the next game has it too, and so has `bqclient`.

Some mods have a menu of their own, a `menu.dat`. Escape opens that first, and Escape leads out of it again. `menu_main` opens the one here, and so does Escape in the mod's if there's no level. `forceqmenu 1` in the config goes without the mod's. We tried those of Nuclide and of FTEQW's base game.

Without any Quake the menu says how to get one, and looks again when you have.

The commands `menu_main`, `menu_single`, `menu_newgame`, `menu_multiplayer`, `menu_join`, `menu_host`, `menu_setup`, `menu_maps`, `menu_mods`, `menu_load`, `menu_save`, `menu_options`, `menu_keys` and `menu_quit` open its pages, `closemenu` closes it, and `togglemenu` does either.

## Hexen II

If there's no Quake on the computer, the window starts with Hexen II or its free demo. If there is, `./bqwindow --basedir DIR` takes the folder that has `data1` in it, and so does `basedir DIR` in the console. The mission pack Portal of Praevus is `-game portals`.

**New game** asks for a class first, and then how hard it should be. `playerclass 3` before `map` does it in the console, with 1 for the paladin, 2 for the crusader, 3 for the necromancer, 4 for the assassin and 5 for the mission pack's demoness.

These keys are different at first:

| Key | On a gamepad | What it does |
|---|---|---|
| `1` to `4` | | Choose a weapon |
| `Z` or `C` | `GP_B` | Crouch, or go down in water and while flying |
| Space | `GP_A` | Jump, or go up there |
| `[` and `]` | `GP_DPAD_LEFT`, `_RIGHT` | Choose an artifact |
| `E` or Enter | `GP_DPAD_UP` | Use it |
| `\` | | Drop it |
| Tab | `GP_VIEW` | Show the lower half of the bar while it's down: your class, your armour and your rings |
| `X` | `GP_DPAD_DOWN` | Show your puzzle pieces while it's down |
| `O` | | Show the tasks of the mission pack while it's down |

The commands behind them have the names of the original: `invleft`, `invright`, `invuse`, `+showinfo`, `+showdm`, `+infoplaque` and `+crouch`.

You can play it [with others](#with-others), [at one screen](#at-one-screen) or over a network. Each has a class of their own, which **Setup** and **New game** in the multiplayer menu ask for. A class that you change during a game counts from the next one that you start or join. In the console it's `playerclass`, or `p2_cl_playerclass 2` for the second player at a screen. Others need this game or FTEQW to join, and you can join [bqserver](../bqserver/README.md#a-server-to-play-on) and whoever else plays it here. FTEQW's own servers haven't been tried. A key does something only once the server has heard of it, so a server far away feels slow. A [recording](../bqclient/README.md#recordings) of Hexen II has all that you see but the numbers of your class: your mana, your artifacts and your puzzle pieces.

The levels of a hub stay as you left them, and a saved game has them all.

Scripts took each of the four classes through the demo from November 1997 to its end, jumping from one puzzle to the next. We don't have the whole game or the mission pack, so nobody has tried those here. Its music plays on a Mac, and on Linux only [from recordings](../../pkg/play/README.md#differences), and there's no game with others.

## Quake II and Half-Life

Their levels open too, to look around in. `./bqwindow base1.bsp` shows a file from anywhere, and `--basedir DIR` or `basedir DIR` in the console takes a folder that has `baseq2` or `valve` in it. Then **Levels** and **Mods** in the menu have what's there, and call it "to look around in".

It's not the game: there are no monsters, no weapons and nothing to do. But you walk, swim, climb ladders and crouch with `Z`, doors open as you come near, lifts take you along, and the way out leads to the next level. A click breaks what breaks in the game. [wander](../../pkg/wander/README.md) has the list.

A level looks for its textures and its sky beside it, and then in the first folder of its game that was found. Without them the walls are chequered.

We tried the free demos: all three levels of Quake II's from 1997, and the ten of Half-Life's, which is called Uplink. Walls, light, skies, water, glass and fences look the same with the graphics card and without. In Uplink all ladders lead up, the lifts and the railway car take you along, and the ways between levels that we took lead to the right place. Its marks on walls, glows, beams and everything that's a model, such as people and lamps on a table, aren't drawn. In neither game have we tried the full version.

## Recordings

`record`, `stop`, `playdemo` and the keys that go back and ahead work [as in bqclient](../bqclient/README.md#recordings). While one plays, the mouse is free.

## With others

**Multiplayer** in the menu has three pages:

- **Join a game** lists the games on your network at home, with their players, their level, and how many milliseconds away they are. Enter joins one. For a game elsewhere, type its address on the first line, or paste it, and press Enter. **Master** takes the address of a master server of QuakeWorld, and Enter there lists the games that it knows. bqwindow has no address of one, and asks nobody outside of your home until you do that. Both addresses stay for the next time. **Get missing files** lets servers give you [levels that you don't have](../bqclient/README.md#missing-levels).
- **New game** opens one of your own, in which you play too. Choose where it begins, for how many it is, and whether you play together or against each other. Then the others find it on their first page.
- **Setup** has your name, and the colours of your shirt and trousers.

Its line **Another player** has somebody join [at this screen](#at-one-screen).

`T` and `Y` talk to everyone or to your team, and Tab shows who plays, in which colours, and with teams on which side. The console can do all of that as well, and it works [as in bqclient](../bqclient/README.md#with-others). There's also how one key [tells your team](../bqclient/README.md#talking-to-your-team) where you are and how much health you have.

## At one screen

Up to four can play in one window, together or against each other, and guests from the network can join them. Whoever has a gamepad that nobody uses yet presses its menu button, `GP_MENU`, and is in the game. If the game has no room for more than one, a page asks whether the level may start again. **New game** in the multiplayer menu starts with as many as **Players here** says.

- **The keyboard and the mouse are the first player's.** So is the first gamepad that somebody uses, until another player needs it. All others need a gamepad each, and the window says so to whoever lacks one.
- **Two sit side by side**, or one above the other in a window that isn't wider than 4 to 3. Of three, the first has the upper half. Each has a view, a status bar, messages, a crosshair and a list of who plays, all to the size of their part. The end of a level is there once for all.
- **The menu belongs to whoever opens it**, and the keyboard with it, until it's closed. The game waits for everyone then, unless there are guests.
- **Name, colours, `fov`, running, and the settings of the gamepad** are each player's own. Whoever opens **Setup** or **Mouse and gamepad** sees theirs. In the console, those of the others begin with their number, such as `p2_fov 100` or `p2_cl_name Ann`. What a button does is the same for all.
- **You hear what's near any of you**, each sound from the player who's nearest to it.
- **A saved game** has everyone who plays at this machine, and they are all back when you load it.

| Command | |
|---|---|
| `playalong` | One more player at this screen |
| `leave` | Whoever says it leaves the game. For the first player it's `disconnect` |
| `cl_splitscreen 1` | How many play here besides the first, from 0 to 3 |
| `p2 impulse 9` | Has the second player do something. There's `p1` to `p4` |

In somebody else's game there's room for one at each machine.

On an M4 Pro, with the graphics card in a window of 2304 by 1440 pixels, four in `e1m3` see 120 pictures a second like one. At the start of `ad_sepulcher`, the view takes 5 ms for one and 18 for four. In software it's 9 and 37. Nobody has played this with real gamepads yet.

## The view

On a Mac, the graphics card draws the level, with [card](../../pkg/card/README.md). Elsewhere, or if the card can't, [render](../../pkg/render/README.md) does it in software and on every core. On Linux a card [can draw it too](#on-linux), but only if you ask for it. The two pictures are the same but for a pixel here and there. "Drawn by" in the menu, or `vid_renderer` in the console, says which of them you want. The menu has the lines about the card only where there is one. The game runs in 72 frames a second and the view goes on between them, as often as the display shows a new picture. So a key does something within a 72nd of a second, and shows a 72nd later.

Nearly all [settings of bqclient](../bqclient/README.md#the-view) work here as well, such as `fov`, `gamma`, `contrast` and `gl_texturemode`, for smooth textures. These are different:

| Setting | At first | |
|---|---|---|
| `r_renderscale` | 1 | How many pixels to draw across and down for each of the window's, from 0.1 to 2. Below 1 is faster, and above 1 has smoother edges |
| `vid_renderer` | | Who draws the level: `metal` is the graphics card, `sw` the processor, and nothing the card of a Mac, or the processor on Linux. FTEQW's other names, such as `gl` and `vk`, stand for the card too, and the console says why if it can't. A change shows at once |
| `vid_multisample` | 0 | With 2 or 4, the graphics card finds out that many times in each pixel what is in it, so edges are smooth. QuakeSpasm's name for it, `vid_fsaa`, works too |
| `gl_texture_anisotropy` | 1 | Up to 16. How much of a floor or a wall that you see at a flat angle the graphics card puts into each pixel. So what is far away on it stays clear |
| `cl_maxfps` | 0 | How many pictures a second at most. 0 is as many as the display shows |
| `crosshair` | 1 | What marks the middle of the view, where a shot goes: 1 is a cross, 2 a dot, and 0 nothing |
| `crosshaircolor` | 0xffffff | Its red, green and blue, as `0x00ff00` or as `0 255 0` |
| `scr_crosshairscale` | 1 | How much larger it is than usual |
| `crosshairalpha` | 1 | How much it hides, from 0 to 1 |
| `scr_consize`, `scr_conalpha` | 0.5, 0.9 | How much of the window the console takes, and how much it hides of what's behind it |
| `scr_conspeed` | 2000 | How fast the console comes down and goes up. 320 is the whole window in a second, and at 0 it's there at once |
| `scr_showfps` | 0 | 1 shows how many pictures there are in a second, in the lower right corner |
| `scr_showspeed` | 0 | 1 shows how fast you go, in units per second |
| `scr_clock` | 0 | 1 shows how long you have been in the level, and 2 the time of day |
| `lang` | | The language of the re-release's texts: `en`, `fr`, `de`, `it`, `ru` or `es`. Without one it's that of the system's `LANG`, which an app that starts from the Finder doesn't get |
| `host_speeds` | 0 | 1 shows how many milliseconds a picture takes, and what for |
| `r_speeds` | 0 | 1 shows how much there is in it: faces of the level that no table says are out of sight, models with their triangles, particles and lights. It's for those who make levels, and does nothing while somebody else is in the game |

There's no `vid_vsync`: the system decides when a picture goes to the display. A config that sets it does no harm.

`F12` keeps a picture of the window, with all that shows, in the folder with your saved games. `screenshot NAME` in the console gives it a name.

While you stand still, only what moves is drawn again. Water, the sky and lights that flicker then go on 24 times a second, and not with each picture. The graphics card draws the whole picture anew, but only if something in it has changed. On an M4 Pro and a display with 120 pictures a second, that takes some 11% of one core at the start of `e1m1`, and 12% at the start of `start`, with a sky and two monsters in view. In software it's 14% and 65%. While the game waits, it's 1%.

`host_speeds 1` tells what a picture takes. On an M4 Pro, in a window of 2304 by 1440 pixels and turning all the time, it says in software 4 ms in `e1m1` and 15 at the start of `ad_tears` and `ad_sepulcher`, the largest levels of Arcane Dimensions: 2 or 3 for the game, 11 or 12 for the view, and the rest for the window.

If a level can't be drawn, because the game has no palette for example, the window says so and the console why. The same goes for a damaged model, and `togglemap`, which is on `M`, then shows the view without it.

## The status bar

It's the game's own, out of the pictures in its `gfx.wad`: armour, face, health, ammunition, weapons, keys, powers and runes. Those of the two mission packs have their own weapons and items on it. The end of a level and of an episode show the game's pictures too. Each texel is a whole number of pixels, so it all stays crisp.

Many mods draw the bar themselves, with a `csprogs.dat`. Then theirs shows, over all of the level, and at the end of a level their counts if they have any. Some draw the whole view, such as Top-Down Quake with its room from above. We tried Arcane Dimensions, Alkaline, Copper, Top-Down Quake and FTEQW's `csqctest`. `cl_nocsqc 1` goes back to the view and the bar here, from the next level on. If such a program fails, that happens at once, and the console says why.

In a game on another machine, your own `csprogs.dat` does all of that if it's the one that the server counts on. If it's another one, it only draws the bar. With `cl_download_csprogs 1`, or "Run their programs" in the menu, the server's own program runs instead. Our own servers can give it, and [FTEQW's can't talk to one here](../../pkg/qw/README.md#differences). At first it's 0, since that's code from somebody you may not know. It then runs with [less time, less memory and a copy of your settings](../../pkg/qcclient/README.md#what-it-cant-do), and writes files only into a folder of its own beside your saves. Escape always gets you to the menu.

| Setting | At first | |
|---|---|---|
| `cl_sbar` | 1 | 1 is the bar below the level. With 2 the level shows through its ground, and with 0 there's no ground. 3 has names and bars instead, with how many monsters and secrets there are |
| `scr_sbaralpha` | 0.75 | With `cl_sbar 2` and in most mods, how much the ground hides, from 0 to 1 |
| `viewsize` | 100 | At 110 the row with the weapons makes room for the level, and at 120 all of the bar. `+` and `-` change it |
| `scr_sbarscale` | 0 | How many pixels a texel of the bar is wide. 0 goes by the size of the window |
| `scr_menuscale` | 0 | The same for the menu and the pictures at the end of a level |
| `scr_conscale` | 0 | The same for what the game says, the console and the list of players |

A game without such pictures gets the names and bars.

## The sound

You hear where a monster is, water and wind around you, and the level's music. These are the settings:

| Setting | At first | |
|---|---|---|
| `volume` | 0.7 | How loud the sounds are, from 0 to 1 |
| `bgmvolume` | 0.3 | How loud the music is, from 0 to 1. At 0 it stops, and takes no time |
| `ambient_level` | 0.3 | How loud water and wind are, from 0 to 1 |
| `ambient_fade` | 100 | How fast those change as you walk. At 255, it takes a second from silence to the loudest |
| `snd_waterfx` | 1 | How much water, slime and lava muffle the sounds while your head is in them, from 0 to 2 |
| `s_mixahead` | 0.05 | How many seconds of sound are ready ahead of time, from 0.02 to 0.3. More helps if it stutters, and with less you hear a shot sooner |
| `s_inactive` | 0 | Whether you hear the game while another window is in front |
| `nosound`, `nomusic` | 0 | At 1, there's no sound or no music until you quit, as with `-nosound` and `-nomusic` |

If the game has a sound or a track that's missing or damaged, only the console says so.

The music is the files `music/track02.ogg` or `track02.mp3` and so on beside the game's PAKs, or in one. The re-release has them. For another copy of the game, put them into `id1/music` yourself. A mod can bring its own, which come first. The console has commands for them too:

| Command | |
|---|---|
| `music 4` | Play a track over and over. It can also be a name, such as `music boss` |
| `music 4 6` | Play it once, and then the other one over and over. With `-` for the other one, nothing follows |
| `music` | Say what plays |
| `stopmusic` | Stop it, until a level or the game wants another |
| `music_pause`, `music_resume` | Hold it, and go on from there. Another track ends the pause too |
| `cd play 4`, `cd loop 4`, `cd stop` | The same, as Quake had it: once, over and over, and not at all. `cd pause` and `cd resume` are there too |

These are about the sounds:

| Command | |
|---|---|
| `play misc/talk` | Play one, or several in a row of names |
| `stopsound` | End all that sound. A torch or a waterfall is back with the next level |
| `soundlist` | List those that the game has read, and how many seconds each takes. After a word, only those that start with it |

As in FTEQW, the music goes on while the menu or the console is open. It also does while the next level loads: a task reads that beside the window, which keeps the last picture and says so if it takes longer than a quarter of a second. On an M4 Pro the levels of Quake take some 0.03 seconds, and the largest of Arcane Dimensions, `ad_tears`, 0.55. Without the task that one stopped the window for 0.7 seconds, and the sound with it. Now the window never stops for more than 0.04, so the sound doesn't break off.

At 0.3 the music stays well below the sounds. At 1, the loudest tracks of the re-release are about as loud as a shot of your own.

## Differences

- **The game waits and is silent while another window is in front.** FTEQW goes on, with `s_inactive` at 1. A monster shouldn't get you while you answer a message.
- **A stick counts from where it leans to, not by each axis**, and it's slow near its middle. So small motions are exact, and slow ones don't snap to straight lines. FTEQW takes each axis by itself, and evenly. The speeds, the dead zone and the names of the settings are Ironwail's.
- **The first buttons of a gamepad are close to those of the 2021 re-release**, with the triggers for jumping and firing. In FTEQW the d-pad walks. Here it chooses weapons, since a stick walks better.
- **The wheel of weapons is on the left shoulder**, and in FTEQW on the right, which here still takes the next weapon. It shows only what you have, and no ammunition, since the bar has that. In the re-release's Dissolution of Eternity the axe has the lava nailgun's bit on the wheel by mistake. Here it has its own, so it's always there.
- **A gamepad shakes by what happens**: a hit, a shot or an explosion. FTEQW leaves that to a mod, and Ironwail goes by how loud the sound is, so a monster's roar shakes it too.
- **Gamepads find their players.** In FTEQW, each gets the next free number when it's first used, and `cl_splitscreen` says how many play. Here the menu button of one lets somebody in.
- **`cl_sbar` is 1 at first**, with the bar below the level as in Quake. FTEQW has 0. The names and bars of `cl_sbar 3` are only here.
- **`crosshair` has two marks.** FTEQW has many more. These grow with the window, and their dark edge shows on anything.
- **`lookstrafe` counts only with `+mlook`**, and that needs a key only with `freelook 0`. In FTEQW the mouse looks around as if `+mlook` were down from the start, so with `lookstrafe 1` it never turns you.
- **`sensitivity` is 3 at first**, as in Quake. FTEQW has 10.
- **There's no `m_filter` and no `m_accel`.** The first makes the view lag behind the mouse, and the second makes turns harder to learn.
- **`cl_maxfps` goes by the display at first.** FTEQW stops at 250 pictures a second.
- **Water muffles the sounds**, as in Ironwail. FTEQW does something like it only when it plays through OpenAL.
- **`scr_conspeed 0` has the console there at once.** In FTEQW it would never come.
- **`s_mixahead` is 0.05 at first**, so that a shot sounds sooner. FTEQW has 0.1.

Those of the console, the tints and the bar are in [play](../../pkg/play/README.md#differences), and those of the sound in [sound](../../pkg/sound/README.md#differences).

## On Linux

Blood's `ui` needs Clang 19 or later there, LLD, the headers of a few libraries, and `wgpu-native` 29, which draws with Vulkan. On Ubuntu 24.04:

```bash
sudo apt install clang-19 lld-19 unzip libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev
curl -fL "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-$(uname -m)-release.zip" -o /tmp/wgpu.zip
unzip /tmp/wgpu.zip -d /tmp/wgpu-native
sudo cp -r /tmp/wgpu-native/include/webgpu /usr/local/include/
sudo cp /tmp/wgpu-native/lib/libwgpu_native.a /usr/local/lib/
BLOOD_CC="$PWD/apps/bqwindow/cc.sh" blood build bqwindow.main
```

[cc.sh](cc.sh) calls Clang without a flag of Blood 0.0.23 that `ui`'s own code can't be built with. Once those packages are there, `blood test` wants it too. The headers have to be in `/usr/local` or `/usr`, as Blood takes none from elsewhere. With only the `.a` there, `wgpu-native` becomes part of the program.

These should be the packages of other systems. Nobody has tried them:

| System | Packages |
|---|---|
| Fedora | `clang lld unzip wayland-devel libxcb-devel libxkbcommon-devel freetype-devel harfbuzz-devel fontconfig-devel` |
| Arch | `clang lld unzip wayland libxcb libxkbcommon freetype2 harfbuzz fontconfig` |

These things differ from a Mac:

- **The window is one of X11**, and under Wayland one of Xwayland, since `ui` has no way to hold the mouse in Wayland itself.
- **A point is always one pixel**, so the picture is sharp on any screen, but the window opens small on one with many pixels to the inch. Fill the screen, or drag its edge.
- **Saves and configs are in `~/.local/share/bqtools`**, or in `bqtools` where `XDG_DATA_HOME` says.
- **A gamepad** is read from `/dev/input`, if [the system lets you](../../pkg/gamepad/README.md).
- **The processor draws the level at first.** `vid_renderer gl`, or "graphics card" in the menu, has the graphics card do it, with [gles](../../pkg/gles/README.md) and OpenGL ES 3. Nobody has tried that on a real card yet, only with Mesa's way to do without one.
- **A picture by `F12`** is drawn once more, as nothing can read the window itself.

We tried all of it but a gamepad and such a screen on Ubuntu 24.04 in a container: on Xvfb with Openbox and on Xwayland in Weston, with LibreQuake, a made mouse and keyboard, Mesa's Vulkan for the processor, and PulseAudio without a sound card. Nobody has tried it on a real desktop yet.

## What it doesn't do

- Music plays from Ogg Vorbis and MP3 files, and on a Mac from MIDI files.
- While you drag the edge of the window, the view keeps its size and the sound stops. The pointer is only free in the menu, so the game waits then anyway.
- There's no map from above.

## The files

| File | |
|---|---|
| [main.blood](main.blood) | The command line |
| [window.blood](window.blood) | The window, and the only code that touches it |
| [keys.blood](keys.blood) | What the window says about its keys, buttons and wheel, for the game |
| [aim.blood](aim.blood) | How the mouse turns the player's head |
| [pads.blood](pads.blood) | Which player has which gamepad. What it does, in the game and in the menu, is in [grip](../../pkg/grip/README.md) |
| [panes.blood](panes.blood) | Which part of the window each player has |
| [full.blood](full.blood), [size.blood](size.blood) | A full screen, or a window, and how large that is |
| [flow.blood](flow.blood) | When the next picture may go to the window |
| [canvas.blood](canvas.blood) | All pictures that the window shows, and which of them are new |
| [shot.blood](shot.blood) | A picture of the window, as a file |
| [sight.blood](sight.blood) | The views, as bytes for the window |
| [hearing.blood](hearing.blood) | What the player hears, for the speakers |
| [hud/](hud/hud.blood) | What shows over it: messages, [the status in names and bars](hud/status.blood), [text in the game's letters](hud/written.blood) and [the console](hud/console.blood) |
