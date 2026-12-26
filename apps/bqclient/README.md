# bqclient

Plays Quake and Hexen II in a terminal, seen from the inside or as a map from above. **[PLAYING.md](../../PLAYING.md)** is the manual for all our programs that play. This page has what's different in a terminal.

```bash
blood build bqclient.main
./bqclient e1m1
```

`M` changes between the view and the map. This is the map of a small level, as a terminal without colours shows it:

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

The player is about to walk into a pool with a rocket ahead, between an ogre (`O`) and a grunt (`G`).

## Keys

These are the keys that differ from [the manual's](../../PLAYING.md#keys):

| Key | What it does |
|---|---|
| `M` | Change between the view and the map |
| `+` and `-` | Zoom the map |
| `?`, or Tab in Quake | Show the keys, and what the letters on the map stand for |
| Escape or `Q` | Quit, after a question. There's no menu, so [the console](../../PLAYING.md#the-console) does what it does |
| Ctrl-C | Quit at once |

To see who plays, give a key the command: `bind o +showscores`.

Games want to know when you let go of a key. Terminals with the [Kitty keyboard protocol](https://sw.kovidgoyal.net/kitty/keyboard-protocol/), such as Ghostty, kitty and WezTerm, say so. In others, a tap is a short step, and a key that stays down waits until the terminal repeats it. Ctrl and Shift alone only work with that protocol, so `F` fires and `R` switches between running and walking.

## The view

A cell shows two pixels, one above the other. Each is the average of 4 x 4 samples, so edges and far walls stay calm as you move. The view takes 256 colours or more. With fewer, or with `NO_COLOR`, there's only the map.

| Setting | Default | |
|---|---|---|
| `view_cols`, `view_rows` | 120, 38 | How large the view is at most, in cells. 0 is as large as the terminal |
| `view_maxfps` | 60 | How many pictures a second at most |

`seta view_cols 0` and then `saveconfig` keeps a change.

**If it's slow**, make `view_cols` and `view_rows` smaller. A picture of 120 x 38 cells in all colours has 144 kB while you turn, so the terminal sets the pace. Pictures never pile up on the way, also through `ssh`: bqclient waits for the terminal's answer before it sends a third one.

If a level can't be drawn, because the game has no palette for example, you get the map and a message.

## The map

North is up, and the view follows the player. The map is a slice through the level at the height of the player's middle. Walls are bright, a darker floor lies lower, and water, slime and lava have their colours. Doors and lifts lie on top. What stands on another floor is grey. With colours, the map shows the light of torches, rockets and shots too.

A monster only shows if it might be in sight from where you are, as a server says no more than that. The larger the terminal, the finer the map. 80 x 24 is enough.

## Differences

- **The view starts brighter than in FTEQW**, where `gamma` and `contrast` are 1. In a terminal the view is a small patch between bright windows, and most of `e1m3` would look black there.
- **`cl_nocsqc` is 1**, since what a mod's `csprogs.dat` draws is made of pixels. The bar is our own, and the mod's texts come as any others do.
- **On the map you always look straight ahead**, whatever Page Up and Page Down say, as you couldn't tell.

[play](../../pkg/play/README.md#differences) has the others.

## Limits

- There's no sound, no mouse, no gamepad and no menu.
- The map only knows a mod's monsters if their names have a word such as `ogre` in them. The others are plain marks.
