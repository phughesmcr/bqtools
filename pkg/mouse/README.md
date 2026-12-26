# mouse

Holds the pointer in a game's window, and says how far the mouse moves meanwhile. [bqwindow](../../apps/bqwindow/README.md) turns the player's head with it. Blood's `ui` tells where the pointer is, but that ends at the edge of the screen.

```rust
provide { ui.WindowHost, mouse.Live } {
    mouse.System.open()    // before the window opens
    defer mouse.System.close()
    let window = ui.Window.open(1280.0, 800.0, "game", .Dark, .Standard { min_w_pt: 320.0, min_h_pt: 200.0 })
    let motion = mouse.Motion {}
    loop {
        // Take the window's events, and then:
        if mouse.System.hold(is_playing) { mouse.System.take(mut motion) }
        turn(motion.x, motion.y)
    }
}
```

`hold` is a wish, and a game repeats it in each round of its loop. It gets the mouse at once when it starts. When the player goes to another window, the system has it back, until the pointer is over the game again. `hold(false)` lets go, such as for a menu.

A `Motion` is what the mouse did since the last one: how far it went, and which buttons went down. It's the mouse's own count, before the system speeds up fast motions, so the same way of the hand is always the same turn of the head. Only a Mac's trackpad and Apple's Magic Mouse keep the system's acceleration.

## How it reaches the system

There's no C. The functions of the system are declared in two files, and what they hand over stays in there:

**On a Mac** a monitor of AppKit sees each event of a window before `ui` does, and passes it on. Core Graphics has the mouse's own count in the same event. So the system's acceleration needn't be switched off, as other engines do.

**On Linux** a second connection to the X server hides the pointer over the window, reads the raw events of XInput, and puts the pointer back into the middle after each motion. It needs libXi and libXfixes. Without them `hold` says no, and a game goes on with its keys.

Wayland lets only the connection that owns a window hold the pointer, and `ui` keeps that to itself. So on Wayland `open` empties `WAYLAND_DISPLAY` for the program, and `ui` opens its window on Xwayland. Without Xwayland, the mouse isn't held.

Nobody has tried it on Linux with a real mouse yet, only with made events. A pointer that says where it is and not how far it moved, such as that of some virtual machines, turns the view wildly there.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
