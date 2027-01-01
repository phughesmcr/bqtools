[All pages](../README.md) / Playing

# Saved games and recordings

How to save a game, what the game saves by itself, and how to record a game and look at it again.

## Saved games

F6 saves as `quick` and F9 loads that. The menu has twelve more places, and `save NAME` and `load NAME` in the console take any name. A save has everyone who plays at your machine. You can't save while somebody plays from another one, or while every player at your machine is dead.

The game also saves by itself, as `auto-LEVEL`, about every half a minute. It waits until you stand still and haven't fought for three seconds. After a death, fire takes you to the newest save of the level, or to its start if there's none.

| Setting | Default | |
|---|---|---|
| `sv_autosave` | 1 | 0 turns off the saves that the game makes |
| `sv_autosave_interval` | 30 | About how many seconds lie between them |
| `sv_autoload` | 1 | 0 always goes back to the start of the level after a death, as [`classic 1`](like-quake.md) does |

Saves from other engines work too, [within limits](../../pkg/qcserver/README.md#saved-games). `load` also looks in the game's own folder, where many engines put theirs.

## Recordings

`record NAME` records what you see from now on, over as many levels as you play, and `stop` ends it. `record NAME LEVEL` starts that level first. QuakeSpasm and FTEQW can play the file too.

`playdemo NAME` plays one of yours, or one that comes with the game, such as `demo1`. `demos` lists them. QuakeWorld's `.qwd` and `.mvd` files work as well, and so does what FTEQW records. Unpack a `.gz` first. While one plays:

| Key | Command | |
|---|---|---|
| Left and Right | `demo_jump -10`, `demo_jump +10` | Go back or ahead by ten seconds. `demo_jump 1:30` goes to that time |
| Up and Down | `demo_setspeed 200` | Go twice or half as fast. The command takes a percentage |
| Space | `pause` | Hold it, until any key |
| Enter | `track` | See through the next player's eyes, in an `.mvd` |
| | `stopdemo` | End it |

`timedemo NAME` plays one as fast as it can, and says how many pictures that were in a second.

A recording can't bind keys, change settings or write files, though some have commands for that in them.
