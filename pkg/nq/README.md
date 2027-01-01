# nq

The connection between a Quake server and a player, and what strangers ask such a server. "NQ" is short for NetQuake, which is what players call Quake's own protocol, to tell it from QuakeWorld's. That one is in [qw](../qw/README.md).

```rust
let guest = nq.Guest.new(server, nq.Sizes {}).with_password(b"swordfish")
loop {
    while socket.receive(mut packet) is .Some(from) { guest.receive(now, from, packet.view_of()) }
    for news in guest.take_news() {
        match news {
            .Welcome => {}
            .Message { bytes } | .Loose { bytes } => game.receive(bytes)
            .Over(ending) => return ending
        }
    }
    guest.send_loose(moves)
    guest.tick(now)
    for bytes in guest.take_packets() { socket.send(guest.server, bytes) }
}
```

It has `caps: []`: packets go in and come out as bytes, and the time is a number, so a test can lose, repeat and forge packets. The socket is that of [net](../net/README.md), and so is the server's side. What the messages say is up to [protocol](../protocol/README.md).

- **`Guest` gets the player in**, and then carries what the player and the server say.
- **`Channel` is one end of a connection.** What goes through `send` arrives, once and in order. What goes through `loose` can get lost, and is right for what the next frame says again anyway.
- **`Guest.send_now` is for a key**, which has to arrive and can't wait for others. Until its receipt comes, `Guest.renew` sends it again with what the player does by now. Both have the same number, so the server takes the first that gets there and drops the other.
- **`Guest.probe` measures the way** and holds nothing up. It sends the last piece's number again. A server answers that with a receipt, because the first one can have got lost.
- **`Sizes` says how much a message may have**, and how much may wait. Whoever sends more is out.
- **`Question` and `Answer` are for strangers**: whether they may play, and what goes on at a server. With `Guest.asks_qw_too`, the question says that the player also asks in QuakeWorld's protocol, as FTEQW's does. A server that knows both then answers in that one only.
- **`password_number` is what stands for a password.** The protocol has no words for one, so ProQuake's players send a number. QuakeSpasm can't.

## Differences

- **What got lost is sent again after two round trips**, 50 ms to 1 s. Quake waits a second and FTEQW 0.3. On a way that turns out to be slower, all pieces wait longer until one arrives at the first try.
- **A loose message whose number is far ahead of the last one is dropped.** Quake would take all that come after it for old ones, so one made-up packet could silence a player.
- **An answer about a player doesn't say where they are.** Quake tells everybody who asks.
