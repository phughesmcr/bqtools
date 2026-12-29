# wayfinder

Finds a way through a level for a player on foot. It needs nothing but the level, so it works with any, also one that somebody has just made.

```text
let level = wayfinder.Level.new(file.trees, file.models, file.entities, mode)
let search = level.search(place, .Touch(space))
let _ = search.go_on(level, 100_000, { _ => true })
for leg in search.way() ?? [] { walk(leg.to) }
```

- **It prepares nothing.** A search tries the moves of a player from where they stand, on places 16 units apart: walking, falling, swimming, climbing out, jumping with a run-up, riding a lift and being teleported. So nothing is out of date after a door has moved. `Level.put` says where a door is now.
- **It goes in pieces.** `go_on` looks at so many places and says whether it's done. In a game with others each tick can do a few.
- **The caller says what's known.** A way only leads through places that the closure returns true for, and `.Unknown` as the goal is the nearest that it doesn't.
- **A way tells what's shut.** If there's none without a door that doesn't open by itself, it leads through that, and `Level.first_shut` names it. `Level.openers_of` has the buttons for it.
- **It keeps out of lava, slime and what hurts**, and doesn't fall right beside them.
- **It touches no file**, and reads no clock. The same search gives the same way.

[agent](../agent/README.md) walks by it. For monsters and bots with the re-release's own files there's [nav](../nav/README.md), which is quicker, as those have the ways in them.

## What it leaves out

- Wind, such as from a `trigger_push`, and what throws a player. It goes round them.
- Jumps with rockets or grenades, and swimming against a current.
- More than two doors or lifts that have to be open at the same time.
- Monsters, crates and other players. Whoever gets stuck gives the place to the next search as a trouble, and it goes round.
