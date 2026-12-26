# net

Connections between a Quake server and its players, over UDP. What they say to each other is up to [protocol](../protocol/README.md).

```rust
let socket = net.Socket.open(std.sys.SocketAddr.unspecified(26_000))?
defer net.Socket.close(move socket)
let host = net.Host.new(secret, "My server", address, 8, net.Sizes {})
loop {
    while socket.receive(mut packet) is .Some(from) { host.receive(now, from, packet.view_of()) }
    for event in host.take_events() {
        match event {
            .Joined { player } => host.send(player, welcome(player))
            .Message { player, bytes } | .Loose { player, bytes } => game.hear(player, bytes)
            .Left { player, .. } => game.leave(player)
        }
    }
    host.tick(now)
    for letter in host.take_letters() { socket.send(letter.to, letter.bytes.view_of()) }
}
```

- **`Host` is the server's side, and `Guest` a player's.** Packets go in and come out as bytes, and the time is a number that you pass in. Neither knows about a network, so a test can lose, repeat and forge packets as it likes.
- **A host can close.** With `is_open` false, strangers get no answer, and those who play stay. `locals` is how many play right at the server, without a connection.
- **`Socket` is the only part with `caps: [.Net]`.**
- **There are two ways to send.** What goes through `send` arrives, once and in order. What goes through `send_loose` can get lost, and is right for what the next frame says again anyway.
- **It speaks as Quake does.** QuakeSpasm and FTEQW have joined, and others of Quake's engines should be able to. QuakeWorld has a protocol of its own, which is in [qw](../qw/README.md).
- **A host can let players of QuakeWorld in too**, at the same port and on the same seats, with `speaks_world`, and with `refuses_quake` nobody but them. They come as `JoinedWorld`, and what they send as `Packet`. Up to `most_watchers` more can come to watch, on seats besides those of the players. From there on the packets are those of `qw.Channel`, which this keeps. If a router gives such a player another port of the same address, they go on, as long as nobody else there has made up the same number for their packets.

## Packets from strangers

UDP says who sent a packet, and that can be a lie. So the first question is always whether somebody is there at all:

1. A stranger asks to join. The server answers with a number, which is made from the address, the time and a secret, and **remembers nothing**.
2. The number is in a console command that every Quake carries out: `cmd join 1234`. It sends `join 1234` back. That's good for two minutes, as QuakeSpasm can take half a minute to look up the server's name before it answers.
3. Whoever knows the number does get what's sent to that address. Only now is there a connection, and a player in the game.

That's what TCP does with SYN cookies. FTEQW's server has the same idea for these players, and we took it from there. QuakeWorld asks for such a number in a way of its own.

- **A stranger's packet can't be made into a large one.** With what UDP and IP add, the answer to a request to join is at most 2.5 times as long as the request. Less isn't possible with players who don't know of this. All other answers are cut to texts of `LONGEST_TEXT`, 32 bytes, and each address gets 10 a second, after a first 40.
- **What a player sends has bounds.** One who sends a message without end, or never says that anything arrived, is out before it takes much memory: `Sizes` says how much. The same goes for whoever floods a server that is busy with loading a level.
- **No packet traps.** A fuzzer has tried 6,200 series of up to 40 packets on a server, and 125,000 questions and answers.
- **A secret must be new each time.** Take it from `std.sys.Random`.
- **A wrong password takes as long as a right one.** `Host.password` is for those who play and `Host.watch_password` for those who only watch, and neither is in what `JoinedWorld` tells the game. Each address has the 10 tries a second that it has for all else.

Quake's own protocol has no words for a password. ProQuake added a number to the question, for which FTEQW and we take the word itself if it's a number, and a sum over it if not. QuakeSpasm says none, so it can't join a server that asks.

It hides nothing. As in Quake, whoever is between a player and the server can read and change everything.

## Differences

- **A server has one port.** Quake opens another for each player, which routers and firewalls don't like.
- **What got lost is sent again after two round trips**, 50 ms to 1 s. Quake waits a second and FTEQW 0.3, whatever the connection is like.
- **The server tells nobody the players' addresses.** Quake tells everybody who asks.
- **A server gives up on a player after a minute**, and QuakeSpasm after five. A machine that still loads a level says so every few seconds.
- **`status` of QuakeWorld gets no answer.** The list of players is many times as long as the question, and a stranger could have it sent to somebody else. Lists of servers can ask Quake's way.
- **FTEQW gets QuakeWorld's protocol at once.** It asks both ways and takes the first answer, so its question the other way stays without one.
- **A password counts on the server's own machine too.** FTEQW lets everybody there in without it.
- **There's no IPv6.** Neither QuakeSpasm nor FTEQW needs it to join.

| File | |
|---|---|
| [packet.blood](packet.blood) | What every packet starts with |
| [question.blood](question.blood) | What strangers ask, and the answers |
| [channel.blood](channel.blood) | One side of a connection: what gets lost is sent again |
| [host.blood](host.blood) | The server's side of all of them, and who gets in |
| [password.blood](password.blood) | What a server can ask for first |
| [world.blood](world.blood) | How players of QuakeWorld ask to be let in |
| [guest.blood](guest.blood) | A player's side |
| [place.blood](place.blood) | Where a server is, as somebody types it |
| [socket.blood](socket.blood) | UDP |
