# net

The server's side of the connections with its players, over UDP, and a search for servers. How a connection works is up to [nq](../nq/README.md) for Quake's own protocol and to [qw](../qw/README.md) for QuakeWorld's. A player's side is there too.

```rust
let socket = net.Socket.open(std.sys.SocketAddr.unspecified(26_000))?
defer net.Socket.close(move socket)
let host = net.Host.new(secret, net.Settings { name: b"My server".to_vec(), address, max_players: 8 })
loop {
    while socket.receive(mut packet) is .Some(from) { host.receive(now, from, packet.view_of()) }
    for event in host.take_events() {
        match event {
            .Joined { player } => host.send(player, welcome(player))
            .Message { player, bytes } | .Loose { player, bytes } => game.receive(player, bytes)
            .Left { player, .. } => game.leave(player)
            _ => {}   // QuakeWorld's, which only come with speaks_qw
        }
    }
    host.tick(now)
    for datagram in host.take_datagrams() { socket.send(datagram.to, datagram.bytes.view_of()) }
}
```

- **`Host` has all the players of a server.** Packets go in and come out as bytes, and the time is a number that you pass in, so a test can lose, repeat and forge packets.
- **Only `Socket` and `look_up` reach the network**, which `caps: [.Net]` is for. `look_up` finds the address of a server with a name.
- **One `Socket` at `[::]` is open to IPv4 and IPv6.** Whoever comes in by IPv4 has an address of IPv4 here. `Origin` is what a ban and a limit go by: an address of IPv4, or a whole /64 of IPv6, as a provider gives each house one.
- **There are two ways to send.** What goes through `send` arrives, once and in order. What goes through `send_loose` can get lost, and is right for what the next frame says again anyway.
- **It speaks as Quake does.** QuakeSpasm and FTEQW have joined.
- **`Host.settings` is what you choose for a server**: the places, the passwords, who is banned. The other fields say how the game goes, so keep them up to date.
- **A host can let players of QuakeWorld in too**, at the same port and on the same seats, with `speaks_qw`, and with `refuses_quake` nobody but them. They come as `JoinedQw`, and what they send as `Packet`, in the form of `qw.Channel`. Up to `max_watchers` more can come to watch.
- **A host can close.** With `is_open` false, strangers get no answer, and those who play stay. `locals` is how many play at the server itself, without a connection.

## Packets from strangers

UDP says who sent a packet, and that can be a lie. So a stranger has to prove their address, as with TCP's SYN cookies:

1. A stranger asks to join. The server answers with a number, made from the address, the time and a secret, and **remembers nothing**.
2. The number is in a console command that every Quake carries out: `cmd join 1234` makes it send `join 1234` back. That's good for two minutes, and has 56 bits that nobody can guess.
3. A player who knows the number does get what's sent to that address. Only now is there a connection.

FTEQW's server does the same for these players, and QuakeWorld asks for such a number in a way of its own. There, the server reads who somebody is only after it has found the number right.

- **A small packet gets no large answer.** The answer to a request to join is at most 2.7 times as long as the request, or 5.2 times for one that already has the password. All others are cut to texts of 32 bytes, and each address gets 10 a second, after a first 40. Joining counts as one of those too.
- **What a player sends has bounds.** A player who sends a message without end, or never confirms anything, is out before that takes much memory: `nq.Sizes` says how much.
- **The secret must be new each time.** Take it from `std.sys.Random`.
- **A wrong password takes as long as a right one.** `Settings.password` is for players and `Settings.watch_password` for spectators. An address gets as many tries as answers. Quake's own protocol has no words for a password, so QuakeSpasm can't join a server that asks for one.

Nothing is encrypted. As in Quake, anybody between a player and the server can read and change everything.

## Finding games

A `Browser` finds games to join, for a list of servers: on the network at home, and through masters, which know QuakeWorld's servers everywhere. [`bqserver find`](../../docs/reference/bqserver.md#who-else-plays) is this in a terminal.

```rust
let search = net.Browser.new()
search.ask_neighbours(std.sys.Net.local_addrs()?)
while !search.is_done() {
    while socket.receive(mut packet) is .Some(from) { search.receive(now, from, packet.view_of()) }
    search.tick(now)
    for datagram in search.take_datagrams() { socket.send(datagram.to, datagram.bytes) }
    show(search.servers())
}
```

- **Both kinds are in one list.** `Browser.Server.kind` says whether to join with `nq.Guest` or `qw.Guest`. A server that speaks both is there once, as one of QuakeWorld.
- **`ask` is for one address**, such as a favourite, and `ask_master` for all that a master lists. It knows no master, so the caller brings the addresses.
- **The time is a number, and packets are bytes**, so a test needs no network.
- **Only the first answer of an address that was asked counts**, and only for two seconds.
- **A search has at most 2,048 addresses**, sends each two packets of up to 16 bytes, and 400 packets a second in all.
- **A master can't point us at a victim.** It gets 32 servers on one machine, and none on a network at home, unless it's there too.
- **Names come from strangers.** They are cut to 64 bytes, and can have any byte in them. `netserver.readable` makes them fit for a terminal. The same goes for `rules` and `people`, which servers of QuakeWorld send.

## Differences

- **A server has one port.** Quake opens another for each player, which routers and firewalls don't like.
- **A server gives up on a silent player after a minute**, and QuakeSpasm after five.
- **QuakeWorld's `status` gets no answer**, as a stranger could have the long list of players sent to a third person. Lists of servers can ask Quake's way.
- **FTEQW gets QuakeWorld's protocol at once.** It asks both ways, and the server only answers that one.
- **A password counts on the server's own machine too.** FTEQW lets everybody there in without it.
- **A list of servers hears no address of this one**, only `0/0`. Quake and Ironwail can't read that, and then join at the address that the answer came from. Their own servers name one that they think is theirs, which is wrong behind a router.
- **The search finds IPv4 only**, at home and through masters, as those list nothing else. `ask` works with both. A name that has both kinds of address is asked at the one of IPv4, since most servers only listen there.
- **On the local network, each address of IPv6 counts by itself.** Otherwise a ban would be for everybody there.
- **It asks each neighbour at home by itself.** Quake sends one packet to everybody on the network, but Wi-Fi often loses those. So it asks the 254 addresses that differ in the last number only, in some four seconds. On a larger network, name the server. A machine that is on the internet with no router in between asks nobody.
- **Masters are QuakeWorld's.** Those of Quake, which DarkPlaces and FTEQW ask, speak another language.
