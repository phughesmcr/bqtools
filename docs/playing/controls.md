[All pages](../README.md) / Playing

# Keys, mouse and menu

What the keys and the mouse do, and what the menu has. [Gamepads](gamepads.md) have a page of their own.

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
| Backspace | [Go back in time](saves.md#going-back-in-time) while it's down |
| Tab | Show the monsters, the secrets and the time, or who plays |
| `M` | Show [the map](picture.md#the-map): over the view, then in its corner, then not at all |
| `T`, `Y` | Say something to everyone, or to your team |
| `+`, `-` | Show less of the status bar, or more |
| F12 | Take a picture of the window |
| Pause | Hold the game |
| `?` | List the keys |
| `` ` `` or Shift and Escape | Open [the console](../reference/console.md) |
| Escape | Open the menu. A game with a program of its own can use the key for something else, and then [it takes a second](#the-menu) |
| Alt and Enter | Fill the screen, or go back to the window |

[Hexen II](other-games.md#hexen-ii) and [gamepads](gamepads.md) have tables of their own.

The number pad's keys are the same to the window as the others with their signs, so they can't do something of their own. In [a browser](browser.md) they can, as `KP_INS` and so on.

Keys go by their place, and the table names them as on a US keyboard. On a French one, `W` `S` `A` `D` are the keys with `Z` `S` `Q` `D`. In the console and in the chat, each key types what it says.

The game waits while the menu, the console or the list of keys is open, and while another window is in front. `cl_inactive 1` lets it go on behind other windows. It never waits while somebody plays from another machine.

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

## The menu

The arrows, Enter and Escape work in it, and so do the mouse and a gamepad. Left and Right change a setting.

- **Single player** has a new game, your saves, and **Levels** with every level of the game by its name. Type a part of a name to find one. While you play, **Restart level** takes you to its start. **Recordings** [records and plays](saves.md#recordings).
- **Multiplayer** joins a game, opens one of your own, and has your name and colours. **Another player** adds somebody [at this screen](hosting.md#several-at-one-screen).
- **Mods** lists the mods and mission packs beside your `id1`, and [Horde](start.md#if-you-have-no-quake), and changes to one.
- **Options** has a page each for the keys, the mouse and gamepad, the picture, the view, the status bar, sound and the game. The foot of a page names the setting for [the console](../reference/console.md). What you change is kept, until you choose "Reset to defaults".
- On the page of keys, Enter waits for a new key, and Backspace takes all keys from a line. A line has three at most.

A mod can bring a menu of its own, in a `menu.dat`. Escape opens that one first, and Escape there leads back to the game. `menu_main` in the console opens ours, and `forceqmenu 1` in the config always does.

A game can also have a menu in its program for the player's side, `csprogs.dat`, and keep Escape for that. Hold Escape for a second there to open ours, or the menu button of a gamepad. That works whatever the program does. A program from a server can't keep the key.

Without a level, the game's own recordings play behind the menu. `cl_startdemos 0` turns them off.
