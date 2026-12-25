# bqwindow

Plays Quake's levels in a window. The game itself is a library, [play](../../pkg/play/README.md), and this is the window: its keys, and what it shows around the view. Blood's own [ui](https://github.com/anomalyco/blood/tree/main/pkg/ui) opens it and draws the text.

```bash
blood build bqwindow.main
./bqwindow id1/pak0.pak:maps/e1m1.bsp
```

`MAP`, `--program`, `--command` and `--saves` are as in [bqclient](../bqclient/README.md), which plays the same games in a terminal. Saves and configs are the same too, so you can go on in the other one.

The exit status is 0 after quitting or closing the window, 1 if the game couldn't start or go on, and 2 if there can't be a window or with a wrong command line.

It's made on a Mac. `ui` also has windows for Linux, with [more to install](https://github.com/anomalyco/blood/tree/main/pkg/ui#readme), but nobody has tried this there yet.

## Keys

| Key | What it does |
|---|---|
| `W` `S` `A` `D`, Up and Down | Walk |
| Left and Right | Turn |
| Page Up and Page Down | Look up and down. Walking a few steps levels your head again |
| End | Look straight ahead |
| Space | Jump, or swim up |
| `Z` | Swim down |
| `F`, Ctrl or a click | Fire |
| `1` to `8` | Choose a weapon |
| `R` | Switch between running, which the player does at first, and walking |
| Shift | The other of the two while it is down |
| F6 and F9 | Save the game, and go back to that |
| Tab or `?` | Show the keys |
| `` ` `` or Shift+Escape | Open [the console](../bqclient/README.md#the-console) |
| `Q` or Escape | Quit, after a question |

The game waits while a question, the list of keys or the console is open. `bind MOUSE1 +jump` in the console has a click do something else, and the other keys change in the same way. Command and V, or Ctrl and V on Linux, paste into the console.

## The view

Each pixel of the window is one that [render](../../pkg/render/README.md) draws, in software and on every core. The game runs in 20 frames a second and the view goes on between them, as often as the display shows a new picture.

Nearly all [settings of bqclient](../bqclient/README.md#the-view) work here as well, such as `fov`, `gamma` and `contrast`. These are different:

| Setting | At first | |
|---|---|---|
| `r_renderscale` | 1 | How many pixels to draw across and down for each of the window's, from 0.1 to 2. Below 1 is faster, and above 1 has smoother edges |
| `cl_maxfps` | 0 | How many pictures a second at most. 0 is as many as the display shows |

On an M4 Pro, each picture of a window of 2304 by 1440 pixels takes some 8 ms while you turn all the time in `e1m1`, from the game to the window.

If a level can't be drawn, because the game has no palette for example, the window says so and the console why. The same goes for a damaged model, and `togglemap`, which is on `M`, then shows the view without it.

## Differences

- **Letters and signs are keys by what they type**, not by their place. The window tells no more. So on a French keyboard, `W` is where that keyboard has it, and `bind` can change that. With Shift, a key counts as the one of a US keyboard: Shift and `2` still chooses the shotgun there, but on other keyboards it may not.
- **The status has names and bars** instead of the pictures of the game, and also shows how many monsters and secrets are left to find.
- **`cl_maxfps` goes by the display at first.** FTEQW stops at 250 pictures a second.

Those of the console and the tints are in [play](../../pkg/play/README.md#differences).

## What it doesn't do

- You can't look around with the mouse, and there's no sound. [Both are planned](../../ROADMAP.md#the-engine).
- There are no menus, and no map from above.
- The view doesn't swing under water, and a hit doesn't make you flinch.
- It plays alone.

## The files

| File | |
|---|---|
| [main.blood](main.blood) | The command line |
| [window.blood](window.blood) | The window, and the only code that touches it |
| [keys.blood](keys.blood) | What the window says about its keys, for the game |
| [flow.blood](flow.blood) | When the next picture may go to the window |
| [sight.blood](sight.blood) | The view, as bytes for the window |
| [hud/](hud/hud.blood) | What shows over it: messages, [the status](hud/status.blood) and [the console](hud/console.blood) |
