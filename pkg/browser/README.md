# browser

Finds games to join, for a list of servers: on the network at home, and through masters, which know QuakeWorld's servers everywhere.

```rust
let search = browser.Browser.new()
search.ask_neighbours(std.sys.Net.local_addrs()?)
while !search.is_done() {
    while socket.receive(mut packet) is .Some(from) { search.receive(now, from, packet.view_of()) }
    search.tick(now)
    for letter in search.take_letters() { socket.send(letter.to, letter.bytes) }
    show(search.servers())
}
```

- **Both kinds are in one list.** `Server.kind` says whether to join with the `Guest` of [net](../net/README.md), or with that of [qw](../qw/README.md). A server that speaks both is there once, as one of QuakeWorld.
- **`ask` is for one address**, such as a favourite or one that somebody typed, and `ask_master` for all that a master lists. The package knows no master, so whoever uses it brings the addresses.
- **The time is a number, and packets are bytes**, so a test needs no network. It has `caps: [.Net]` only because `net` does.

[`bqserver find`](../../apps/bqserver/README.md#who-else-plays) is this in a terminal.

## Nobody gets more than they asked for

- **Only the first answer of somebody who was asked counts**, and only for two seconds.
- **A search has 2,048 addresses at most**, sends each two packets of up to 16 bytes, and 400 a second in all.
- **A master can't point us at somebody.** It gets 32 servers on one machine, and none on a network at home, unless it's there too.
- **Names come from strangers.** They are cut to 64 bytes, and can have any byte in them. `serve.readable` makes them fit for a terminal.

A fuzzer has tried 32,000 searches with damaged answers.

## Differences

- **It asks each neighbour at home, and doesn't shout.** Quake sends one packet to everybody on the network. For that, a program has to call C, and Wi-Fi loses such packets more often than others. This asks 254 addresses, those that differ in the last number only, and takes some four seconds. On a larger network, name the server. A machine that is on the internet with no router in between asks nobody.
- **Masters are QuakeWorld's.** Those of Quake, which DarkPlaces and FTEQW ask, speak another language, and the players of QuakeSpasm don't have them.

| File | |
|---|---|
| [browser.blood](browser.blood) | Whom to ask, when, and what came back |
| [places.blood](places.blood) | Which addresses are close by |
