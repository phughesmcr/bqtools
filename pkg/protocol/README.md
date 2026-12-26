# protocol

What a Quake server and its players tell each other, as bytes and as values. A recorded game is made of the same messages.

```rust
let reader = protocol.Reader.new(protocol.NETQUAKE, bytes)
while reader.next()? is .Some(message) {
    match message {
        .Print { text } => console.print(text)
        .Update { entity, changes } => looks[entity] = baselines[entity].with(changes)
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

- **`Message`** is what a server says, and **`Request`** what a player's machine does. The values are the same for every protocol, so nothing else has to know which one it is.
- **A level starts with `Welcome`**, which names the protocol. From there on, both `Reader` and `Writer` use that.
- **An `Update` is what differs** from how the entity was at first. `Look.changes` makes one, and `Look.with` applies it. It never builds on the update before, as that one may have got lost.
- **`Writer.push` adds a whole message or nothing.** It fails with `Unfit` if the protocol has no number for a model, a sound or an entity.
- **`Reader.byte`, `Writer.coordinate` and so on** are the parts that messages are made of. [qw](../qw/README.md) makes QuakeWorld's own of them.

## Bytes from strangers

Whatever the bytes are, the answer is a message or an `Error`:

- A length never comes from the bytes, but from where they end. A message takes some 24 bytes of memory for each of its own at most.
- A place, an angle or a time that is infinite, or no number, is an `Error`. It would spoil all that's computed with it.
- After an `Error` the rest is lost, as nobody knows where the next message starts.
- What a server wants to run on a player's console is a `Command`, and what a player wants to run on the server is one too. They are only text here. Whoever runs them has to decide what a stranger may do.

Two tests make up bytes. One wants an end without a trap, and the other wants that all that can be read can also be written, and is the same when read again. A fuzzer has tried 680,000 inputs.

## How it was checked

`bqserver demo` reads the 22 recordings of Quake, its two mission packs, `dopa`, Quoth, Copper and LibreQuake, in protocols 15 and 999, with 2.0 million messages. We wrote each message again. All of them had the same value, and 98.8% the same bytes. The others are `Status` messages: old servers send some zeros that the protocol lets them leave out, or a bit that means nothing.

## Differences

- **Numbers that are too large become the largest.** Quake cuts off the upper bits, so that 260 rockets are 4, and a place past 4096 is at the other end of the level.
- **An update has every change.** Quake leaves out a move of less than a tenth of a unit, and slow things lag behind a little.
- **Protocol 999 with a flag that nobody knows is refused.** QuakeSpasm warns and goes on, but any message could have another form then.
- **Those of DarkPlaces and the ones that FTEQW adds to these aren't here.** Both engines speak 666 or 999 with those who don't ask for more.

| File | |
|---|---|
| [message.blood](message.blood) | What a server says |
| [request.blood](request.blood) | What a player's machine says |
| [look.blood](look.blood) | An entity, and what changes about it |
| [status.blood](status.blood) | Health, ammunition and the rest about a player |
| [reader.blood](reader.blood), [writer.blood](writer.blood) | From bytes, and to bytes |
| [protocol.blood](protocol.blood) | How the protocols differ |
| [codes.blood](codes.blood) | The byte that each message starts with |
| [error.blood](error.blood) | What can be wrong |
