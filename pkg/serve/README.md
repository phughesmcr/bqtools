# serve

A game for players on other machines. It stands between [qcserver](../qcserver/README.md), which plays the game, and [net](../net/README.md), which carries bytes: it lets players in, does what they ask for, and tells each of them what they see.

```rust
let service = serve.Service.new(move host, protocol.RMQ, game.server, "e1m1", translation)?
loop {
    while socket.receive(mut packet) is .Some(from) { service.host.receive(now, from, packet.view_of()) }
    service.hear(mut game.server, now)
    let _ = game.frame(1.0 / 72.0)?
    service.tell(game.server, game.server.take_events(), now)
    for letter in service.host.take_letters() { socket.send(letter.to, letter.bytes) }
}
```

[bqserver](../../apps/bqserver/README.md#a-server-to-play-on) is a server of this kind, and its [hosting.blood](../../apps/bqserver/serve/hosting.blood) has the whole loop, with changes of level.

- **QuakeSpasm 0.97.0 and FTEQW have joined it**, in protocol 999, also both in one game. They walked, shot, talked and changed levels.
- **It speaks protocols 15, 666 and 999.** A server picks one for everyone. QuakeSpasm has joined in each. In 15, id's own, what has a number too large for it stays unseen.
- **It speaks QuakeWorld's protocol besides**, to whoever asks for that, in the same game: see [below](#without-lag).
- **Each player only hears of what may be in sight**, from `Server.view`, and only what differs from how it was at first.
- **What has to arrive does.** Names, prints and explosions that a program marks so go in `send`, and where things are now in `send_loose`.

Whoever runs the game can also play in it, as a player who joins with `qcserver.Server.join` before the service opens. The list of players has them too, and `has_seat` tells who is on another machine. That's how [play](../play/README.md) does it.

## Without lag

In Quake's protocol, a key does something once a packet has gone to the server and back. In QuakeWorld's, the player's machine works out each step at once, and the server takes the same steps with the same rules. So players of QuakeWorld's protocol walk here by the rules of [movement](../movement/README.md), and all else in the game is Quake's: the program, the monsters, the doors and what they shoot.

We chose between two ways to do that:

| | Who can use it | What it takes here |
|---|---|---|
| QuakeWorld's protocol 28 | FTEQW, ezQuake and our own clients | The server's side. [qw](../qw/README.md) had the messages, the channel and the player's side |
| FTEQW's additions to Quake's protocol, `PEXT2_REPLACEMENTDELTAS` and `PREDINFO` | FTEQW and QuakeSpasm-Spiked | Both sides, from nothing |

The first one is less work and serves more players. QuakeSpasm, Ironwail and vkQuake join as before.

FTEQW's client joined over a relay that delays and loses packets, with a line added to its source that wrote down where its player was. It walked, turned, strafed and jumped on e1m1 for 10 seconds:

| There and back, lost each way | Protocol | From the key to the first half unit | Jumps of more than a unit |
|---|---|---|---|
| 0 ms, 0% | QuakeWorld's | 24 ms | 2, of 2.7 units at most |
| 100 ms, 5% | QuakeWorld's | 27 ms | None |
| 200 ms, 10% | QuakeWorld's | 20 ms | None |
| 100 ms, 5% | Quake's | 128 ms | 45, of 5.3 units at most |

Our own client moves as early. ezQuake hasn't been tried, only read.

- **Nobody gets ahead with long steps.** A player's steps may take as much time as goes by, with half a second saved up at most.
- **Whoever falls silent still falls**, and is hit and carried like the others.
- **Each packet gets one answer**, as large as the `rate` that the player asked for allows, from 2,500 to 200,000 bytes a second.
- **With another version of the level, nobody gets in**, and hears why. They'd fall through floors that they see. Its entities and what can be seen from where don't count, as tools like to change those. Quake's own protocol has no way to ask.
- **A player whose router gives them another port goes on.** Their packets have a number of their own, and the order of the packets has to be right.
- **What changed is counted from an answer that arrived**, so a loss never leaves anything wrong.

### Shots at what the shooter saw

What a player sees was so a moment ago, and the shot takes as long again to get here. By then the target is elsewhere. So the server keeps where everything was in each answer, and a player's steps know the one that was the last to arrive. With the setting `sv_antilag`, traces go by that:

| `sv_antilag` | Whose shots |
|---|---|
| 0 | Nobody's: players aim ahead |
| 1, as at first | Those for which the game's program asks, with 64 in the flags of `traceline` |
| 2 | Everyone's, in programs that know nothing of it, such as id's |

We had one of our clients aim at the middle of another player on its screen, 480 to 700 units away, who ran to and fro at full speed. Of 180 shots hit:

| There and back | Without it | With it | FTEQW's and mvdsv's servers with it |
|---|---|---|---|
| 0 ms | 180 | 180 | |
| 100 ms | 22 and 25 | 157 to 180, in eleven runs | 179 and 180, and 180 |
| 180 ms | | 178 | |
| 300 ms | | 26 | FTEQW 180 |

The runs below 180 were on a busy machine. Packets came unevenly then, so our client showed the other player a little later still, and no server hears of that.

It goes back 200 milliseconds at most, which is why the last row is what it is. Otherwise players with a slow connection, or who claim to have one, would hit others who have long been behind a wall. Only shots go back: rockets and nails fly through the level as it is. Players of Quake's own protocol say nothing about what they saw, so they aim ahead as ever.

### Files that a player lacks

A server can give players the level, its models and its sounds: `gives_files`, which `hand_out` takes from the setting `sv_downloads` and which is off at first. Only QuakeWorld's protocol has a way for that. It goes in chunks, as FTEQW and our own clients ask for them, and from its source ezQuake too. A player gets only what the level names and the skins that players wear, and only what [engine](../engine/README.md#what-a-guest-may-have) lets go, half a megabyte a second at most.

A level of 1.3 megabytes came over the relay whole, joining included, so soon after FTEQW's machine asked to join: 5.1 seconds at 0 ms, 5.7 at 50 ms, 8.5 at 100 ms with 5% loss, and 8.7 at 200 ms with 5%. Our own client took about 3 seconds at 50 ms and 5 at 100 ms with 5% loss.

### Games with a program for the player's machine

If the game has a `csprogs.dat`, players hear which one it is, and get the file as they get the others. Once theirs runs, the server's half can talk to it: with `SendEntity`, with messages that start with `SVC_CGAMEPACKET`, and with numbers and texts from `clientstat` and its relatives. What a player's half asks with `sendevent` reaches the program too.

FTEQW's client and ours have both fetched such a program from here, and its two halves talked. So did those of FTEQW's own `csqctest`, in which both players walked and shot.

- **Whatever got lost is said again**, as it is by then. So a thing that changes ten times while packets get lost is described once.
- **Descriptions take three fifths of an answer at most**, so there's always room for where the players are. The rest has its turn in the next one.
- **One description has 800 bytes at most, and one message 1,000.** What's longer doesn't go out. The host's console says that of a description, once in each level.

Players of Quake's own protocol only get the game's usual looks, as if they had no such program.

### Those who only watch

Players of QuakeWorld's protocol can join to watch, as FTEQW's and [our own](../../apps/bqclient/README.md#watching) do with `spectator 1`. They fly through walls and all, or see through the eyes of a player, with that player's weapon, health and ammunition. How many can come is up to the setting `maxspectators`: 8 at first, and up to 16. They take no player's place.

The game's program doesn't know that they're there, so they can't change how a game goes. All read what they say, and only the others who watch read what they say to their team. In a game where that's too much help, `maxspectators 0` keeps them out.

FTEQW's client has flown over e1m1 here, followed a player, let go of them and talked. So has our own, but for the talking. We haven't tried ezQuake's.

### Teams

Whoever wears the same trousers is in one team, as in Quake, and that's what `teamplay` and `say_team` go by. Players of QuakeWorld's protocol hear the name of it: `red` for 4, `blue` for 13, and `t6` for 5 and so on. What a player says to be their `team` is only for the game's program, which reads it with `infokey`.

What the host says with `serverinfo NAME VALUE` reaches these players too, a second later at most, up to 512 bytes of it in all.

Quake's own protocol has no message for the rules. Its players hear them in lines that begin with `//`, as from FTEQW: `//fullserverinfo` with all of them when a level begins, and `//svi` with each that changes. Other engines take these for comments. Our client reads them, so its list of players has the teams there too.

### Hexen II

Its games only go over QuakeWorld's protocol, with what FTEQW has added to it for Hexen II: how big, how bright and how see-through a thing is, and a player's mana, artifacts, rings and puzzle pieces. The rest is a message of our own that only our clients ask for: what `qcserver.HexenEvent` has, such as clouds, lightning and the tints of the view. FTEQW's client gets of those what it has a message for, plaques among them. Whoever asks for Quake's protocol, or lacks the additions, hears why they can't join.

- **Each player's class** comes from `cl_playerclass` in what their machine says about them, as in FTEQW.
- **Nobody guesses ahead.** Players in Hexen II fly, crouch, get hasted and pushed, and QuakeWorld's rules know nothing of that. So the server moves them by the game's own rules, and a key does something once a packet has gone there and back.
- **A hub's levels stay as they were left** for all who play together, and each takes along what they have. In a deathmatch every level starts anew.

With the levels of the demo from November 1997, up to three of our own clients played in one game on one machine, together and against each other. They changed levels by the game's own passages, used artifacts, read plaques and kept their puzzle pieces. FTEQW's client of July 2026 joined bqserver there: it fought, talked and died beside one of ours, and showed its class, its weapon, its mana and its health. We haven't tried any of it over a slow connection, nor with the whole game or the mission pack.

### What stays out

The short message for nails. Players of QuakeWorld who don't know chunks get no files. A camera that a program sets elsewhere doesn't show, and changes to `sv_friction` and `sv_accelerate` count from the next level. In Hexen II, nobody sees the colours that another player chose.

## Recording a game

A `Recorder` writes down what one player sees, as this server would say it to a `QuakeSpasm`. It takes a `View`, events and scores, so a client can record a game that runs on another machine too, and begin in the middle of a level:

```rust
let recorder = serve.Recorder.new(game.server, player, view, scores, rules, translation)?
for messages in recorder.tell(view, events, scores) { demo.push_frame(mut file, demo.Frame { angles, messages }) }
```

## Players are strangers

- They can steer themselves, say who they are, talk, leave, and ask for `ping` and `status`. Everything else goes to the program, if it wants to know, or nowhere. Nobody can pause the game or change the level, and nobody can cheat until the host sets `sv_cheats 1`.
- What makes no sense ends the packet that it's in, and changes nothing. A fuzzer has one player send junk, commands in the wrong order and level changes in between, while the other has to play on undisturbed. Another does that in QuakeWorld's protocol.
- Each may ask for ten things a second after a first forty, and say one. Quake lets a player flood everyone's screen.
- Names and messages lose Quake's second alphabet, and what nobody can type. So nobody can have a name that looks like another's, or that the host can't write down, and nothing tells the host's terminal what to do.

## Differences

- **Everyone hears of a new `fraglimit`** and the other rules that lists of servers show, a second later at most. QuakeWorld's clients get it as a setting too, for the programs that they run. In Quake only some settings do that.
- **Joining players wait until the last level is out of the way.** QuakeSpasm forgets it a frame after `reconnect`, and with it what came too early.
- **A tap on a key counts, even if it was shorter than a frame.** In Quake the last packet before a frame is the only one that counts.
- **Whoever falls silent for half a second stands still.** In Quake they run on until the connection is given up, off a ledge if there's one.
- **A turned head stays turned.** After a teleporter, the player's machine goes on about the old angles for as long as a packet takes there and back. Quake takes them, so the view flickers.
- **Descriptions always have their length with them.** FTEQW leaves that out unless `sv_csqcdebug` is 1, and a program that reads too little then breaks the connection. FTEQW's client reads both.
- **A player's half may ask a hundred things a second.** In FTEQW there's no limit.
- **Fair shots go back 200 milliseconds at most, and hit monsters too.** FTEQW goes back as far as a player's connection takes, and only for other players.
- **A player gets no file of id's from here.** FTEQW and mvdsv keep back what's in a PAK of id's. Here it also stays if it's unpacked.
- **Those who watch don't run any of the game's program.** In QuakeWorld they do, if it has `SpectatorConnect`, `SpectatorThink` or `SpectatorDisconnect`.
- **What others say to a player alone stays with that player**, also if somebody watches through their eyes. The game's own words to them show.
- **`status` doesn't say where players are.** Quake tells everyone the others' addresses.

| File | |
|---|---|
| [service.blood](service.blood) | The game as a whole: who comes, what they ask, what they hear |
| [seat.blood](seat.blood) | One player, from the connection up to the game |
| [opening.blood](opening.blood) | What a player's machine needs to know to load a level |
| [sight.blood](sight.blood) | What a player sees in a frame |
| [world.blood](world.blood) | How players with QuakeWorld's protocol get into a level |
| [world_sight.blood](world_sight.blood) | What they see, as changes to what they saw before |
| [steps.blood](steps.blood) | How they move |
| [watching.blood](watching.blood) | Those who only watch |
| [far_half.blood](far_half.blood) | What the game's program and the one on a player's machine say to each other |
| [gifts.blood](gifts.blood) | Files of the level for those who lack them |
| [hexen.blood](hexen.blood) | What only Hexen II has |
| [notice.blood](notice.blood) | What happens in the game, as messages |
| [board.blood](board.blood) | Names, colours and scores |
| [recorder.blood](recorder.blood) | The game of one player, for a recording |
| [mail.blood](mail.blood) | Messages in portions of the right size |
| [plain.blood](plain.blood) | Text without colours, but for the brackets and lamps in what players say |
