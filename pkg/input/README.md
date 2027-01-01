# input

What a game wants to know of the keyboard and the mouse, and Blood's `ui` doesn't tell: which key it is, whatever it types here, and how far the mouse moves while the window holds it. [bqplay](../../apps/bqplay/README.md) plays with both.

`input.Live` provides the two services, `Mouse` and `Keyboard`. Only the main thread may call them. A package that depends on this one needs `allow_ffi: true` on its `Dep`.

## The mouse

`ui` tells where the pointer is, but that ends at the edge of the screen. A game holds it in the window and turns the player's head by how far the mouse went.

```rust
provide { ui.WindowHost, input.Live } {
    input.Mouse.open()    // before the window opens
    defer input.Mouse.close()
    let window = ui.Window.open(1280.0, 800.0, "game", .Dark, .Standard { min_w_pt: 320.0, min_h_pt: 200.0 })
    let motion = input.Motion {}
    loop {
        // Take the window's events, and then:
        if is_playing && input.Mouse.hold() { input.Mouse.take(mut motion) }
        turn(motion.x, motion.y)
    }
}
```

`hold` is a wish, and a game repeats it in each round of its loop. It gets the mouse at once when it starts. When the player goes to another window, the system has it back, until the pointer is over the game again. `release` ends that, such as for a menu.

A `Motion` is what the mouse did since the last one: how far it went, and which buttons went down. It's the mouse's own count, before the system speeds up fast motions, so the same way of the hand is always the same turn of the head. Only a Mac's trackpad and Apple's Magic Mouse keep the system's acceleration.

## The keyboard

A window tells what a key types, but a hand on `w`, `a`, `s` and `d` goes by the place: a French keyboard types `z`, `q`, `s` and `d` there, and a Russian one no Latin letters at all. `layout` says where each letter is, so a game plays the same on all of them.

```rust
provide { input.Live } {
    let layout = input.Keyboard.layout()
    // On a French keyboard, this is 'w'.
    let place = input.us_character(layout, 'z', false) ?? 'z'
}
```

`layout` has a `Key` for each of the 47 that type letters, digits and signs: what a US keyboard has in that place, and what it types here without Shift and with it. A key that waits for the next one, such as `^` in French, has 0. Players can change their keyboard at any time, so ask again when the window gets back in front.

## How it reaches the system

There's no C. Each file declares the functions of one part of the system, and what they hand over stays in there.

**The mouse of a Mac** is in [appkit.blood](appkit.blood). A monitor of AppKit sees each event of a window before `ui` does, and passes it on. Core Graphics has the mouse's own count in the same event. So the system's acceleration needn't be switched off, as other engines do.

**The mouse on Linux** is in [xinput.blood](xinput.blood). A second connection to the X server hides the pointer over the window, reads the raw events of XInput, and puts the pointer back into the middle after each motion. It needs libXi and libXfixes. Without them `hold` says no, and a game goes on with its keys.

Wayland lets only the connection that owns a window hold the pointer, and `ui` keeps that to itself. So on Wayland `open` empties `WAYLAND_DISPLAY` for the program, and `ui` opens its window on Xwayland. Without Xwayland, the mouse isn't held.

Nobody has tried it on Linux with a real mouse yet, only with made events. A pointer that says where it is and not how far it moved, such as that of some virtual machines, turns the view wildly there.

**The mouse on Windows** is in [rawinput.blood](rawinput.blood). `open` makes a window that nobody sees and that gets what the mouse counts itself, before Windows speeds it up. Meanwhile the pointer is hidden and can't leave the middle of the game's window. A mouse that says where it is, as in a remote desktop, turns the view by how far that moved.

**The keyboard** is in [carbon.blood](carbon.blood) for a Mac, in [user32.blood](user32.blood) for Windows, and in [xkb.blood](xkb.blood) for Linux, which asks the X server or Xwayland, and needs libX11 and libxkbcommon. If the system doesn't tell, `layout` is empty, and a program goes on by what the keys type.
