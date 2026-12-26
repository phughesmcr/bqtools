# live

Compiles a game's code each time that somebody saves a file of it. [bqwindow, bqclient](../../PLAYING.md#for-those-who-write-mods) and [bqserver](../../apps/bqserver/README.md#code-that-changes) then go on with the new program.

```text
let orders: std.sync.Channel<Option<engine.Order>> = std.sync.Channel.new(live.ROOM)
let drafts: std.sync.Channel<engine.Draft> = std.sync.Channel.new(live.ROOM)
let compiling = fork { live.work(.None, orders, drafts) }
orders.send(.Some(engine.Order { name: "my mod", words: ["mod/progs.src"] }))?      // the words are those of `bqcc`
loop {
    if (try drafts.try_recv()) is .Ok(draft) { .. }     // new programs, or what's wrong with the code
    game.frame(..)?
}
```

A task of its own compiles, so no frame waits for that. [bqcc](../../apps/bqcc/README.md) does it in the same process, and writes no file. [engine](../engine/live.blood) has the game go on with a program, and [qcserver](../qcserver/README.md#another-program-while-it-runs) says what becomes of a level.

- **It looks at the files** every 20 ms, and not at what the system says about them, so it works on any disk. It compiles once they have been the same for 5 ms, as an editor may still be writing.
- **It watches what the compiler has read**, so a file that's new in `progs.src` counts from then on, and so does one that was missing. In a folder with a game in Blood, a new file counts as well.
- **A `Draft` says when its file was saved**, so an app can tell how long all of it took.
