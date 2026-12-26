# gamepad

Reads the sticks, triggers and buttons of a player's gamepad. [bqwindow](../../apps/bqwindow/README.md) plays with it.

```rust
provide { gamepad.Live } {
    // In each round of the game's loop:
    if gamepad.System.read() is .Some(pad) {
        let look = pad.right.eased(0.175)
        turn(look.x, look.y)
        for name in gamepad.names(pad.buttons) { press(name) } // such as GP_A or GP_LTRIGGER
    }
}
```

`read` says what the pad does right now, and there's nothing to open or close. A pad can come and go at any time. Without one it's `.None`.

A stick is how far it leans to the right and down, each from -1 to 1. `eased` leaves out the middle, where no stick stands quite still, and makes the rest slow and exact near the middle and fast at the edge. The triggers count as buttons, from a fifth of their way on.

## The buttons

`gamepad.NAMES` has the names, in the order of their bits. They're FTEQW's, and they go by the place on the pad of an Xbox:

| Name | |
|---|---|
| `GP_A` `GP_B` `GP_X` `GP_Y` | Below, right, left and above, of the four on the right. On a PlayStation's pad that's the cross, circle, square and triangle |
| `GP_LSHOULDER` `GP_RSHOULDER` | The upper ones at the front |
| `GP_LTRIGGER` `GP_RTRIGGER` | The lower ones |
| `GP_VIEW` `GP_MENU` | The small ones in the middle, left and right. Others call them back and start, or share and options |
| `GP_LTHUMB` `GP_RTHUMB` | The sticks, pressed down |
| `GP_DPAD_UP` `GP_DPAD_DOWN` `GP_DPAD_LEFT` `GP_DPAD_RIGHT` | The cross for the left thumb |
| `GP_GUIDE` | The one with the maker's sign, if the system lets a game have it |

## How it reaches the system

It's all Blood, with the system's functions declared in two files:

- [mac.blood](mac.blood) asks GameController on a Mac, for the pad that was used last. That knows the pads of Xbox, PlayStation, Nintendo and many others.
- [evdev.blood](evdev.blood) reads `/dev/input` on Linux, where the first pad that it finds counts. It looks for one every two seconds. Desktops let the player who sits at the computer read a pad, but if `read` says that there's none, look at who may read `/dev/input/event*`.

**Nobody has tried it with a real pad yet.** The tests have a pad that GameController makes for this, and made reports of Linux. The calls into Linux were tried with a library in between that answers like a kernel with a pad. A read without a pad takes some 17 ns.

## What it doesn't do

- It doesn't rumble. That can't be tried without a pad in the hand, and each system has a way of its own for it.
- It plays with one pad at a time. The paddles, touchpads, lights and motion sensors of some pads do nothing.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
