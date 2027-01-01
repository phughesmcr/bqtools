[All pages](../README.md) / Reference

# The command line of the game

What bqplay takes when it starts. [bqagent](bqagent.md#options) takes those that make sense without a screen.

| Option | |
|---|---|
| `LEVEL` | A name, a `.bsp` file, or `PAK:maps/NAME.bsp` |
| `--basedir DIR` | The folder that has `id1` or `data1` in it. No other counts then |
| `--game NAME` | A mod or a mission pack. If one needs another, name both, and the last counts most |
| `--program FILE` | Another `progs.dat` than the game's, such as one that you have just compiled |
| `--live FILE` | [A `progs.src`, a folder of Blood files or a `.map`](../modding/live.md) to compile and to go on with after each change. It watches [the effects](../modding/effects.md) too, and `+live` does that without any code. In quotes, it can have options of `bqcc` after it: `--live "progs.src -T fte"` |
| `--command TEXT` | A console command that runs before the game starts, such as `skill 2`. You can give several |
| `--saves DIR` | Where saves and settings go |

## What launchers write

What launchers write for other engines works too: `-basedir`, `-game`, `-hipnotic`, `-rogue`, `-quoth`, and `+COMMAND` with its words.

| Option | |
|---|---|
| `-fullscreen`, `-window` | Fill the screen or don't, from now on. `-windowed` is the same as `-window` |
| `-nosound`, `-nomusic`, `-nomouse` | Do without it this time. `-nocdaudio` and `-noextmusic` are the same as `-nomusic` |
| `-listen 4`, `-port 26005` | Make room for so many players, and say where they join. `-maxplayers` and `-udpport` are the same |
| `-nolan`, `-noudp` | Let nobody join |
| `-condebug` | Write [a log](../problems.md#a-log), `qconsole.log` |

Options about memory and the size of the window, such as `-heapsize`, do nothing. For `-dedicated` there's [bqserver](bqserver.md).

## The exit status

It's 0 after quitting, 1 if the game couldn't start or go on, and 2 with a wrong command line, or without a window.
