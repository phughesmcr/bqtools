# chart

The plan of a level, seen from above: a slice at the player's height, and what is under it. [bqterm](../../apps/bqterm/README.md) draws its map from it, and so does [agent](../agent/README.md).

```text
let plan = chart.Plan.new()
let window = chart.Window.around(place, 8.0, 160, 88)             // so many dots, each 8 units wide
plan.move_to(window.grown(), place.z) { at => contents(at)? }?    // asks what fills the points that are new
plan.at(col + 1, row + 1).ink().shade().to_rgb()                  // 0x282F3F, a floor
window.spot(monster.origin)                                       // where to draw a monster
chart.Canvas.of(plan)                                             // the walls and floors, to draw on
```

- **It knows no level.** The caller says what fills a point, as `bsp.WATER` or `bsp.SOLID`, so the level can also be one that nobody has compiled.
- **It keeps what it knows.** While the height and the size of the dots stay the same, a plan that moves only asks about the dots that come into view. If a question fails, it stays as it was.
- **North is up**, and the dots lie the same way wherever the window is.

An `Ink` is what a dot shows, from rock to the player, and a `Shade` is its colour or a light on it.
