# live

Compiles a game's code each time that somebody saves a file of it. [bqplay, bqagent](../../docs/modding/live.md) and [bqserver](../../docs/modding/live.md#on-a-server) then go on with the new program.

```text
let requests: std.sync.Channel<Option<engine.BuildRequest>> = std.sync.Channel.new(live.ROOM)
let builds: std.sync.Channel<engine.Build> = std.sync.Channel.new(live.ROOM)
let compiling = fork { live.work(.None, requests, builds) }
requests.send(.Some(engine.BuildRequest { name: "my mod", words: ["mod/progs.src"] }))?      // the words are those of `bqcc`
loop {
    if (try builds.try_recv()) is .Ok(build) { .. }     // new programs, or what's wrong with the code
    game.frame(..)?
}
```

A task of its own compiles, so no frame waits for that. [qcc](../qcc/README.md) does it in the same process, and writes no file. [engine](../engine/live.blood) has the game go on with a program, and [qcserver](../qcserver/README.md#another-program-while-it-runs) says what becomes of a level.

- **It looks at the files** every 20 ms, and not at what the system says about them, so it works on any disk. It compiles once they have been the same for 5 ms, as an editor may still be writing.
- **It watches what the compiler has read**, so a file that's new in `progs.src` counts from then on, and so does one that was missing. In a folder with a game in Blood, a new file counts as well.
- **`watch.refresh()` is for an app that may wait**, such as [bqagent](../../docs/reference/bqagent.md#with-code-that-changes). It looks once, and only if something has changed does it wait until the file is whole, and compile.
- **A `Build` says when its file was saved**, so an app can tell how long all of it took.
