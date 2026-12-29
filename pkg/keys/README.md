# keys

The keys of any screen and keyboard: what they're called, and which of them are down.

```rust
let keyboard = keys.Keyboard.new(.Told)
let key = keys.Key { name: .Some("w"), code: 'w', text: "w" }
if keyboard.press(key.name ?? "", key.code, now) { .. }    // it went down, and doesn't only repeat
keyboard.release(key.code)
for name in keyboard.take_released(now) { .. }             // w
```

A `Stroke` is what happens to a key: down, again, up, or all up when the keys go to another window. A key goes up by its `code`, as its name can be another one by then.

Most terminals don't say when a key goes up, and only send its letter again and again. With `.Guessed`, a key counts as down until its letters stop. `next_release` says when to look again if nothing more comes.

[names.blood](names.blood) has the names of Quake's and FTEQW's configs. `keys.name_of("K_uparrow")` is `UPARROW`, and `keys.name_of("ctrl+X")` is `CTRL+x`. [console](../console/README.md) knows what each one is bound to.

A time is any clock in seconds that only goes forward.
