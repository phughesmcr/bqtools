# grip

Plays with a gamepad, for any screen: its buttons are keys, one stick walks, and the other one turns the player's head. [bqwindow](../../apps/bqwindow/README.md) and [bqweb](../../apps/bqweb/README.md) play so. How the app comes by what the pad says is its own affair: [gamepad](../gamepad/README.md) reads it from the system, and a browser tells a page.

```rust
let session = play.Session.open(wish, .OnlyView, "$MY_DEFAULTS${grip.DEFAULTS}", now)?
let pad = grip.Pad.new()
// In each round of the game's loop:
let _ = pad.press(mut session, state, now) // the buttons
let _ = pad.steer(mut session, now)        // the sticks
```

Both say whether that changed anything, so that an app knows when to draw. `grip.DEFAULTS` has what the buttons do at first and the settings of the sticks, all of which begin with `joy_`.

In a menu or a question the buttons get around instead, and the left stick counts as the d-pad. Only a menu that waits for a key to choose gets the button itself. `GP_MENU` is Escape at all times, so no config can take the way to the menu away.

- **All other keys need codes below `grip.CODES`**, because the buttons have those from there on.
- **For more than one player**, each has a `Pad`, and `press` and `steer` are about whoever the session is about, inside [`s.for_seat`](../play/README.md) too. `Pad.handed` is for a pad that goes to somebody else: what's down on it already does nothing for them. `is_held` says whether it was used since the app last set that to `false`, and so whether shaking it makes sense.
- **`take` only says which keys the buttons are**, for a pad that is nobody's yet.
