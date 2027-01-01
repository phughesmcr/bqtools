# speaker

Plays sound that a program makes as it goes. [bqplay](../../apps/bqplay/README.md) plays what [sound](../sound/README.md) mixes with it.

```text
provide { speaker.Live, std.tasks.PoolTasks } {
    if !speaker.Speaker.open() { return }    // there are no speakers
    defer speaker.Speaker.close()
    loop {
        // Keep a twentieth of a second waiting.
        let missing = std.u64.saturating_sub(2400, speaker.Speaker.waiting().to_u64())
        let _ = speaker.Speaker.add(next_frames(missing))
        std.tasks.sleep(std.time.millis(5))?
    }
}
```

A frame is a number for the left and one for the right, from -1 to 1, and 48000 of them make a second. The system turns that into the rate of the speakers or headphones, and changes over when the player plugs in others.

What a program adds waits in a ring until the system has played it. Keep 25 ms or more waiting: with 20, there were gaps on a busy Mac. Tests and programs that want no sound can provide a layer of their own for `speaker.Speaker`.

## How it reaches the system

There's no C. The functions of the system are declared in three files, and what they hand over stays in there:

**On a Mac** the system asks for sound on a thread of its own, which must never wait. So the callback takes no lock and no memory, and only copies frames from the ring. When the ring runs dry, the last sound fades within a few milliseconds.

**On Linux** the program hands its frames to ALSA, which has a ring itself, and through its plugins also reaches PipeWire and PulseAudio. `open` looks for the library, and says no without it or without a sound card. When the ring runs dry, the sound breaks off. It has only been tried with PulseAudio in a container, and never with a real sound card.

**On Windows** the program hands its frames to WASAPI, which shares the speakers with other programs and turns the rate into theirs. Once a second it looks whether the player has chosen others. When the last ones go, `waiting` says that there's no room, and sound goes on with the next. `open` says no if there are none to begin with.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
