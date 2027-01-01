# gamepad

Reads the sticks, triggers and buttons of up to four gamepads, and shakes them. [bqplay](../../apps/bqplay/README.md) plays with it. We tried it with a PlayStation 5 controller on a Mac, and on Windows by cable and by Bluetooth. **Nobody has tried another pad yet, or a real one on Linux**, only made ones.

```rust
provide { gamepad.Live } {
    // In each round of the game's loop:
    let pads = gamepad.Gamepad.read()
    for player in 0..pads.len() {
        let .Some(pad) = pads[player] else { continue }
        let look = pad.right.eased(0.175)
        turn(player, look.x, look.y)
        for name in gamepad.names(pad.buttons) { press(player, name) } // such as GP_A or GP_LTRIGGER
    }
}
```

`read` says what each pad does right now, and there's nothing to open or close. A pad can come and go at any time. It keeps its place as long as it's there, and a new one gets the first that's free. A place without a pad is `.None`, and a fifth pad does nothing. On a Mac, a pad with lights for its number shows it.

A stick is how far it leans to the right and down, each from -1 to 1. `eased` leaves out the middle, where no stick stands quite still, and makes the rest slow near the middle and fast at the edge, as much as its `exponent` says. The triggers count as buttons, from a fifth of their way on.

`Gamepad.shake` moves the motors of the pad at a place for a moment:

```rust
gamepad.Gamepad.shake(0, gamepad.Jolt { heavy: 0.8, light: 0.3, lasts: 0.2 })
```

`heavy` is for what's deep and strong, such as an explosion, and `light` for what's quick and fine. A Mac takes them as how strong and how sharp the jolt is, and chooses the motors itself. A pad without motors stays still.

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

Paddles, touchpads, lights, motion sensors and motors in the triggers do nothing.

## How it reaches the system

There's no C. The system's functions are declared in four files:

- [mac.blood](mac.blood) asks GameController on a Mac, which knows the pads of Xbox, PlayStation, Nintendo and many others. Core Haptics plays the jolts.
- [evdev.blood](evdev.blood) reads `/dev/input` on Linux, and looks for more pads every two seconds. If `read` finds no pad, look at who may read `/dev/input/event*`. To shake a pad, the player also has to be allowed to write to it.
- [xbox.blood](xbox.blood) asks XInput on Windows, which knows the pads of Xbox and others that act like one. It has no `GP_GUIDE`.
- [hid.blood](hid.blood) reads the pads of PlayStation 4 and 5 on Windows, by cable and by Bluetooth, which XInput doesn't know. [sony.blood](sony.blood) has what they say. A pad that's there both ways counts once.

On Windows, no other pad works unless a program such as Steam has it act like an Xbox's.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
