# mouse

Holds the pointer in a game's window, and says how far the mouse moves meanwhile. [bqwindow](../../apps/bqwindow/README.md) turns the player's head with it. Blood's `ui` tells where the pointer is, but that ends at the edge of the screen.

```text
provide { mouse.System } {
    let motion = mouse.Motion {}
    loop {
        // Let `ui` or the like take the window's events, and then:
        if mouse.System.hold(is_playing) { mouse.System.take(mut motion) }
        turn(motion.x, motion.y)
    }
}
```

`hold` is a wish, and a game repeats it in each round of its loop. It gets the mouse at once when it starts. When the player goes to another window, the system has it back, until the pointer is over the game again. `hold(false)` lets go, for a menu say.

A `Motion` is what the mouse did since the last one: how far it went in points, with the system's own acceleration, and which buttons went down.

This is the only package here with C of its own, because AppKit tells about motions only in the events of a window:

| File | |
|---|---|
| [mouse.blood](mouse.blood) | The two calls, as a service |
| [mouse_mac.m](mouse_mac.m) | What they do on a Mac |
| [mouse_none.c](mouse_none.c) | On other systems `hold` always says no, so a game goes on with its keys |

A package that depends on it needs `allow_ffi: true` on its `Dep`.
