# visit

A game on another machine, or a recording of one, from the player's side. [serve](../serve/README.md) is the other side, and [play](../play/README.md) puts what comes out of here on a screen.

```rust
let who = visit.Who { name: "Ann", colours: 0x45 }
let link = visit.Link.new(place, password)
link.ask(address, who, .Bits, now)
loop {
    while socket.receive(mut packet) is .Some(from) { link.receive(from, packet.view_of(), now) }
    while link.take_due(now) is .Some(due) {
        match move due {
            .Told(.Level(level)) => load(level)
            .Told(.Signon(step)) => link.answer(step, who, visit.OwnFiles {})
            .Told(.Over(ending)) => return ending
            .Snapshot { snapshot, takes } => show(snapshot, takes)
            _ => {}
        }
    }
    link.tick(now)
    if link.is_due(now) { provide { Level(level) } { link.act(input, now) } }
    for letter in link.take_letters() { socket.send(letter.to, letter.bytes) }
}
```

It opens no socket and no file: packets and recordings go in as bytes, packets come out as bytes, and the time is a number. `caps` has `.Net` only because [net](../net/README.md) has a socket too.

- **`Link` is the connection.** Nobody can tell from an address which kind of server is there. So it asks in QuakeWorld's way and in Quake's, and stays with the first server that lets the player in.
- **`Film` is a recording**: a `.dem` of Quake, a `.qwd` of a player in QuakeWorld, or an `.mvd` of a whole game. It can jump, and go faster or slower.
- **`Snapshot` is all that there is to see at one moment**, with what has happened since the last one. It's in the values of [qcserver](../qcserver/README.md), whatever the protocol, so a client shows it as it shows its own game.
- **`Ending` says why it's over.** To put that in words is up to whoever shows it.
- **A level can wait for its files.** After `wait_for`, `take_due` returns nothing until they've come or the server doesn't give them.

## From a message to a snapshot

- **[QuakeListener](quake_listener.blood) and [WorldListener](world_listener.blood)** each know the messages of one protocol. They check every number that a stranger wrote.
- **[Queue](queue.blood)** holds each snapshot until it's due, so the view goes on at an even pace. [Lag](lag.blood) says how far behind a server the screen stays, from how the last 64 packets came.
- **[WorldLink](world_link.blood)** moves the player's own body ahead on a QuakeWorld server, and corrects it when the server disagrees.

What a server says while a level loads can take 32 MB. After that, the connection is over.
