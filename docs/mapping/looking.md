[All pages](../README.md) / Mapping

# Look at a level, and find what's wrong

What the game shows to those who make levels, and which tools look for mistakes.

## Before you play it

| | |
|---|---|
| `./bqbsp room.map` | Warns about [holes](#a-hole), missing textures, bad brushes, and a player who would start in a wall |
| `./bqlevel check room.bsp` | Looks for [other mistakes](../reference/bqlevel.md#what-it-checks), such as a target that nothing has |
| `./bqlevel find room.bsp NAME` | Says [where](../reference/bqlevel.md#where-something-is) a texture or an entity is |
| `./bqvis check room.bsp` | Looks for places that [the level hides by mistake](../reference/bqvis.md#check-a-level) |

## A hole

A level has to be closed on all sides, or a tool can't tell inside from outside. `bqbsp` leaves the way through the hole in `room.pts`. In the game, `pointfile` shows it as a line of dots:

```text
]pointfile
maps/hole.pts: 234 points, from -672 -320 32 to 1328 -640 928
```

TrenchBroom's menu can load the file too. Only sky and solid brushes close a level: water and `func_detail` don't. A thing outside of the walls counts as a hole too. [What is outside](../../pkg/mapc/README.md#what-is-outside) has the exceptions, such as a gap that's too narrow.

## In the game

Type these in [the console](../reference/console.md). No config keeps the settings, and they do nothing while somebody else is in the game.

| | |
|---|---|
| `r_fullbright 1`, `r_lightmap 1` | No light, or only the light |
| `r_drawworld 0`, `r_drawentities 0` | Leaves out the level, or all that's in it. `r_drawentities 2` leaves out only doors and other parts of the level, and 3 shows only those |
| `r_novis 1` | Draws what the table of visibility hides. What shows up then was wrongly left out |
| `r_showtris 1` | Draws the edges of all that's drawn, through walls too. With 2, walls hide them |
| `r_showbboxes 1` | Draws the box of each entity: red if it stops others, green if something happens when it's touched, and blue otherwise |
| `r_speeds 1`, `host_speeds 1` | Shows how much there is in a picture, and how many milliseconds it takes. Only in bqwindow |
| `scr_ofsx`, `scr_ofsy`, `scr_ofsz` | How far the camera is ahead of your eyes, to their right and above them |

### Commands

| | |
|---|---|
| `viewpos`, `setpos X Y Z` | Say where you are, once the console is closed, and go there |
| `fog 0.03 0.5 0.4 0.3`, `sky NAME` | Change the fog and the sky until the next level |
| `edicts`, `edict 12` | List what's in the level, or all fields of one entity |
| `entities` | List what the game shows to you: number, model, frame and place |
| `profile` | Count what the functions of the game's program do. The second time, it lists the busiest. `profile off` ends that |
| `developer 1` | Show what the program says to its developers |
| `host_framerate 0.05` | Have each frame of the game take so long, whatever the clock says |
| `path` | List the folders and archives that the game is read from |
