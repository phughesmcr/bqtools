[All pages](../README.md) / Playing

# Host a game or play split screen

How to open a game that you play in too, and how up to four play in one window. For a server that runs by itself, see [Run a server](server.md).

## Open a game

**New game** in the multiplayer menu opens one that you play in too. In the console, it's this:

```text
maxplayers 4; coop 1; map start
```

The console then says what the others have to type, such as `connect 192.168.1.5`. They can use bqtools, QuakeSpasm or FTEQW. If they aren't on your network at home, your router has to pass on UDP port 26000. They can come by IPv6 too, but the console only names addresses of IPv4.

| Command | |
|---|---|
| `maxplayers 4` | How many players the next level has room for, up to 16. `maxplayers 1` is for you alone |
| `coop 1`, `deathmatch 1`, `teamplay 1` | What kind of game the next `map` is. With room for others, the default is a deathmatch |
| `skill 2` | How hard the next `map` is, from 0 to 3 |
| `fraglimit 20`, `timelimit 15` | End the level after so many kills by one player, or so many minutes |
| `password WORD` | Let in only those who know it, to play or to watch. `password ""` lets everyone in again |
| `maxspectators 2` | How many can [watch](with-others.md#watching), up to 16. The default is 8 |
| `hostname "Ann's arena"` | What your game is called in the lists of others, from the next one on. By default it has your name |
| `status`, `kick NAME` | Say who is here, and show somebody out |
| `listen 0` | Let nobody else in. Guests who are here stay |
| `port 26005` | Where others join, from the next game on. With `port 127.0.0.1` only programs on this computer can, and `port 127.0.0.1:26005` or `port [::1]:26005` takes another port than usual |
| `sv_cheats 1` | Let everyone use `god`, `give` and the like |
| `sv_downloads 1` | Give guests the levels, models and skins that they lack. The files of the games that people buy [stay with you](../../pkg/engine/README.md#what-a-guest-may-have) |

## Several at one screen

Up to four can play in one window, together or against each other. Guests from the network can join them.

A player with a gamepad that nobody uses presses its menu button, `GP_MENU`, and is in the game. If the game has no room for more, a page asks whether the level may start again. **Players here** in the multiplayer menu's **New game** starts with as many as you choose.

- The keyboard and the mouse are the first player's. All others need a gamepad each.
- Each player has their own name, colours, `fov`, running and gamepad settings. In the console, those of the others begin with their number: `p2_fov 100`, `p2_cl_name Ann`. What a button does is the same for all.
- The menu belongs to the player who opened it. The game waits for everyone meanwhile.
- You hear what's near any of you.

| Command | |
|---|---|
| `playalong` | Add a player at this screen |
| `leave` | The player who says it leaves the game |
| `cl_splitscreen 1` | How many play here besides the first, from 0 to 3. The next level makes room for them. If the one that runs has none, the menu asks whether to start it again |
| `p2 impulse 9` | Have the second player do something. `p1` to `p4` work |

In a game on another machine, only one player at each screen can join.
