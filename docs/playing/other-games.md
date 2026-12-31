[All pages](../README.md) / Playing

# Hexen II, Quake II and Half-Life

Hexen II plays like Quake. For the other two, you can only explore the levels.

## Hexen II

If there's no Quake on the computer, bqplay starts with Hexen II or its free demo. If there's both, `--basedir DIR` takes the folder that has `data1` in it, and so does `basedir DIR` in the console. `-game portals` is the mission pack Portal of Praevus.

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

You can play it at one screen or over a network. Others need bqtools or FTEQW to join. In bqtools you move at once, however far away the server is. A class that you change during a game counts from the next one. A recording lacks the numbers of your class: mana, artifacts and puzzle pieces.

Scripts played the demo of November 1997 through with all four classes. In the 42 levels of the whole game and the 17 of the mission pack, they tried each class with all its weapons and artifacts, every way out, and saving and loading. Nobody has played those through.

## Quake II and Half-Life

You can explore their levels, but not play the games. There are no monsters and no weapons. You walk, swim, climb and crouch, doors open and lifts move, with their sounds, and the way out leads to the next level. [wander](../../pkg/engine/wander/README.md) has the list.

`./bqplay base1.bsp` shows a file from anywhere. `basedir DIR` takes a folder that has `baseq2` or `valve` in it, and then **Levels** and **Mods** have what's there. Without the game's textures the walls are chequered.

A mod for Quake can have levels in Half-Life's format too. Those play like its others.

We tried the free demo of Quake II, and every level of Half-Life, Team Fortress Classic and Deathmatch Classic, as they are on the discs of 2001. For the last two, add `-game tfc` or `-game dmc`.
