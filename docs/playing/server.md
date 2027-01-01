[All pages](../README.md) / Playing

# Run a server

How to host a game with bqserver, on a machine where nobody plays. [Its page](../reference/bqserver.md) lists all of its options. To open a game that you play in too, see [Your own game](hosting.md).

## Start it

```text
$ bqserver serve id1/pak0.pak:maps/e1m1.bsp
e1m1 is open to 8 players on port 26000. Type help for the commands.
somebody joins from 192.168.1.20:52793
Ann entered the game
status
level    e1m1
#1       Ann, 0 frags, 0 minutes, 192.168.1.20:52793
```

Players type `connect ADDRESS` in [our programs](with-others.md) or in QuakeSpasm, and `connect ADDRESS:26000` in FTEQW. They need the same game files. Over the internet, your router has to pass on UDP port 26000. It works by IPv4 and by IPv6. In ours and in FTEQW, players [move at once](../../pkg/netserver/README.md#without-lag), however far away the server is.

[Hexen II](../../pkg/netserver/README.md#hexen-ii) works too, from a level such as `data1/pak0.pak:maps/demo1.bsp`. Only our own programs and FTEQW can join that.

## While it runs

It reads commands. `help` lists them: `status`, `say`, `kick`, `ban`, `map` and more, and any setting. Players can't use them.

- **One address** can take half the places at most, and at least 2. `maxclientsperip 8` allows 8, and as many as there are places turns the limit off. It doesn't hold for this machine and the local network, where a whole house may share an address. With IPv6, all addresses that begin with the same 64 bits count as one, as each house has so many. Those who watch are counted apart, in the same way.
- **Watching** is open to 8 others by default, and `maxspectators` changes that. FTEQW and our own programs can. With `spectator_delay 10`, they see a deathmatch ten seconds later. So no player can watch an opponent on a second machine while they fight.
- **`sv_antilag 2`** makes shots [hit what the shooter saw](../../pkg/netserver/README.md#shots-at-what-the-shooter-saw). That's worth it over the internet. By default it's up to the game's program, and id's doesn't ask for it.
- **`sys_ticrate 0.05`** has 20 frames of the game in a second and not 72, for a slow computer or a mod made for that. [It changes how a game plays](../reference/bqserver.md#how-long-a-frame-lasts).
- **Players can `pause`** the game for everyone, but not a deathmatch. `pausable 1` allows it there too, and `pausable 0` forbids it everywhere.
- **`serverinfo NAME VALUE`** says more about the game to everyone. `localinfo NAME VALUE` says it only to the game's program.
- **A ban is for an address**, so it can hit others in the same house. With IPv6 it's for all that begin with the same 64 bits, and the answer shows that: `2001:db8:1:2::/64 is banned`. It ends with the server, unless `--bans` keeps it.
- **A level that's missing doesn't end the game.** Everyone stays where they are.
- **Agents are marked.** A player with [bqagent](../reference/bqagent.md#with-others) is a program's, and the server tells everyone: `Eve is an agent, not a person`. `status` shows `Eve, an agent`. That's a courtesy and no proof, as a program can leave it out.
- **Agents may only aim by themselves if you say so.** `attack` and `hold` of [bqagent](../reference/bqagent.md#where-orders-may-aim) turn and shoot at each tick, which is an aimbot to others. `serverinfo agent_attack 1` allows them, and `serverinfo agent_attack 0` ends that at once. It's up to the agent's program to keep to it, and ours does.
- **It isn't on any public list of servers.** It answers those who ask it directly.

## A config and a list of levels

```text
// dm.cfg
fraglimit 20; timelimit 15
maps dm2 dm3 dm4 dm6
password "for friends"
rcon_password "a long one that nobody guesses"
```

`bqserver serve id1/pak1.pak:maps/dm2.bsp --deathmatch --config dm.cfg` runs this at the start. A mod's own `server.cfg` doesn't run by itself, as it would in FTEQW, since it was written for somebody else's server.

With `maps`, the levels take turns whenever a game ends. `restart` and `samelevel 1` stay on the level, and `maps off` goes where the game does. `in 60 map e1m1` does something later, by the clock on the wall.

## A game among friends

With a `password`, only those who know it can play. With a `spectator_password`, only those who know it can watch. `password ""` lets everybody in again.

Players say `password "for friends"; connect ADDRESS`, in our programs, FTEQW and other clients of QuakeWorld. QuakeSpasm can't, since Quake's own protocol has no way to. Lists of servers show `needpass`: 1 for playing, 2 for watching, 3 for both.

The word goes over the network as it is, so take one that you use for nothing else.

## Look after it from elsewhere

With an `rcon_password`, anyone who knows it can run the server from another machine, with FTEQW or our own programs: `rcon_password "..."`, and then `rcon status` or `rcon map dm3`. Without one there's no `rcon`.

- **The password doesn't go over the network**, only a sum over it, the time and the command. FTEQW and ezQuake do the same with `cl_crypt_rcon 1`, their default. A password in plain letters is refused. Others can read the command and the answer.
- **An order counts once**, so somebody who has listened can't send it again. The clocks of the two machines may be a minute apart.
- **A wrong password gets the same answer** as no `rcon` at all.
- **It looks at ten wrong tries a second**, after a first fifty. More than that, and it hears no stranger for a moment. An address that has given an order with the password counts apart, so a flood from elsewhere doesn't keep it out. Until your first order gets through, the flood keeps you out too, and so can somebody who makes up your address. What you type at the server always counts.
- **It needs 8 letters at least.** Take more: somebody who has recorded an order on its way can try passwords at home, as fast as their machine can. Put it in a config, as others on the machine can see a `--command`.
- **All three passwords can only be changed at the server itself**, and only right away, not with `in 60`. Games' programs can't read them, and the log only says that an order had something to do with a password.
- **`live` works only at the server itself** too, as it names files on its disk.

## A mod

`./bqserver serve mymod/pak0.pak:maps/start.bsp` hosts a level of a mod, with the mod's program. You can [change its code or its level while it runs](../modding/live.md#on-a-server) too.

## How it does it

[netserver](../../pkg/netserver/README.md) says what goes over the network, what strangers can and can't do, and how it differs from the servers of Quake, QuakeWorld and FTEQW.
