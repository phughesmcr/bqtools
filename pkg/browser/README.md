# browser

Finds games to join, for a list of servers: on the network at home, and through masters, which know QuakeWorld's servers everywhere. [`bqserver find`](../../apps/bqserver/README.md#who-else-plays) is this in a terminal.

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
- **`ask` is for one address**, such as a favourite, and `ask_master` for all that a master lists. The package knows no master, so the caller brings the addresses.
- **The time is a number, and packets are bytes**, so a test needs no network. It has `caps: [.Net]` only because `net` does.

## Limits

- **Only the first answer of an address that was asked counts**, and only for two seconds.
- **A search has at most 2,048 addresses**, sends each two packets of up to 16 bytes, and 400 packets a second in all.
- **A master can't point us at a victim.** It gets 32 servers on one machine, and none on a network at home, unless it's there too.
- **Names come from strangers.** They are cut to 64 bytes, and can have any byte in them. `serve.readable` makes them fit for a terminal.

## Differences

- **It asks each neighbour at home by itself.** Quake sends one packet to everybody on the network, but Wi-Fi often loses those, and Blood can't send them without C. So it asks the 254 addresses that differ in the last number only, in some four seconds. On a larger network, name the server. A machine that is on the internet with no router in between asks nobody.
- **Masters are QuakeWorld's.** Those of Quake, which DarkPlaces and FTEQW ask, speak another language.
