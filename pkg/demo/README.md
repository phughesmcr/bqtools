# demo

Reads and writes recorded games: Quake's `.dem` files, and QuakeWorld's `.qwd` and `.mvd`.

| File | Who records it | What's in it |
|---|---|---|
| [.dem](dem.blood) | A player's Quake | What the server sent, and where the player looked |
| [.qwd](qwd.blood) | A player's QuakeWorld | The packets of the server, and every step that the player took |
| [.mvd](mvd.blood) | A QuakeWorld server | What it told all the players, so a viewer can follow any of them |

```rust
let recording = demo.Reader.new(file)?
while recording.next()? is .Some(frame) {
    let reader = protocol.Reader.new(kind, frame.messages)
    ...
}

let file = demo.start(.None)
demo.push_frame(mut file, demo.Frame { angles, messages: writer.bytes })
```

`QwdReader` and `MvdReader` work the same way, and `push_qwd` writes. Only servers make `.mvd` files, and we have none for QuakeWorld, so nothing here writes them.

It has `caps: []` and copies nothing of the file. What the bytes mean is up to [protocol](../protocol/README.md) for `.dem`, and to the `Listener` of [qw](../qw/README.md) for the others.

- **It can go into a file bit by bit.** Records only follow each other, and no length of the whole comes first, so a recording is good at any time.
- **A recording that was cut off**, because the game crashed or the disk was full, ends with its last whole record.
- **Damage is an `Error`:** a record longer than any engine writes, or a player who looks nowhere.
- **What mvdsv notes for its own tools** in an `.mvd` is left out, as FTEQW does.

To see what's in one, use [`bqserver demo`](../../apps/bqserver/README.md).
