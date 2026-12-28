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
            _ => {}   // QuakeWorld's, which only come with speaks_world
        }
    }
    host.tick(now)
    for letter in host.take_letters() { socket.send(letter.to, letter.bytes.view_of()) }
}
```

- **`Host` is the server's side, and `Guest` a player's.** Packets go in and come out as bytes, and the time is a number that you pass in, so a test can lose, repeat and forge packets.
- **`Socket` is the only part with `caps: [.Net]`.**
- **There are two ways to send.** What goes through `send` arrives, once and in order. What goes through `send_loose` can get lost, and is right for what the next frame says again anyway.
- **It speaks as Quake does.** QuakeSpasm and FTEQW have joined.
- **A host can let players of QuakeWorld in too**, at the same port and on the same seats, with `speaks_world`, and with `refuses_quake` nobody but them. They come as `JoinedWorld`, and what they send as `Packet`, in the form of [qw](../qw/README.md)'s `Channel`. Up to `most_watchers` more can come to watch.
- **A host can close.** With `is_open` false, strangers get no answer, and those who play stay. `locals` is how many play at the server itself, without a connection.

## Packets from strangers

UDP says who sent a packet, and that can be a lie. So a stranger has to prove their address, as with TCP's SYN cookies:

1. A stranger asks to join. The server answers with a number, made from the address, the time and a secret, and **remembers nothing**.
2. The number is in a console command that every Quake carries out: `cmd join 1234` makes it send `join 1234` back. That's good for two minutes.
3. A player who knows the number does get what's sent to that address. Only now is there a connection.

FTEQW's server does the same for these players, and QuakeWorld asks for such a number in a way of its own.

- **A small packet gets no large answer.** The answer to a request to join is at most 2.5 times as long as the request, or 5 times for one that already has the password. All others are cut to texts of 32 bytes, and each address gets 10 a second, after a first 40.
- **What a player sends has bounds.** A player who sends a message without end, or never confirms anything, is out before that takes much memory: `Sizes` says how much.
- **The secret must be new each time.** Take it from `std.sys.Random`.
- **A wrong password takes as long as a right one.** `Host.password` is for players and `Host.watch_password` for spectators. An address gets as many tries as answers. Quake's own protocol has no words for a password, so QuakeSpasm can't join a server that asks for one.

Nothing is encrypted. As in Quake, anybody between a player and the server can read and change everything.

## Differences

- **A server has one port.** Quake opens another for each player, which routers and firewalls don't like.
- **What got lost is sent again after two round trips**, 50 ms to 1 s. Quake waits a second and FTEQW 0.3.
- **The server tells nobody the players' addresses.** Quake tells everybody who asks.
- **A server gives up on a silent player after a minute**, and QuakeSpasm after five.
- **QuakeWorld's `status` gets no answer**, as a stranger could have the long list of players sent to a third person. Lists of servers can ask Quake's way.
- **FTEQW gets QuakeWorld's protocol at once.** It asks both ways, and the server only answers that one.
- **A password counts on the server's own machine too.** FTEQW lets everybody there in without it.
- **There's no IPv6.**
