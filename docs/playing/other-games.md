[All pages](../README.md) / Playing

# Hexen II, Quake II and Half-Life

Hexen II plays like Quake. Of the other two there are only the levels, to look around in.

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

## Quake II and Half-Life

Their levels open too, but only to look around in. There are no monsters and no weapons. You walk, swim, climb and crouch, doors open and lifts move, with their sounds, and the way out leads to the next level. [wander](../../pkg/wander/README.md) has the list.

`./bqwindow base1.bsp` shows a file from anywhere. `basedir DIR` takes a folder that has `baseq2` or `valve` in it, and then **Levels** and **Mods** have what's there. Without the game's textures the walls are chequered.

We tried the free demos of both, and not the full games.
