# wire

What the connections of every protocol share, whatever goes over them. [nq](../nq/README.md), [qw](../qw/README.md) and [net](../net/README.md) are made with it. The messages themselves are in [protocol](../protocol/README.md).

```rust
let .Some(place) = wire.ServerAddress.from_text("[::1]:26001") else { return .None }
let waiting = wire.Queue.new(1024, 65_536)
waiting.push(move message) catch { wire.Full {} => return .None }
if place.address(26_000) is .Some(to) { datagrams.push(wire.Datagram { to, bytes: waiting.take() }) }
```

It has `caps: []`, so it can't open a connection.

- **`ServerAddress` is where a server is**, as somebody types it: a name or an IP, with a port or without. A name has to be looked up, which `look_up` of [net](../net/README.md) does.
- **`plain_ip` and `plain_address`** turn an address of IPv4 that's written as one of IPv6, `::ffff:192.0.2.1`, into `192.0.2.1`, so that the same machine always has the same address.
- **`Datagram` is a packet and where it goes.** What makes one hands it to whoever has the socket.
- **`Queue` has messages that wait** until the one on its way has arrived. `take` gives as many as can go together. `push` fails with `Full` if too many wait, or if a message is too long to ever go out.
- **`MILLISECOND`, `SECOND` and `TIMEOUT` are lengths of time** in nanoseconds, and `nanoseconds` makes one from seconds. Whoever says nothing for a `TIMEOUT`, which is a minute, is gone.
