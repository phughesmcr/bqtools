# collide

Reads a level and says what stands in the way in it: whether a box can move from here to there, what fills a place, and what can be seen from where.

```rust
let level = collide.Level.from_bytes(bytes)?
let world = level.models[0]
let hull = level.trees.nearest_hull(world.head_nodes, level.trees.hulls.hull_for(size))
let way = level.trees.trace(world.head_nodes, hull, collide.Course { start, end, size }, .Walls)?
if !way.is_clear() { .. }  // it got to `way.end`, and `way.normal` is the surface that stopped it
```

It reads the levels of Quake, Hexen II, Half-Life and Quake II, and has `caps: []`. It knows only the level. [qcserver](../qcserver/README.md) has the monsters, doors and boxes that move there, and adds what they stop to a trace with `Trace.add`.

- **A box is a point.** The compiler of a level has moved the walls outwards for each of a few sizes, and has made a tree for each. `Hulls` says which sizes those are in which game, and `hull_for` picks one. In such a tree, only the origin of the box counts.
- **Quake II has the solid pieces themselves**, so there a box of any size fits exactly.
- **Doors and lifts are models of the level**, with trees of their own. A trace through one is in the model's own coordinates.
- **What stops a box is up to `Stops`:** walls, also space that is closed to players, or all but empty space.
- **`Visibility`** has what the compiler worked out can be seen from each leaf. `Tree.leaf_at` finds the leaf of a place, and `Tree.open_leaves` those that a box or an eye reaches.
- **`Surfaces`** finds the walls as they are drawn, with their textures and light. Only programs that ask for them need those. A level whose tables for them are damaged has none, and plays all the same.
- **Damage is an error, never a trap.** A level is refused with a `bsp.Error` if a node of its trees comes before its parent, since such a tree could go round in circles. A tree that somebody else built that way ends in `Damaged`.

A server that steps by those rules has to end up where Quake's does, so some sums are in `f64` and some in `f32`, as in the engines that it follows.
