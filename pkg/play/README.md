# play

A game with somebody who plays it: the keys, the console, saved games, and the view and the sound, but no screen or speakers. [bqwindow](../../apps/bqwindow/README.md) puts it in a window and [bqclient](../../apps/bqclient/README.md) in a terminal. [engine](../engine/README.md) runs the game below it, and [render](../render/README.md) draws.

```text
provide { std.sys.Host, std.tasks.PoolTasks, play.Printed.Console } {
    let wish = play.Wish { map: std.path.OsPath.from_str("id1/pak0.pak:maps/e1m1.bsp") }
    let s = play.Session.open(wish, .OnlyView, "seta fov 100\n", now)?
    let picture = render.Picture.new(1280, 720)
    loop {
        // Wait for a key, until `s.next_change()` at most.
        s.key(.Down(play.Key { name: .Some("w"), code: 'w', text: "w" }), now)
        let _ = s.advance(now)?                                 // the game's frames that are due by now
        if s.client.is_over { return }
        if s.draw(1.0, now, mut picture) is .Some(tone) { .. }  // show it with `picture.rgba_into(tone, mut bytes)`
    }
}
```

A time is any clock in seconds that only goes forward, and nothing here reads one. So a test plays a minute in no time, and always the same one.

- **Keys** come as strokes: down, again, up, or all up when the window loses them. A screen that can't tell when a key goes up says so with `s.keyboard.releases = .Guessed`.
- **A mouse** turns the player's head with `s.turn_by(right, down)`, in degrees.
- **What to show** around the view comes as values. `play.gauges(status)`, `play.weapon(status)` and the like say what there is and in which colour, and `s.client` has the messages, the console's text and how a level ended. The app decides how that looks.
- **The game's own pictures** are for a screen with enough pixels. `play.Art.load(s.game)` reads them, `s.client.bar_marks(art.pack())` says which belong on the status bar and where, and a `Sheet` has them drawn, each texel as a whole number of pixels.
- **The menu** is for an app that says `has_menu: true`. A page is plain data, with what each line says and what it's for. What a key or the mouse does to it comes out as console commands, such as `seta volume 0.6`. `s.menu_marks(art, now)` says what to draw where, and `play.text_page(marks)` makes plain text of that.
- **The view goes on between the game's frames**, of which there are 20 a second. `s.draw` takes any time, and `s.is_moving(now)` says whether another picture would differ from the last.
- **Sound** is for an app with speakers, which says so with `hears: true`. `s.listen(mut piece)` fills a piece with what the player hears next.
- **An app's own settings and keys** go in with the commands that `Session.open` takes.

| Folder | |
|---|---|
| [session/](session/session.blood) | A game that goes on, and what each key does to it |
| [keys/](keys/keyboard.blood) | Which keys are down, and [what they do at first](keys/defaults.blood) |
| [commands/](commands/commands.blood) | What the console runs, saves and configs |
| [client/](client/client.blood) | What the player sees and does |
| [view/](view/stage.blood) | The level from the inside, and how it moves between two frames |
| [sound/](sound/ears.blood) | What the player hears, and [the sounds of a shot or an explosion](sound/noises.blood) |
| [map/](map/plan.blood) | The floor plan |
| [art/](art/art.blood) | The game's own pictures and letters: [the status bar](art/bar.blood), the end of a level, and [how large they are](art/layout.blood) |
| [menu/](menu/menu.blood) | The menu: [its pages](menu/page.blood), what each key does to them, and [where all of it is](menu/drawing.blood) |
| [show/](show/status.blood) | What there is to show around the view |
| [text/](text/messages.blood) | The game's text, made fit to show |
| [testing/](testing/games_tests.blood) | Small games for the tests, here and in the apps |

## Differences

Being under water, a hit, something picked up and each power tint the view as in FTEQW, but for these:

- `gamma` and `contrast` don't change the tints. FTEQW brightens them along with the rest, and at 0.7 and 1.3 quad damage would paint every shadow blue.
- With your head inside a wall, as with `noclip`, there's no tint. FTEQW has that of slime there.
- `gl_polyblend 0` also turns off the colours that a game lays over the view by itself, with `v_cshift`. In FTEQW those stay.

The status bar follows id's and FTEQW's, but for these:

- It's as large as the window allows in whole steps, so that every texel is a square. FTEQW stretches it by any factor.
- With `cl_sbar 0` only the ground is gone, and all is where it was. FTEQW moves the weapons to the edge of the screen then.
- In Dissolution of Eternity, plasma and multi-rockets have the pictures that are drawn for them. In id's code and in FTEQW they are swapped.
- `viewsize` starts at 100, and there's nothing below that.

The menu follows id's, but for these:

- It has nothing for more players, and its options are those that there are here.
- A change is in the config as soon as you leave the page. Engines write theirs when they quit.
- A command can have three keys, as some do at first. In Quake it's two.
- The list of saves has all that are in the folder, by any name, and no more than that.

A shot kicks the view, as in Quake. In FTEQW it only does with `v_gunkick 1`.

What [sound](../sound/README.md#differences) does in another way is there. There's no music yet: [vorbis](../vorbis/README.md) reads the files that it comes in, but nothing here plays them.

The console follows FTEQW's, but for these:

- Enter runs what is typed. FTEQW may finish the name first, and run something else.
- `` ` `` closes the console also when a line has begun, instead of typing itself. To type one, paste it.
- A game's own `default.cfg`, `config.cfg` and `autoexec.cfg` don't run by themselves, because they would take away most of [the keys](keys/defaults.blood) here. `exec default` runs one.
- A setting that you keep with `seta` stays as you have it when you load a save, but for `skill` and the other rules of a game.
- When a game asks for a command that isn't here, only the console says so.
- Malice sends `v_cshift 0 0 0 40` without ending the line, so its next command is glued to the 40. As in FTEQW, that one runs too, but with its quotes, and before whatever the game sent after it.
