# speaker

Plays sound that a program makes as it goes. [bqwindow](../../apps/bqwindow/README.md) plays what [sound](../sound/README.md) mixes with it.

```text
provide { speaker.System, std.tasks.PoolTasks } {
    if !speaker.System.open() { return }    // there are no speakers
    defer speaker.System.close()
    loop {
        // Keep a twentieth of a second waiting.
        let missing = std.u64.saturating_sub(2400, speaker.System.waiting().to_u64())
        let _ = speaker.System.add(next_frames(missing))
        std.tasks.sleep(std.time.millis(5))?
    }
}
```

A frame is a number for the left and one for the right, from -1 to 1, and 48000 of them make a second. The system turns that into the rate of the speakers or headphones, and changes over when someone plugs in others.

What a program adds waits in a ring until the system's own thread takes it. That thread never waits for the program: there's no lock, and only two counters that both sides read. When the ring runs dry, the last sound fades within a few milliseconds and doesn't break off with a click.

The part for the system is C, because it calls back from a thread of its own:

| File | |
|---|---|
| [speaker.blood](speaker.blood) | The four calls, as a service |
| [speaker_mac.c](speaker_mac.c) | What they do on a Mac, with Core Audio |
| [speaker_none.c](speaker_none.c) | On other systems `open` always says no, so a game goes on in silence |

A package that depends on it needs `allow_ffi: true` on its `Dep`.
