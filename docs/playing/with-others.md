[All pages](../README.md) / Playing

# Play with others

How to join a game on another machine, talk to your team and choose what you look like. To open a game, or to play several at one screen, see [Your own game](hosting.md).

## Join a game

**Multiplayer**, **Join a game** lists the games on your network at home. For one elsewhere, type its address. **Master** takes the address of a QuakeWorld master server and lists the games that it knows. bqplay asks nobody outside your home until you do that.

In the console, `connect ADDRESS` joins, with a port if the server has another than usual, such as `connect 192.168.1.20:26001`. An address of IPv6 needs brackets for that, as in `connect [2001:db8::5]:26001`. `slist` lists the games at home, `disconnect` leaves and `reconnect` goes back. Servers of Quake and of QuakeWorld both work. You need the same game files as the server. If a QuakeWorld server sends you away because its level is another one, the console names the file that yours comes from.

You move at once, however far away the server is. bqplay works out where a key takes you, and the server's answer puts it right. A mod can move players in a way that nobody can work out. On Quake's own servers bqplay notices that, and you move as late as the server answers until it fits again. `cl_nopred 1` always waits for the server, and so does **Walk at once** in the menu when it's off. The sound of your own jump plays at once too. A weapon key gets there even if packets get lost. Doors and whatever else you do take as long as a packet goes there and back.

If nothing comes from the server for two seconds, the screen says for how long that has been so. After a minute the game is over.

| Command | |
|---|---|
| `name Ann`, `color 4 12` | Your name, and your shirt and trousers, each from 0 to 13. `topcolor` and `bottomcolor` change one of them |
| `team red` | Your team on a server of QuakeWorld. Elsewhere, players with the same trousers are a team |
| `skin NAME` | [What you look like](#skins) |
| `password WORD` | What the server asks for. Say it before `connect`, or before `reconnect` if a server has refused you |
| `setinfo NAME VALUE`, `userinfo` | Something else that a server wants to know about you, and all that you say |
| `serverinfo` | What the server says about its game |
| `rcon_password WORD`, `rcon COMMAND` | Run a command on a server that you look after |
| `say`, `say_team`, `tell NAME` | Say something to everyone, your team or one player |
| `pause` | Hold the game for everyone, or let it go on, if the server allows it |
| `ignore NAME`, `unignore NAME` | Hide what a player says until you quit, by whatever name, and show it again. Without a name, they list whom you ignore |

A password goes over the network as it is, so don't take one that you use elsewhere. Only the server that you join next hears it. No config keeps it. If you mistype `password` or `rcon_password`, nothing goes to the server.

Some games ask which team you want. Press the digit of an answer, or choose with the arrows, the wheel or the d-pad and fire.

## Weapons that fire at once

Your weapons fire with the key too, in any mod, if the server is bqserver or a game that bqplay hosts, and both are 0.1.7 or newer. You hear the shot, see the flash and the kick, and have a round less in the same picture. Your machine runs the mod's own program for that, ahead of the server.

https://github.com/user-attachments/assets/55b24ec8-e23c-48a8-b1a0-de0bc2205e8a

- **What you hit is up to the server.** Blood, damage, rockets and nails show as soon as it says so.
- **Now and then a shot wasn't one.** If something happened that your machine couldn't know yet, such as that you were hit and died, it has shown a shot that the server never fired.
- **Some shots still wait.** In Quake it was 1 in 190 at most. In Alkaline, a large mod, it was between 3 and 10 in 100, depending on the level, and in Arcane Dimensions fewer than 1 in 100. [How we measured that](../../bench/README.md#guns-on-bad-lines).
- **You need the same version of the mod** as the server. If yours is another one, your weapons fire once the server says so, and the console tells you. That's also so when somebody changes the game while you play. Get the same version and join again.
- **Some games stay as they were**: Hexen II, and mods that draw their own weapon or predict it themselves.

`cl_predict_weapons 0` waits for the server with every shot, and so does **Shoot at once** in the menu when it's off.

## Talking to your team

In `say` and `say_team`, these words stand for what's true at that moment. So `bind h "say_team %h health and %a armour at %l"` tells your team how you are, with one key.

| | |
|---|---|
| `%h`, `%a`, `%A` | Your health, your armour, and its colour as `g`, `y` or `r` |
| `%w`, `%b` | The weapon in your hand, and the best that you have, both with their ammunition, such as `rl:12` |
| `%c` | Your cells |
| `%p` | What you have of `quad`, `pent` and `ring` |
| `%u` | What you need, such as `armor/rockets` |
| `%l`, `%d` | Where you are, and where you last died |
| `%x`, `%y`, `%t` | What you aim at, where that is, and both, such as `quad at bridge` |
| `%X`, `%Y`, `%i` | The same for what you took in the last 20 seconds |
| `%[h]`, `%[a]`, `%[p]` | Your health, armour and powers, in golden brackets if your team should see it at once |
| `$R`, `$G`, `$B`, `$Y` | A lamp in red, green, blue or yellow |
| `$[`, `$]` | Golden brackets around what you like |

Places have their names from `locs/LEVEL.loc` in the game's folder, as QuakeWorld's players make them. Without that file, a place is called after the nearest weapon, armour or power. Hexen II only knows `%h`, `%[h]`, `%a`, `%l`, `%d` and the words with `$`.

## Skins

A skin is a picture, `skins/NAME.pcx` in the game's folder. Only players who have the file see it. Skins show on servers of QuakeWorld and of bqtools, and not in Hexen II.

| Setting | Default | |
|---|---|---|
| `noskins` | 0 | 1 shows no skins, and 2 only those that you have, without asking the server for more |
| `baseskin` | | The skin for a player who has none, or one that you lack |
| `teamskin`, `enemyskin` | | What your friends or your enemies wear for you, whatever they chose |
| `teamcolor`, `enemycolor` | off | The same for their colours: `4`, or `4 12` for shirt and trousers |

So `enemycolor 4; teamcolor 13` shows all enemies in red and all friends in blue. The last four settings work in any game with others. A server of QuakeWorld can forbid them.

## Watching

`spectator 1; connect ADDRESS` joins only to watch. You take no player's place, and nobody sees you. It works on servers of QuakeWorld and of bqtools. You fly through walls, or see through a player's eyes:

- **Fire** looks through a player's eyes, or lets you fly on from there.
- **Jump** goes to the next player. While you fly, it takes you up.
- **`track NAME`** chooses a player, `track` the next one, and `track off` lets you fly.

`chase_active 1` shows the player from behind. To play after all, say `spectator 0; reconnect`.

## Missing files

With `cl_downloads 1`, or **Get missing files** in the menu, a server gives you the levels, models, sounds and skins that you lack. The default is 0, and then the console names the missing level. Quake's own servers can't give files.

What comes goes into `servers/ADDRESS/downloads` in the folder of your saves, and the game looks there only while you're on that server. So it changes neither your own levels nor those of other servers, and you can delete the folder at any time. If the server has another version of a level by now, that one comes in its place. To play such a level alone, or a recording of it, copy the file to `maps` in the game's folder.

The files from all servers together may take `cl_downloads_mb` on your disk, which is 4096 unless you change it. The game measures that for each level, so it doesn't matter when they came. When there's no more room, no more files come, and the console names the folder. bqplay never deletes any of them itself: delete what you don't need, or allow more, and `reconnect`.

Up to 0.1.2, the files of all servers went into one folder, `downloads` beside the saves. It's still there, but the game doesn't look into it any more.

Configs never come. Programs only come if you ask for them [with another setting](picture.md#a-mods-own-bar-and-view).

## Strangers

Nothing that a server or a player says can touch your keys, your settings or your files. But as in Quake, anyone between you and the server can read and change what is sent.
