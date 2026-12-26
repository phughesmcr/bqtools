# speaker

Plays sound that a program makes as it goes. [bqwindow](../../apps/bqwindow/README.md) plays what [sound](../sound/README.md) mixes with it.

```text
provide { speaker.Live, std.tasks.PoolTasks } {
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

What a program adds waits in a ring until the system has played it. When the ring runs dry on a Mac, the last sound fades within a few milliseconds and doesn't break off with a click. Tests and programs that want no sound can provide a layer of their own for `speaker.System`.

## How it reaches the system

It's all Blood. The functions of the system that it calls are declared in two files, and what they hand over stays in there:

| File | |
|---|---|
| [speaker.blood](speaker.blood) | The four calls, as a service |
| [output.blood](output.blood) | Which of the two systems takes them |
| [ring.blood](ring.blood) | What waits to be played on a Mac |
| [mac.blood](mac.blood) | The Mac, with Core Audio |
| [alsa.blood](alsa.blood) | Linux, with ALSA |

**On a Mac** the system asks for sound on a thread of its own, which must never wait. So the callback takes no lock and no memory: it reads two counters and copies frames from the ring to where the system wants them. If the ring is in another thread's hands, which only happens after `close`, it plays nothing.

**On Linux** the program hands its frames to ALSA, which has a ring itself and never calls back. PipeWire and PulseAudio have a plugin for ALSA, so sound reaches them too. The library is only looked for in `open`: without it, or without a sound card, `open` says no and a game goes on in silence. When ALSA's ring runs dry, the sound does break off.

This is how long it takes, measured with silence in pieces of 64 frames on a busy M4 Pro, and in a Linux container on it with PulseAudio and no sound card:

| | Mac, by the C that was here before | Mac | Linux |
|---|---|---|---|
| Half of the pieces are taken within | 4.9 ms | 5.0 ms | 1.5 ms |
| 99 of 100 are taken within | 9.3 ms | 10.3 ms | 2.2 ms |
| Gaps in 20 seconds with 25 ms ahead | none | none | none |
| Gaps in 20 seconds with 20 ms ahead | 1 | 3 | none |

The way through the speakers comes on top, and the system decides on that. Nobody has listened to it on Linux with a real sound card yet.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
