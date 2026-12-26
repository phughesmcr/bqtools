# demo

Reads and writes recorded games: Quake's `.dem` files, and QuakeWorld's `.qwd` and `.mvd`.

```rust
let recording = demo.Reader.new(file)?
while recording.next()? is .Some(frame) {
    let reader = protocol.Reader.new(kind, frame.messages)
    ...
}

let file = demo.start(.None)
demo.push_frame(mut file, demo.Frame { angles, messages: writer.bytes })
```

`QwdReader` and `MvdReader` work the same way, and `push_qwd` writes. Nothing here writes `.mvd` files.

It has `caps: []` and copies nothing of the file. What the bytes mean is up to [protocol](../protocol/README.md) for `.dem`, and to the `Listener` of [qw](../qw/README.md) for the others.

- **It can go into a file bit by bit**, as no length of the whole comes first.
- **A recording that was cut off** ends with its last whole record.
- **Damage is an `Error`:** a record longer than any engine writes, or an angle that isn't a number.
- **What mvdsv notes for its own tools** in an `.mvd` is left out, as in FTEQW.

To see what's in one, use [`bqserver demo`](../../apps/bqserver/README.md).
