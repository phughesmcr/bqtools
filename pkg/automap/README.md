# automap

The plan of a level, seen from above: a slice at the player's height, and what is under it. [agent](../agent/README.md) draws the map of `bqagent` from it.

```text
let plan = automap.Plan.new()
let window = automap.Window.around(place, 8.0, 160, 88)             // so many dots, each 8 units wide
plan.move_to(window.grown(), place.z) { at => contents(at)? }?    // asks what fills the points that are new
plan.at(col + 1, row + 1).ink()                                   // what that dot shows, such as `.Floor`
window.spot(monster.origin)                                       // where to draw a monster
automap.Canvas.of(plan)                                             // the walls and floors, to draw on
```

- **It knows no level.** The caller says what fills a point, as `bsp.WATER` or `bsp.SOLID`, so the level can also be one that nobody has compiled.
- **It keeps what it knows.** While the height and the size of the dots stay the same, a plan that moves only asks about the dots that come into view. If a question fails, it stays as it was.
- **North is up**, and the dots lie the same way wherever the window is.

An `Ink` is what a dot shows, from rock to a door. Its colour or its sign is up to you.
