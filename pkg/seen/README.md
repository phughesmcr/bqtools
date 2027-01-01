# seen

How a level looks and sounds to a player at one moment, and what the player does there. It only has values, and the same ones wherever the game runs: on this machine, on a server, or in a recording from long ago.

```rust
for thing in snapshot.view.things {
    if thing.model is .Some(id) { draw(names[id.index.to_u64()], thing.origin, thing.angles) }
}
for event in snapshot.events {
    match event {
        .Sound { name, origin, .. } => sound.play(name, origin)
        .CenterPrint { text, .. } => screen.say(text)
        _ => {}
    }
}
```

[qcserver](../qcserver/README.md) and [netclient](../netclient/README.md) say all that they have to say with these. [scene](../scene/README.md), [hearing](../hearing/README.md) and [play](../play/README.md) show it, and needn't know which of the two it came from.

| | |
|---|---|
| [Snapshot](snapshot.blood) | All of it at one moment: a view, what has happened since the last one, and everyone's score |
| [View](view.blood) | What stands where, where the eye is, and how the player is |
| [Thing](thing.blood) | One entity, as a player sees it, and its [Appearance](appearance.blood) |
| [Status](status.blood) | Health, armour, weapons and the like |
| [Event](event.blood) | Something that happens once: a sound, a text, an explosion, the end of the level |
| [Lasting](lasting.blood) | The events that still hold for somebody who comes later, such as torches and flickering lights |
| [News](news.blood) | What a mod's program tells its other half, on the player's machine |
| [Input](input.blood) | What the player does with the controls |
| [hexen](hexen/events.blood) | What only Hexen II has: its classes, effects and events, and these as bytes |

- **A `ModelId` is a number in the level's list.** qcserver has the names in `server.model_names()`, and netclient in the `FarLevel` with which a level begins.
- **`Event.stand_ins` is for effects that Quake has no picture for.** It says what comes closest among Quake's own.
- **No protocol is here.** Each has its own bytes for these values, in [protocol](../protocol/README.md) and [qw](../qw/README.md). Only Hexen II's events have some here, as other engines have no messages for most of them.

It opens no file and no connection. Its `caps` name `.Stdio` only because [qcvm](../qcvm/README.md) does, from which it has the number of an entity.
