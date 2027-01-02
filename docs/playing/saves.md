[All pages](../README.md) / Playing

# Saved games and recordings

How to save a game, what the game saves by itself, how to go back in time, and how to record a game and look at it again.

## Saved games

F6 saves as `quick` and F9 loads that. The menu has twelve more places, and asks before it saves over something. Backspace or Delete there deletes a save, after a question. In the console, `save NAME` and `load NAME` take any name, and `deletesave NAME` deletes one. A save has everyone who plays at your machine. In a large level the game goes on while the save is written, which takes a few pictures, and the save is from when you asked for it. You can't save while somebody plays from another one, or while every player at your machine is dead.

The game also saves by itself, as `auto-LEVEL`, about every half a minute. It waits until you stand still and haven't fought for three seconds. After a death, fire takes you to the newest save of the level, or to its start if there's none.

| Setting | Default | |
|---|---|---|
| `sv_autosave` | 1 | 0 turns off the saves that the game makes |
| `sv_autosave_interval` | 30 | About how many seconds lie between them |
| `sv_autoload` | 1 | 0 always goes back to the start of the level after a death, as [`classic 1`](like-quake.md) does |

Saves from other engines work too, [within limits](../../pkg/qcserver/README.md#saved-games). `load` also looks in the game's own folder, where many engines put theirs.

## Going back in time

Hold Backspace, and what you've seen goes by backwards: as fast as it happened at first, and up to 16 times as fast after eight seconds. Let go where you'd like to be. The game waits there for a key, and goes on from that moment with everything as it was. What you did after it is gone. It works after a death too.

You can go back to where the level began, or to the save that you loaded. In the first minutes that's to the fraction of a second. What's longer ago comes in wider steps, as the game keeps at most about 100 MB for this. `cl_rewind 0` keeps nothing, and then you can't go back.

This is for a game that you have for yourself, so not with others, and not while you watch a recording. A recording that you're making goes on from the moment that you went back to.

## Play on from a replay

`savereplay NAME` keeps all that you did on this level so far, from its start or from the save that you loaded. You can ask for it at any time on the level, also once it's over. The menu has it under **Single player** and **Recordings**.

`playdemo NAME` plays it. It looks like a recording, but it's the game itself, which does everything again. So you can press fire at any moment, and play on from there yourself. Send the file to others who have the same game, and they can take over in the middle of your fight.

| Key | |
|---|---|
| Your key for fire | Take over |
| Backspace | Go back in time while it's down. Then fire takes over, and any other key watches on |
| Up and Down | Go twice or half as fast, up to eight times |
| Space | Hold it, until any key |

At the end the game waits for a key, and you play on from there. To change anything with a command, take over first.

A replay needs the same level and the same mod, and a version of bqtools in which the game does the same. If it goes another way than it did, the game tells you so. It's for a game without others, and needs `cl_rewind 1`, which is the default. Your passwords and your own settings aren't in the file, but a mod's settings are, and so is each command that changed the level. What a replay sets stays while you play on from it. The next game that you start has your settings from before, and your config never gets others. `record` makes what other engines can play.

## Recordings

`record NAME` records what you see from now on, over as many levels as you play, and `stop` ends it. `record NAME LEVEL` starts that level first. QuakeSpasm and FTEQW can play the file too. It's written while you play, so what you've done so far is there even if the game or the machine stops.

The menu has them under **Single player** and **Recordings**: start one, end it, play one, or delete one of yours with Backspace or Delete. `deletedemo NAME` does that in the console.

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
