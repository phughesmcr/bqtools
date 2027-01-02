# netserver

Lets players on other machines into a game. It stands between [qcserver](../qcserver/README.md), which plays the game, and [net](../net/README.md), which carries bytes: it lets players in, does what they ask for, and tells each of them what they see.

```rust
let service = netserver.Service.new(move host, protocol.RMQ, game.server, game.map, game.mod_name(), translation)?
loop {
    while socket.receive(mut packet) is .Some(from) { service.host.receive(now, from, packet.view_of()) }
    service.hear(mut game.server, now)
    service.hand_out(game)
    let _ = game.frame(1.0 / 72.0)?
    let events = game.server.take_events()
    service.tell(mut game.server, events, now)
    for datagram in service.host.take_datagrams() { socket.send(datagram.to, datagram.bytes) }
}
```

[bqserver](../../docs/playing/server.md#start-it) is a server of this kind. Its [hosting.blood](../../apps/bqserver/serve/hosting.blood) has the whole loop, with changes of level.

- **It speaks Quake's protocols 15, 666 and 999.** A server picks one for everyone. In 15, id's own, what has a number too large for it stays unseen. QuakeSpasm 0.97.0 has joined in each.
- **It speaks QuakeWorld's protocol 28 too**, in the same game, to every client that asks for it. FTEQW's has joined, and ezQuake's hasn't been tried. What only these players need is in the folder [qw](qw).
- **Each player only hears of what may be in sight**, and only of what differs from how it began.
- **The host can play too.** A player who joins with `qcserver.Server.join` before the service opens is on everyone's list. [play](../play/README.md) does it like that.

## Without lag

In Quake's protocol, a key does something once a packet has gone to the server and back, unless the player's program works it out ahead as [ours](../netclient/README.md#moving-at-once) does. In QuakeWorld's, the player's machine works out each step at once, and the server takes the same steps by the same rules, those of [movement](../movement/README.md). In Hexen II, and for a player who flies or goes through walls, the server moves them in Quake's way. It says so to our own clients, which then work that out. All else in the game is Quake's: the program, the monsters, the doors and the shots.

With 100 ms there and back and 5% lost each way, a key moved the player after 27 ms over QuakeWorld's protocol, and after 128 ms over Quake's. That was FTEQW's client on e1m1.

- **Nobody gets ahead with long steps.** A player's steps may take as much time as goes by, with half a second saved up at most.
- **A player who falls silent still falls**, and is hit and carried like the others.
- **Each packet gets one answer**, as large as the `rate` that the player asked for allows, from 2,500 to 200,000 bytes a second.
- **Nobody gets in with another version of the level**, since they'd fall through floors that they see. Its entities and its table of visibility may differ. Quake's own protocol has no way to ask.
- **A player whose router gives them another port goes on.**

### Shots at what the shooter saw

What a player sees was so a moment ago, and the shot takes as long again to get here. By then the target is elsewhere. So the server can go back to what the shooter saw, by the setting `sv_antilag`:

| `sv_antilag` | Whose shots |
|---|---|
| 0 | Nobody's: players aim ahead |
| 1, the default | Those for which the game's program asks, with 64 in the flags of `traceline` |
| 2 | Everyone's, in programs that know nothing of it, such as id's |

At 100 ms there and back, 22 and 25 of 180 shots at a running player hit without it, and 157 to 180 with it.

It goes back 200 ms at most. Otherwise players with a slow connection would hit others who have long been behind a wall. And what a player's machine says about the moment only counts to within 50 ms of the delay that its packets have had lately. So nobody can pick the moment that suits a shot best. Only shots go back: rockets and nails fly through the level as it is.

It works for players of Quake's own protocol too, since each of their moves says the time of the last message that they had. In a test with our client at 100 ms there and back, a player shot at whoever was in the middle of the screen. By either protocol, 42 of 100 shots hit with 0, and all of them with 2.

### Weapons that fire at once

Our own clients [run the game's program](../play/README.md#weapons-that-fire-at-once) ahead of the server, for their player alone. The [server's part](qw/foresight.blood) is to tell them when they're wrong:

- **Each packet says what the player's machine takes for the program's state**, in two bytes. The server compares that with its own before it takes the step. If it's the same, nobody says anything.
- **Otherwise the answer has the words that differ**: fields of the player's entity, globals of the program and fields of the world. The next one builds on what surely arrived, as with the things in sight.
- **It tells no more than a step needs.** Whoever changes their client can read all that it gets. So of the globals and the world's fields, only those go out that `PlayerPreThink`, `PlayerPostThink` and [whatever they lead to](../qcserver/foresight/reads.blood) can read, and no text among them that the server has made. What only other code knows stays here, such as when a quad comes back. But if the code for a player's own keys looks at a secret number, each player's machine gets that number. The player's own fields all go out.
- **Such a player has a clock of their own.** Programs ask for the time at every turn, so a shot only falls into the same step at both ends if both have the same. The clock goes by the lengths of the player's steps, and never gets further than 150 ms from the server's.
- **The server's dice stay its own.** Whoever knew how they fall could foresee where a shot spreads to.

Players who don't ask for it have none of that, and the same clock as everything else.

### Slow lines

QuakeWorld's protocol says how much a player's line takes. Quake's own doesn't, so the server sends every frame, and goes by the answers. If frames come later and later and go on doing so, more goes out than the line takes. Then the player gets every second frame, every fourth or every eighth, but at least ten a second. When all has gone well for a while, the server tries more again. If that's too much each time, it waits longer before the next try, up to 80 seconds.

In a simulation with 72 frames a second and a line that takes 25 of them, the answers took 0.1 seconds with this and 1.1 without. Gaps of up to three seconds, 30% loss and 100 ms of jitter changed nothing for a line that's wide enough. We haven't tried a real slow line.

- **What happens between two frames comes with the next**, such as a sound. But a flash that lasts one frame can be missing.
- **If fewer frames don't help**, the way is just long, or far too narrow. Then the player gets all of them again.
- **A line that loses what it can't take**, and lets nothing wait, doesn't show in the answers. There nothing changes.

### Files that a player lacks

With `gives_files`, a server gives players the level, its models, its sounds and the skins that others wear. `hand_out` takes that from the setting `sv_downloads`, whose default is 0. A player only gets what [engine](../engine/README.md#what-a-guest-may-have) lets go, half a megabyte a second at most.

Files go in chunks over QuakeWorld's protocol, as FTEQW and our own clients ask for them. A level of 1.3 MB took our client about 3 seconds at 50 ms.

Whoever hasn't loaded a level after five minutes loses the place to others. With each piece of a file that goes out to them, the time starts again.

### Games with a program for the player's machine

If the game has a `csprogs.dat`, players hear which one it is, and get the file as they get the others. Once theirs runs, the game's program can talk to it: with `SendEntity`, with messages that start with `SVC_CGAMEPACKET`, and with `clientstat` and its relatives. `sendevent` goes the other way. FTEQW's client and ours have both done that here.

- **What got lost is said again**, as it is by then.
- **Descriptions take three fifths of an answer at most**, so there's always room for where the players are.
- **A description has 800 bytes at most, and a message 1,000.** What's longer doesn't go out. The console says that of a description, once in each level.

Players of Quake's own protocol get the game's usual looks.

### Effects of a mod

A program can ask for an effect by a name, which [a file of the mod](../scene/README.md#effects-of-a-mod) describes. Who sees it depends on what they play with, and they need that file themselves:

| | What a program lets go off | What a thing leaves behind it |
| --- | --- | --- |
| Our own players, by QuakeWorld's protocol | yes | yes, for the 64 nearest things |
| FTEQW's, by QuakeWorld's protocol | yes | no |
| All others | what Quake has for it, if anything | no |

### Those who only watch

Players of QuakeWorld's protocol can join [to watch](../../docs/playing/with-others.md#watching). `maxspectators` says how many: 8 by default, and up to 16. They take no player's place.

The game's program doesn't know that they're there, so they can't change how a game goes, unless it has [functions for them](#functions-for-those-who-watch). Everybody reads what they say. What they say to their team, only the others who watch read. In a game where that's too much help, `maxspectators 0` keeps them out.

Or let them see it later, so that nobody can follow an opponent on a second machine. With `spectator_delay 10`, whoever watches a deathmatch sees and hears what was so ten seconds ago, and the scores of then. The most is 60. They still fly and choose a player at once.

- **At the start of a level, the picture stands still** for that time. What they haven't seen when a level ends, they don't get to see.
- **What everyone says comes later too**, their own words included. What they say to each other comes at once.
- **Twenty pictures a second** are enough for it. A minute with 300 things and 8 players takes some 50 MB.
- **It's not for secrets.** The names and the frags are there for everyone who asks the server how the game goes.
- FTEQW's server has no such setting. Its relay for viewers has one, `initialdelay`.

#### Functions for those who watch

A program with `SpectatorConnect`, `SpectatorThink` or `SpectatorDisconnect`, as QuakeWorld's own has, hears of everybody who watches. They run when somebody has come into the level, in every frame, and when somebody goes. `self` is then an entity after those of the players, with `netname`, `origin`, `v_angle`, `button0`, `button2` and `impulse`, and with whomever they follow in `goalentity`. `sprint`, `centerprint`, `stuffcmd` and `infokey` work with it. If the program changes `origin`, that's where they are, and with `fixangle` they look along `angles`.

### Teams

Players with the same trousers are a team, as in Quake, for `teamplay` and `say_team`. Players of QuakeWorld's protocol hear its name: `red` for 4, `blue` for 13, and `t6` for 5 and so on. What a player says to be their `team` is only for the game's program, which reads it with `infokey`.

What the host says with `serverinfo NAME VALUE` reaches these players within a second, up to 512 bytes in all. Quake's own protocol has no message for it, so there it comes in lines that begin with `//`, as from FTEQW. Our client reads them, and other engines take them for comments.

### Hexen II

Its games only go over QuakeWorld's protocol, with FTEQW's additions for Hexen II and a message of our own that only our clients ask for. A client without the additions hears why it can't join.

- **Each player's class** comes from `cl_playerclass`, as in FTEQW.
- **Our own players move at once**, also when they fly, crouch or have haste. QuakeWorld's rules know nothing of that, so in FTEQW's client a key does something once a packet has gone there and back.
- **A hub's levels stay as they were left** for all who play together. In a deathmatch every level starts anew.

Three of our own clients played the demo's levels together and against each other, and FTEQW's client joined. We haven't tried the whole game, the mission pack or a slow connection.

### What stays out

- QuakeWorld's short message for nails.
- Files for players of QuakeWorld who don't know chunks.
- A camera that a program sets elsewhere.
- A change to `sv_friction` or `sv_accelerate` within a level: it counts from the next one.
- In Hexen II, the colours that another player chose.

## Recording a game

A `Recorder` writes down what one player sees, as this server would say it to QuakeSpasm. It takes a `View`, events and scores, so a client can record a game on another machine too, and begin in the middle of a level:

```rust
let recorder = netserver.Recorder.new(game.server, player, view, scores, rules, translation)?
for messages in recorder.tell(view, events, scores) { demo.push_frame(mut file, demo.Frame { angles, messages }) }
```

## Players are strangers

- They can move, say who they are, talk, leave, and ask for `ping` and `status`. Everything else goes to the program, if it wants to know, or nowhere. Nobody can change the level, and nobody can cheat until the host sets `sv_cheats 1`.
- Anyone who plays can `pause` the game for all, as in Quake, and let it go on. Everyone hears who it was. By default nobody can pause a deathmatch, as in FTEQW: `pausable 1` allows it there, and `pausable 0` forbids it everywhere. Those who only watch can't do it.
- What makes no sense ends the packet that it's in, and changes nothing. Fuzzers have one player send junk while another has to play on undisturbed.
- Each may ask for ten things a second after a first forty. What others hear of, such as a message, a new name or a pause, counts as ten. Quake lets a player flood everyone's screen.
- Names and messages lose Quake's second alphabet and what nobody can type, so nothing tells the host's terminal what to do.
- No two have the same name, and those who watch count too. A name also can't pass for a message: `(Ann)`, which would look like a word to the team, becomes `Ann`, and so does `Ann tells you`. Letters of other alphabets can still look like Latin ones.
- Nobody hears of what they can't notice, or a changed client could show where it was. Sounds go to those they reach, and a quarter further. Sparks, bolts and the flash of a gun go to those who could see the place, and to those who fly around and only watch. What a door or lift plays goes to all, as it may go on until they come. So does lava that splashes, as that begins under its surface.
- Passwords stay out of the log, wherever they are in an rcon command, and games' programs can't read those that players say.

## Differences

These are from Quake, where no other engine is named.

- **Names and what players say keep their letters** for guests with our engine or FTEQW, who say so. All others get the nearest that Quake's font has: `Zoe` for `Zoë`.
- **Everyone hears of a new `fraglimit`** and the other rules within a second. In Quake only some settings do that.
- **Joining players wait until the last level is out of the way.** QuakeSpasm forgets it a frame after `reconnect`, and with it what came too early.
- **A tap on a key counts, even if it was shorter than a frame.** In Quake only the last packet before a frame counts.
- **What gets lost in a row is guessed.** When 3 to 19 packets in QuakeWorld's protocol don't come, the last step stands for each, as in QuakeWorld's servers. The buttons stay down, as in FTEQW, where mvdsv lets go of them. The guesses only get the time that the steps which came leave over.
- **A player who falls silent for half a second stands still.** In Quake they run on until the connection is given up, off a ledge if there's one.
- **A turned head stays turned** after a teleporter. Quake takes the old angles that are still on the way, so the view flickers. If the packet with the turn gets lost, a later one says it again.
- **Sounds and sparks go only to those who could notice them.** Quake tells everyone of all of them. QuakeWorld goes by which rooms hear each other, and not by how far a sound carries.
- **Descriptions always have their length with them.** FTEQW needs `sv_csqcdebug 1` for that. Without it, a program that reads too little breaks the connection.
- **A player's program may ask a hundred things a second.** FTEQW has no limit.
- **Shots go back 200 ms at most, and hit monsters too.** FTEQW goes back as far as the connection takes, and only for other players.
- **A player gets no file of id's from here**, also if it's unpacked. FTEQW and mvdsv keep back what's in a PAK of id's.
- **Those who watch have an entity only if the program has a function for them.** In QuakeWorld they always have one, among those of the players. `SpectatorThink` runs once in a frame here, and there for each step that their machine sends.
- **What's said to one player alone stays with that player**, also if somebody watches through their eyes.
- **`status` doesn't say where players are.** Quake tells everyone the others' addresses.
- **One address takes half the places at most**, with a /64 of IPv6 as one, and at least 2, unless it's of the local network or `maxclientsperip` says otherwise.
