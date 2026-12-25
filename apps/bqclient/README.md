# bqclient

Plays Quake's levels in the terminal, as a map from above. The game itself is a library, [qcserver](../../pkg/qcserver/README.md), and [engine](../../pkg/engine/README.md) finds the files. This is the screen and the keyboard.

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

```bash
blood build bqclient.main
./bqclient id1/pak0.pak:maps/e1m1.bsp
```

`MAP` is a `.bsp` or `PAK:maps/NAME.bsp`. The program is the `progs.dat` that comes with the level, or else the one of `id1`. `--program FILE` plays another, such as one that you have just compiled, and `FILE` is a `progs.dat` or a PAK that holds one. `--command` runs a console command before the game starts, such as one that sets its rules, and can be given more than once: `--command 'skill 2'` makes it hard, and `--command 'horde 1'` turns on the horde mode of the rerelease's programs.

The exit status is 0 after quitting or when the game ends itself, 1 if the game couldn't start or go on, and 2 without a terminal or with a wrong command line.

## Keys

| Key | What it does |
|---|---|
| `W` `S` `A` `D`, Up and Down | Walk, whichever way the map lies: `W` goes where the arrow points |
| Left and Right | Turn |
| Space | Jump, or swim up |
| `Z` | Swim down |
| `F` or Ctrl | Fire |
| `1` to `8` | Choose a weapon |
| `R` | Switch between running, which the player does at first, and walking |
| Shift | The other of the two while it is down |
| `+` and `-` | Zoom |
| F6 and F9 | Save the game, and go back to that |
| Tab or `?` | Show the keys, and what the letters on the map stand for |
| `` ` `` or Shift+Escape | Open the console |
| `Q` or Escape | Quit, after a question |
| Ctrl-C | Quit at once |

Letters and digits count by their place on the keyboard where the terminal tells it. The game waits while a question, the list of keys or the console is open.

Each key runs a console command, and `bind g "impulse 9"` in the console gives it another. The names of commands and keys are the engines', so a line for one of them works here too, if the client has the command: `+forward`, `+back`, `+moveleft`, `+moveright`, `+left`, `+right`, `+moveup`, `+movedown`, `+jump`, `+attack` and `+speed` go on for as long as the key is down, and `sizeup` and `sizedown` zoom. [defaults.blood](keys/defaults.blood) has what the keys do at first.

Games want to know when a key is let go. Terminals with the [Kitty keyboard protocol](https://sw.kovidgoyal.net/kitty/keyboard-protocol/), such as Ghostty, kitty and WezTerm, say so. In others a tap is a short step, and a key that stays down takes one step, waits until the terminal repeats the key, and goes on. Ctrl and Shift alone only work with the protocol, so `F` and `R` do the same.

## The console

It opens over the top half of the map, whatever the map shows. It has all that the game has said, and runs the lines that you type: commands, settings with a new value or none, and aliases. `cmdlist` and `cvarlist` list what there is, all of it or what starts with a word.

| Key | What it does |
|---|---|
| Enter | Run the line |
| Tab | Finish a name, or list those that it could be |
| Up and Down | Lines from before |
| Left, Right, Home, End | Move in the line, with Ctrl by a word |
| Ctrl-U | Clear the line |
| Page Up and Page Down | Look back at what was said, with Ctrl-Home and Ctrl-End for the first and the last of it |
| F1 to F12 | What they do in the game |
| `` ` `` or Escape | Close it. A line that you began stays |

Its language is that of [console](../../pkg/console/README.md).

## Saves and the config

`save NAME` saves the game and `load NAME` goes on from there. Without a name, and with F6 and F9, it's `quick`. Other engines' saves work too, as [qcserver](../../pkg/qcserver/README.md#saved-games) says: `load` also looks in the game's own folder, where many of them put theirs. `--command 'load quick'` starts from a save.

`saveconfig` keeps your keys, your aliases, and the settings that you changed with `seta`. The next game starts with them. `exec NAME` runs a config, one of yours or one that comes with the game.

All that is written goes to one folder: `~/.local/share/bqtools/GAME`, where `GAME` is the name of the game's folder, such as `id1`. `$XDG_DATA_HOME` takes the place of `~/.local/share`, and `--saves DIR` that of all of it. Nothing is written until you save something, and nothing goes into the game's own folder unless `DIR` is that.

A game has commands of its own, and some mods save by themselves. They can use `save`, `load`, `bind` and `exec`, but no name leads out of the folder, `exec` only gives them the game's files, and `saveconfig` is yours alone. What they bind goes into no config.

## The map

North is up, and the view follows the player. The map is a slice through the level at the height of the player's middle: walls are bright, a darker floor lies lower, and water, slime and lava have their colours. Doors and lifts lie on top. What stands on another floor is grey.

The server hands out only what might be in sight, like a server that a player connects to. So a monster in a room that can't be seen from here isn't on the map either.

The size of the terminal and what it can draw decide how fine the map is. 80 x 24 is enough. `NO_COLOR` works, and a terminal with 256 colours gets the closest ones.

## Differences

FTEQW's console is the model, but for these:

- Enter runs what is typed. FTEQW may finish the name first, and run something else.
- `` ` `` closes the console also when a line has begun, instead of typing itself. To type one, paste it.
- A game's own `default.cfg`, `config.cfg` and `autoexec.cfg` don't run by themselves, because they would take away most of the keys above. `exec default` runs one.
- A setting that you keep with `seta` stays as you have it when you load a save, but for `skill` and the other rules of a game.
- When a game asks for a command that isn't here, only the console says so.

## What it doesn't do

- There is no sound.
- The player always looks straight ahead. Id's game aims up and down by itself, but a mod may not.
- It plays alone.
- It doesn't know what a mod's own models are, unless their names have a word like `ogre` in them. The rest are plain marks.
