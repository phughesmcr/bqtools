# demo

Reads and writes recorded games, Quake's `.dem` files. A recording is what the server sent to a player, and where that player looked.

```rust
let recording = demo.Reader.new(file)?
while recording.next()? is .Some(frame) {
    let reader = protocol.Reader.new(kind, frame.messages)
    ...
}

let file = demo.start(.None)
demo.push_frame(mut file, demo.Frame { angles, messages: writer.bytes })
```

It has `caps: []` and copies nothing of the file. What the bytes in a frame mean is up to [protocol](../protocol/README.md).

- **It can go into a file bit by bit.** Frames only follow each other, and no length comes first, so a recording is whole at any time.
- **A recording that was cut off**, because the game crashed or the disk was full, ends with its last whole frame.
- **Damage is an `Error`:** a frame longer than any engine writes, or a player who looks nowhere.

To see what's in one, use [`bqserver demo`](../../apps/bqserver/README.md).
