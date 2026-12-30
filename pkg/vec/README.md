# vec

Points, directions and angles as Quake counts them, and boxes along the axes. Every package that knows a place in a level uses it.

```text
let way = target.sub(eye)
let (direction, length) = way.to_direction_and_length()    // the engine's `VectorNormalize`, which gives both
let axes = vec.Axes.from_angles(way.to_angles())    // what's ahead, to the right and above
let body = vec.Bounds.upright(16.0, -24.0, 32.0).moved(origin)
body.touches(door)                             // whether two boxes meet
```

`vec.Vec3F64` and `vec.BoundsF64` are the same in `f64`, for tools that work out places from other places many times over.

Nothing in it works out a sum in another order than the engines do. A monster would end up a hair away from where it does in Quake, and a recording would run differently.
