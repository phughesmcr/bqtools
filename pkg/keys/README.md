# keys

A key, whatever kind of screen it comes from, and which of them are down.

```rust
let keyboard = keys.Keyboard.new(.Told)
let key = keys.Key { name: .Some("w"), code: 'w', text: "w" }
if keyboard.press(key.name ?? "", key.code, now) { .. }    // it went down, and doesn't only repeat
keyboard.release(key.code)
for name in keyboard.take_released(now) { .. }             // w
```

A `Stroke` is what happens to a key: down, again, up, or all up when the keys go to another window. A key goes up by its `code`, as its name can be another one by then.

Most terminals don't say when a key goes up, and only send its letter again and again. With `.Guessed`, a key counts as down until its letters stop. `next_release` says when to look again if nothing more comes.

The names are those of [console](../console/README.md), which also knows what each key is bound to. A time is any clock in seconds that only goes forward.
