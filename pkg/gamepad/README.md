# gamepad

Reads the sticks, triggers and buttons of up to four gamepads, and shakes them. [bqwindow](../../apps/bqwindow/README.md) plays with it.

```rust
provide { gamepad.Live } {
    // In each round of the game's loop:
    for (player, pad) in gamepad.System.read().enumerate() {
        let .Some(pad) = pad else { continue }
        let look = pad.right.eased(0.175)
        turn(player, look.x, look.y)
        for name in gamepad.names(pad.buttons) { press(player, name) } // such as GP_A or GP_LTRIGGER
    }
}
```

`read` says what each pad does right now, and there's nothing to open or close. A pad can come and go at any time. It keeps its place as long as it's there, and a new one gets the first that's free. A place without a pad is `.None`. On a Mac, a pad with lights for its number shows it.

A stick is how far it leans to the right and down, each from -1 to 1. `eased` leaves out the middle, where no stick stands quite still, and makes the rest slow and exact near the middle and fast at the edge. The triggers count as buttons, from a fifth of their way on.

`System.shake` moves the motors of the pad at a place for a moment:

```rust
gamepad.System.shake(0, gamepad.Jolt { heavy: 0.8, light: 0.3, lasts: 0.2 })
```

`heavy` is for what's deep and strong, such as an explosion, and `light` for what's quick and fine. A Mac takes them as how strong and how sharp the jolt is, and chooses the motors itself. A pad without motors stays still, and nobody hears about it.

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

- [mac.blood](mac.blood) asks GameController on a Mac. That knows the pads of Xbox, PlayStation, Nintendo and many others.
- [evdev.blood](evdev.blood) reads `/dev/input` on Linux. It looks for more pads every two seconds. Desktops let the player who sits at the computer read a pad, but if `read` says that there's none, look at who may read `/dev/input/event*`.

A jolt goes to Core Haptics on a Mac, as a pattern in its own words. The first one for a pad only starts the engine for it, which can take a while, and the player waits for nothing. On Linux it's an effect that the kernel plays, if the player may write to the pad as well as read it.

**Nobody has tried it with a real pad yet**, so nobody has felt a jolt either. The tests have a pad that GameController makes for this, and made reports of Linux. The calls were tried with a library in between that answers like a pad with motors: on a Mac, Core Haptics took the patterns, and on Linux the bytes were those of the kernel's own headers. A read without a pad takes some 240 ns.

## What it doesn't do

- A fifth pad does nothing. The paddles, touchpads, lights and motion sensors of some pads do nothing, and neither do motors in the triggers.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
