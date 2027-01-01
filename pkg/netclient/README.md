# netclient

A game on another machine, or a recording of one, from the player's side. [netserver](../netserver/README.md) is the other side, and [play](../play/README.md) puts what comes out of here on a screen.

```rust
let player = netclient.PlayerInfo { name: "Ann", colours: 0x45 }
let link = netclient.Link.new(server, password)
link.ask(address, player, .Bits, now)
loop {
    while socket.receive(mut packet) is .Some(from) { link.receive(from, packet.view_of(), now) }
    while link.take_due(now) is .Some(due) {
        match move due {
            .Told(.Level(level)) => load(level)
            .Told(.Signon(step)) => link.answer(step, player, netclient.OwnFiles {})
            .Told(.Over(ending)) => return ending
            .Snapshot { snapshot, takes } => show(snapshot, takes)
            _ => {}
        }
    }
    link.tick(now)
    if link.is_due(now) { provide { Around(level) } { link.act(input, now) } }
    for datagram in link.take_datagrams() { socket.send(datagram.to, datagram.bytes) }
}
```

It opens no socket and no file: packets and recordings go in as bytes, packets come out as bytes, and the time is a number. The socket is that of [net](../net/README.md).

- **`Link` is the connection.** Nobody can tell from an address which kind of server is there. So it asks in QuakeWorld's way and in Quake's, and stays with the first server that lets the player in. If a QuakeWorld server has answered, however late, it waits for that one, as FTEQW's servers know both ways. Its question in Quake's way says that it asks in the other too, so a server that knows both only answers in QuakeWorld's, however many packets get lost. Where the player came in but doesn't stay, it says goodbye. With `asks_only_quakes` it asks in Quake's way alone.
- **`DemoPlayer` plays a recording**: a `.dem` of Quake, a `.qwd` of a player in QuakeWorld, or an `.mvd` of a whole game. It can jump, and go faster or slower. Those that FTEQW made with its replacement deltas play too, which is how it records by default.
- **`Snapshot` is all that there is to see at one moment**, with what has happened since the last one. It's in the values of [seen](../seen/README.md), whatever the protocol, so a client shows it as it shows its own game. None of the game's rules are needed for that, so this package knows nothing of [qcserver](../qcserver/README.md).
- **`Told.Effects` has the names of [a mod's effects](../qw/README.md#effects-of-a-mod)** that the server has told so far, so that their files are read before one shows.
- **What the player's own body runs into** is up to the caller, who provides a `movement.Space`, as `Around` above: the level, doors and lifts where the server had them last, and other players.
- **`Ending` says why it's over.** To put that in words is up to whoever shows it.
- **A level can wait for its files.** After `wait_for`, `take_due` returns nothing until they've come or the server doesn't give them.

## From a message to a snapshot

- **[QuakeListener](quake_listener.blood) and [QwListener](qw_listener.blood)** each know the messages of one protocol. They check every number that a stranger wrote.
- **[Queue](queue.blood)** holds each snapshot until it's due, so the view goes on at an even pace. [Lag](lag.blood) says how far behind a server the screen stays, from how the last 64 packets came. After a silence, as when a machine was busy, it shows the present again at once.
- **After a lost packet**, whatever moves goes on for 50 ms at most, so nothing stops and jumps.
- **[QwLink](qw_link.blood) and [Foresight](foresight.blood)** move the player's own body ahead, by QuakeWorld's protocol and by Quake's.

What a server says while a level loads can take 32 MB. After that, the connection is over.

## Moving at once

A key moves the player in the next picture, on every server. `act` works out where to, and the next answers put it right. What's off gets made up for in a tenth of a second, and a teleporter or a new life counts at once.

A QuakeWorld server says which packet it had taken when the player was where. A server of Quake's protocol says only where the player was. Other engines wait there, or guess from the ping. This is what `Foresight` does:

- **It asks for a receipt.** What has to arrive gets one in this protocol, even if it came before. So every server tells in which of its frames a packet got there.
- **It tries the moves from about that time**, and takes the one that leads to where the server says the player is.
- **From there it works out the server's next frames**, with the moves that are still on their way. [movement](../movement/README.md) knows how.
- **It steps back when too little comes true.** That's so if a mod moves players itself. The player then moves as late as without it, until it fits again.
- **It goes by the server's gravity and top speed**, as on `e1m8`. Our server says both, and others tell whoever asks for their rules. If one doesn't answer, the player's next jump tells the gravity. FTEQW never says its top speed. If its host has changed that from 320, the player is off by a few units at times.
- **Whoever stands on a lift stays on it** as it shows.
- **It works after days on one level too.** Quake sends the time as a number of 32 bits, which is only good for a 64th of a second by then. `FineClock` tells what's in between.

Quake's players say each weapon key in one packet, and if that gets lost, so does the key. `QuakeLink` says a key again in every move until its receipt comes, each time with what the player does by then. The server takes the first of these that gets there. The first one goes alone, as another move from the same moment could overtake it, and a shot in both would then come from the old weapon. A second key waits for the first one's receipt, because a server that hears two in one frame knows only the last.

This is what a test of ours measures between our own programs, at 144 pictures a second, with a player who runs, turns, jumps and stops. "Lost" is 5% each way, with 10 ms of jitter at 100 ms and 20 ms at 200 ms.

| From a key to movement | 0 ms | 50 ms | 100 ms | 200 ms | 100 ms, lost | 200 ms, lost |
|---|---|---|---|---|---|---|
| Quake's protocol, before | 39 ms | 80 ms | 137 ms | 235 ms | 148 ms | 260 ms |
| Quake's protocol, now | 11 ms | 12 ms | 12 ms | 16 ms | 11 ms | 12 ms |
| Hexen II, before | 30 ms | 74 ms | 129 ms | 226 ms | 158 ms | 266 ms |
| Hexen II, now | 11 ms | 12 ms | 12 ms | 11 ms | 12 ms | 12 ms |

How far the player on the screen usually is from where the server will have them, in units:

| | 0 ms | 50 ms | 100 ms | 200 ms | 100 ms, lost | 200 ms, lost |
|---|---|---|---|---|---|---|
| Quake's protocol, before | 8.9 | 23.7 | 40.7 | 72.6 | 44.8 | 79.1 |
| Quake's protocol, now | 1.1 | 0.2 | 0.7 | 0.2 | 3.5 | 9.2 |
| Hexen II, before | 8.0 | 25.7 | 45.9 | 83.5 | 56.9 | 96.0 |
| Hexen II, now | 2.7 | 1.1 | 2.2 | 1.6 | 4.2 | 6.4 |

On FTEQW's server, by Quake's protocol on e1m1, 9 of 1,437 answers were a unit or more off without a delay, and 15 of 1,276 at 100 ms with jitter and loss. The worst was 27 units. In water, its players are about a tenth slower than reckoned here. No other server of Quake's protocol was tried.

[lag_tests.blood](../play/together/lag_tests.blood) measures this, without a network and without a clock.
