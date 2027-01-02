# vec

Points, directions and angles as Quake counts them, and boxes along the axes. Every package that knows a place in a level uses it.

```text
let way = target.sub(eye)
let (direction, length) = way.to_direction_and_length()    // the engine's `VectorNormalize`, which gives both
let axes = vec.Axes.from_angles(way.to_angles())    // what's ahead, to the right and above
let body = vec.Bounds.upright(16.0, -24.0, 32.0).moved(origin)
body.touches(door)                             // whether two boxes meet
body.common(door)                              // the box that is in both, or none if they miss
```

`vec.Vec3F64` and `vec.BoundsF64` have the same methods in `f64`, for tools that work out places from other places many times over. `vec.point` makes one, as `vec.vec3` does in `f32`, and `from_vec3` and `to_vec3` go from one to the other. Only `f64` has `middle_of` some points and `area_of` a flat shape.

There's no box around nothing: `from_points` gives none if there are no points. The least and the greatest of two numbers are those of IEEE 754, so a NaN is neither, and -0 is less than 0.

QuakeC's `vlen` and `normalize` are functions of their own, `vec.vlen` and `vec.normalize`. Ironwail adds in `f64` for a program, and in `f32` for its own physics, so they differ from `length` and `normalized` in the last bit, and for what's very short or very long.

Nothing in it works out a sum in another order than the engines do. A monster would end up a hair away from where it does in Quake, and a recording would run differently.
