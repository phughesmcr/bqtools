[All pages](../README.md) / Reference

# The console

How to type commands and settings in the game, and which commands there are. The settings are with what they change: [the picture](../playing/picture.md), [the mouse](../playing/controls.md#the-mouse), [gamepads](../playing/gamepads.md), [sound](../playing/sound.md) and [games with others](../playing/with-others.md). For those who make levels there are [more](../mapping/looking.md#in-the-game).

## Open it

The key `` ` `` opens it, under Escape on most keyboards. It takes commands, settings with a new value or none, and several of these with `;` between them. `cmdlist`, `cvarlist` and `bindlist` list what there is. `find WORD` finds a name by any part of it.

| Key | What it does |
|---|---|
| Tab | Finish a name: a command, a level after `map`, a mod after `game`, a save after `load`, a recording after `playdemo` |
| Up and Down | Lines from before, also from the last time |
| Page Up and Page Down | Look back at what was said. With Ctrl, Home and End go to the first and the last of it |
| Ctrl and `U` | Clear the line |
| Command and `V` or `C`, on Linux Ctrl | Paste, or copy the line. Without a line, it copies all that was said |

## Commands

| Command | |
|---|---|
| `map e1m1`, `maps`, `restart` | Start a level, list them all, and start this one again |
| `game NAME`, `mods` | Change to a mod or back to `id1`, and list the mods |
| `god`, `notarget`, `noclip`, `fly` | Nothing hurts you, monsters don't notice you, you go through walls, or you fly. The same again ends it |
| `give 7`, `give h 100` | A weapon by its number, or health. `a` is armour, and `s`, `n`, `r` and `c` are shells, nails, rockets and cells. In Hexen II, `b` and `g` are blue and green mana |
| `bestweapon 8 7 5` | Take the first of these that you have and can fire. `impulse 8 7 5` does the same |
| `bind g "impulse 9"` | Give a key a command. `bind ctrl+s save` takes `ctrl`, `alt` or `shift` with it |
| `alias hi "say hi %1"` | Make a command. `%1` is the first word after it, and `%*` all of them |
| `toggle`, `cycle`, `inc`, `reset` | Change a setting: `cycle fov 90 110`, `inc fov 5`, `reset fov` |
| `sv_gamespeed 0.5` | Have your own game go half as fast, or up to ten times as fast |
| `randmap` | Start any other level |
| `screenshot NAME`, `condump NAME` | Write a picture of the window, or all that the console said, to a file. A picture is a PNG, or a JPG with `screenshot NAME.jpg` and, under the next number, `screenshot jpg` |

A key that begins with `+`, such as `+forward`, counts for as long as it's down. Some mods use `+use` and `+button3` to `+button8`. The mouse has `MOUSE1` to `MOUSE5`, `MWHEELUP` and `MWHEELDOWN`. [console](../../pkg/console/README.md#the-language) has the rest of the language, with `if`, `in` and `$fov`.

## Keep a setting

When you quit, the game keeps your keys, your aliases and the settings on these pages, whether you changed them in the menu or typed them, as `fov 110`. A few start afresh each time, such as `coop` and `sv_gamespeed`. `seta NAME VALUE` keeps any other too, and `saveconfig` writes all of it at once. If there's an `autoexec.cfg` among your saves or in the game's folder, it runs after the config.

## A config from another engine

It works as far as we have its commands, and the console names those that we lack, but for what QuakeSpasm, Ironwail and FTEQW write into every config. `exec NAME` runs one. Some settings go by their other names too, such as `cl_alwaysrun`, `host_maxfps`, `vid_gamma` and `show_fps`.
