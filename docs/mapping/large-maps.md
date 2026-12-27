[All pages](../README.md) / Mapping

# Work on a large map

How to see a change sooner, how two people work on one level, and how to use the same brushes many times.

## Sooner to a level

- **While you still build**, leave out `bqvis`, or give it `--fast`, and light without `--extra`.
- **[`--watch`](trenchbroom.md#each-time-the-map-is-saved)** makes the level again whenever you save the map.

## Add or leave out parts of a map

- **A layer** that TrenchBroom leaves out of an export stays in the map that it saves. `bqbsp` leaves it out too, and says how much that was.
- **A box.** To work on one corner of a map, put a brush around it with the texture `region` on all sides. Only what's in its box is in the level, with walls around it. A box of `antiregion` does the opposite: it's solid, and what's in it isn't there. Floors and walls that go on outside of it stay.
- **An entity.** The key `_omitbrushes` with `1` leaves out its brushes.
- **Detail.** `--omit detail` leaves out every `func_detail` and its kin, to show what's left to divide the level.
- **Another map.** With `--add monsters.map`, all that's in `monsters.map` is in the level too, and its world is a `func_group` there. So two people can work on one level, each in a map of their own. Of WADs, only those count that the level's own map names, or `--wad`.

## New entities for an old level

`--only-entities` puts the map's entities into the level that's there, so you can move a monster without lighting the level again. All else in the file stays. If the map has another number of things made of brushes than the level, the level has to be made again, and nothing is written.

If the map is gone, [bqlevel](../reference/bqlevel.md#parts) can change the entities of a level.

## Brushes from other maps

What's in many levels, or many times in one, can have a map of its own. A `misc_external_map` brings in its brushes, and becomes something else that's made of brushes:

```text
"classname" "misc_external_map"
"_external_map" "parts/lamp.map"
"_external_map_classname" "func_detail"
"origin" "256 0 64"
"_external_map_angle" "90"
```

| Key | |
|---|---|
| `_external_map` | The other map, from this map's folder. If it isn't there, a file of that name beside this map will do |
| `_external_map_classname` | What the entity becomes |
| `origin` | Where the other map's `0 0 0` goes |
| `_external_map_angle` | Turns it to the left, in degrees |
| `_external_map_angles` | Three angles instead: how far down, to the left, and over to its right |
| `_external_map_scale` | How much larger it gets: one number, or one for each axis. Below zero it's as in a mirror |

All brushes of the other map come in, whatever they belong to there, and nothing else of it. An `origin` brush among them is the point that a door turns around. The entity keeps its other keys, so `speed` or `_shadow` work as on any other.

If the map isn't there, can't be read, has no brushes or is the level's own, the entity is left out, with a warning. Only the level's own map can bring in others. All of them together can add a million sides.
