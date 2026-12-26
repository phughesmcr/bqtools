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

`hold` is a wish, and a game repeats it in each round of its loop. It gets the mouse at once when it starts. When the player goes to another window, the system has it back, until the pointer is over the game again. `hold(false)` lets go, for a menu say.

A `Motion` is what the mouse did since the last one: how far it went, and which buttons went down. It goes by what the mouse itself counts, before the system makes fast motions longer. So the same way of the hand is always the same turn of the head.

Only a Mac's trackpad and Apple's Magic Mouse keep the system's acceleration, and count in points. A finger has too little room without it.

## How it reaches the system

It's all Blood. The functions of the system that it calls are declared in two files, and what they hand over stays in there:

| File | |
|---|---|
| [mouse.blood](mouse.blood) | The calls, as a service |
| [grip.blood](grip.blood) | What's known while a window holds the mouse |
| [mac.blood](mac.blood) | The Mac, with AppKit and Core Graphics |
| [x11.blood](x11.blood) | Linux, with an X server |

**On a Mac** only the events of a window tell how far the mouse moved, and `ui` takes those. A monitor of AppKit sees each of them first and passes it on. Core Graphics has the mouse's own count in the same event. Other engines switch the acceleration off for the whole system instead, and then it stays off if they crash.

**On Linux** a second connection to the X server hides the pointer over the window, reads the raw events of XInput, and puts the pointer back into the middle after each motion. It needs libXi and libXfixes, which it looks for in `open`. Without them `hold` says no, and a game goes on with its keys.

Wayland lets only the connection that owns a window hold the pointer, and `ui` keeps that to itself. So where both are there, `open` empties `WAYLAND_DISPLAY` for the program, and `ui` opens its window on Xwayland, which desktops with Wayland run for older programs. On a desktop without Xwayland, the mouse isn't held.

It counted made motions and buttons right on a Mac, on Xvfb with Openbox, and on Xwayland in Weston. The mouse's own count is tested with made events only, and nobody has tried it on Linux with a real mouse yet. A pointer that says where it is and not how far it moved, such as that of some virtual machines, turns the view wildly there.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
