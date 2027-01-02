# slot

Changes what lies in an `Option`, without a copy of it.

```rust
slot.change(mut s.house) { mut house => house.known.clear() }          // nothing happens if there's no house
let newest = slot.with(mut s.house) { mut house => house.known.pop() } // what the block returns, or `.None`
```

In Blood 0.0.30 `match` and `is` copy what they find, so a change to that doesn't reach the `Option`. `Option.view_of` only lends it for reading. So both functions take the thing out and put it back, also if the block fails or returns early.
