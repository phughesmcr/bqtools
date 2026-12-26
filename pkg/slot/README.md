# slot

Changes what lies in an `Option`, without a copy of it.

```rust
slot.change(mut s.house) { mut house => house.known.clear() }   // nothing happens if there's no house
```
