# ear

Hears what's typed into a program that has other things to do than to wait for it.

```rust
pub fn main() -> u8 {
    provide { std.sys.Host, std.sys.Threads.Live, ear.Helper.Live } {
        let ear = ear.Ear.new()
        let status = serve(mut ear)
        ear.close(status)
        status
    }
}
```

In `serve`, the program waits with a poller of its own, also for the network:

```rust
ear.listen(mut poller, KEYBOARD)
while !is_over {
    let _ = std.sys.Poll.wait(mut poller, mut events, .Some(ear.patience(until_the_next_frame)))?
    match ear.hear(mut poller, events) {
        .Words(words) => typed.push_bytes(words.view_of())   // any part of what somebody types
        .End => is_ended = true                              // it says so once
        .Silence => {}
    }
}
```

On Linux and on a Mac the system tells the poller that something came in. Windows does that only for the network, so there a thread reads, and wakes the poller. That thread can't be stopped while it waits for a line. So on Windows `close` ends the program with that status if the thread still waits, and has to come last.
