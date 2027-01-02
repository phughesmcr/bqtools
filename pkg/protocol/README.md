# protocol

What a Quake server and its players tell each other, as bytes and as values. A recorded game is made of the same messages.

```rust
let reader = protocol.Reader.new(protocol.NETQUAKE, bytes)
while reader.next()? is .Some(message) {
    match message {
        .Print { text } => console.print(text)
        .Update { entity, changes } => states[entity] = baselines[entity].with(changes)
        _ => {}
    }
}

let writer = protocol.Writer.new(protocol.FITZQUAKE)
writer.push(.Print { text })?
send(writer.bytes)
```

It has `caps: []`, so it can't open a connection or a file. It knows three protocols:

| | Used by | What it adds |
|---|---|---|
| `NETQUAKE`, 15 | Quake, and every engine since | |
| `FITZQUAKE`, 666 | FitzQuake, QuakeSpasm, Ironwail, FTEQW | More than 255 models, sounds and frames, and see-through entities |
| `RMQ`, 999 | The same but FitzQuake | Places beyond 4096 units, and finer angles, each in several ways, and larger and smaller entities |

- **`Message`** is what a server says, and **`Request`** what a player's machine does. The values are the same for every protocol.
- **A level starts with `ServerInfo`**, which names the protocol. From there on, both `Reader` and `Writer` use that.
- **An `Update` is what differs** from how the entity was at first, and not from the update before, as that one may have got lost. `EntityState.changes` makes one, and `EntityState.with` applies it.
- **`Writer.push` adds a whole message or nothing.** It fails with `Unfit` if the protocol has no number for a model, a sound or an entity.
- **`Deltas` are FTEQW's other way to say what's in sight**, its replacement deltas. They name only what has changed since the message before, and a server that hears of a lost packet says again what was in it. A `Scene` takes them in, and has all the `Seen` things after each. It also knows when something is missing, so that nothing is built on it. This package reads them. Nothing but its [tests](testing/deltas_writer.blood), and those of other packages, writes any.
- **`Reader.byte`, `Writer.coordinate` and so on** are the parts that messages are made of. [qw](../qw/README.md) makes QuakeWorld's own of them.

`ClientEvent` is what the half of a game's program on a player's machine asks of the one on the server. Only QuakeWorld has a message for it, which [qw](../qw/README.md) writes. What carries the messages, such as packets and addresses, is in [wire](../wire/README.md).

## Bytes from strangers

Whatever the bytes are, the answer is a message or an `Error`:

- A message takes at most some 24 bytes of memory for each of its own, and in `Deltas` up to 96, as a thing that's gone takes two bytes there and 192 here. No length is taken from the bytes unchecked. A `Scene` keeps 8,192 things at most.
- A place, an angle or a time that is infinite, or no number, is an `Error`.
- After an `Error` the rest is lost, as nothing says where the next message starts.
- A `Command` is what one side wants to run on the other's console. Here it's only text, and the caller has to decide what a stranger may do.

## Differences

- **Numbers that are too large become the largest.** Quake cuts off the upper bits, so that 260 rockets are 4, and a place past 4096 is at the other end of the level.
- **An update has every change.** Quake leaves out a move of less than a tenth of a unit, so slow things lag behind a little.
- **Protocol 999 with an unknown flag is refused.** QuakeSpasm warns and goes on, but any message could have another form then.
- **DarkPlaces' protocols are missing.** It speaks 666 or 999 with those who don't ask for more.
- **Of FTEQW's additions, a `Reader` knows those that its servers use by default.** A `ServerInfo` names them in its `Extras`, which say what form a message has. The messages themselves are read from any server, as FTEQW's client does: stats with a fraction or a text, names of files that come late, effects with a name, voices and `Deltas`. What FTEQW calls unfinished is refused: times for a smoother look, controls for virtual reality, and long texts about players. So are effects that a mod describes itself (`TE_CUSTOM`, message 67).
- **Message 52 is an achievement if its text starts with `ACH_`**, as all of the rerelease's do. Otherwise it's a sprite that plays once, as in DarkPlaces and FTEQW, which a `Reader` passes over, and 53 is one with larger numbers. FTEQW tells them apart in the same way, but takes a name with a digit, such as `ACH_COMPLETE_E1M7`, for a sprite.
