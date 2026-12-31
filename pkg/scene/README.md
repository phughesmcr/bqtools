# scene

A level as its player sees it: the monsters on their way between two frames of the game, the weapon in the hand, the sparks, the lights and the weather. It follows a game from [qcserver](../qcserver/README.md), or one that [netclient](../netclient/README.md) hears about, and has [render](../render/README.md) draw it. It knows nothing of keys, menus or settings. [play](../play/README.md) adds those.

```text
provide { std.sys.Host, std.tasks.PoolTasks } {
    // Reads the level that a game is on, with its models, its textures and whatever a mod has in their place.
    let scenery = scene.Scenery.load(game)?
    let stage = scene.Stage.new(scenery, player, view, game.server.lasting_events())
    let picture = render.Picture.new(1280, 720)

    // After each frame of the game: what there is to see now, and what has happened.
    stage.see(view, events, scene.Kick {}, scene.Arrival { now, takes: qcserver.FRAME })

    // As often as the screen likes, at any time between two frames.
    let options = scene.ViewOptions { angles, is_still: false, shows_weapon: true, fov: 90.0, pixel_aspect: 1.0 }
    stage.draw(options, [], now, mut picture)
}
```

`stage.list` takes the same and draws nothing. It makes a list for a graphics card, which [drawcalls](../drawcalls/README.md) prepares.

`now` is any clock in seconds that only goes forward. Nothing here reads one, so the tests ask for a picture at any time they like.

## Where things are

| | |
|---|---|
| [stage](stage/stage.blood) | What stands where at any time: the eye, the hand, a camera behind the player, and how much of it all the player wants to see |
| [scenery](scenery/scenery.blood) | What it looks like: textures and models, pictures that replace them, skins, the sky, and boxes for models that aren't there |
| [effects](effects/actors.blood) | What moves by itself between two frames: monsters, beams, explosions, flashes, the effects that files describe, and the marks they leave on walls |
| [hexen](hexen/effects.blood) | What only Hexen II has, such as rain, rubble and glowing hands |

## From one level to the next

Most models are in both levels. `scenery.model_cache()` has them, and `Scenery.load(game, options, cache)` reads only the rest. It reads all of them again if one of their files has changed, or if the player wants them differently.

`Scenery.ready` does the same and also makes every texture that a graphics card will ask for. It needs nothing of the stage, so a task can do it while the last level still shows.

## Effects of a mod

A level reads `effectinfo.txt`, `maps/NAME_effectinfo.txt` and `particles/particlefont.txt`, if the game has them. If a program asks for `NAME.EFFECT`, it also reads `particles/NAME.cfg`, even if that's in the middle of a level. [effects](../effects/README.md) knows what's in those files, and [particles](../particles/README.md) plays it.

- An effect called `TE_EXPLOSION` or `TR_ROCKET` stands for Quake's own. If it has no light, Quake's stays.
- The pictures are in the game under the name in the file, in `particles/` or in `textures/`. A soft white spot stands for one that isn't there.
- [`stage.renew_effects(game)`](effects/changes.blood) goes on with the files as they are now. What flies already goes on by the old ones, marks stay, and the films that nothing shows any more are used again. If something new is wrong in a file, the effects stay as they were, and `stage.effect_mistakes()` says what.
- A name that no file describes shows nothing, unless Quake has something for it. FTEQW shows white dust there.

Quake's own effects are such a file too, in [look](../look/README.md). It counts for each name that the game's files don't have, and `DrawOptions.has_new_look` turns it off.

## Marks on walls

A scorch, a hole or a stain is cut out of the level once, when it comes, and kept in triangles. One on a door or a lift goes along with it, and is gone with it. The sky and water get none, and those on walls that the eye can't see by the level's own table aren't drawn. At most four of about the same size stay in one place, and `MarkOptions` says how many there are in all and how long they stay.

## Differences

Those from other engines are [with play's](../play/README.md#differences).
