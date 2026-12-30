# sheets

A game's own pictures and letters, for what goes over the view: the status bar, the menu, the console and the end of a level. It puts them on a small sheet, and makes that larger in whole steps, so that every texel stays crisp. [play](../play/README.md) says what is on its sheets, and an app shows them.

```text
let art = sheets.Art.from_files(files).or_letters()             // by their names: `gfx.wad`, `gfx/pause.lmp`, the palette
let marks: [sheets.Mark; 2] = [
    .Picture { name: "face1", x: 0, y: 0 }
    .Text { text: lettering.game_text(b"^1Go on"), x: 32, y: 8, font: .Gold }
]
let layout = sheets.Layout { scale: 3, width: 160, height: 24 }  // in texels, each of them 3 by 3 pixels
let slide = sheets.Slide.new()
if slide.paint(art, layout, marks, render.Tone {}, 1) { .. }     // whether `slide.bytes` are other ones than before
```

- **A `Mark`** is one thing on a sheet and where it is: a picture, a line of text, a box in one colour. Marks compare, so a test can ask for one, and a slide knows that nothing has changed.
- **A `Poster`** is a sheet with its place in the window.
- **What a game lacks** just isn't there. `art.has(name)` asks first. A game without letters can have ours, with `or_letters`.
- **Letters that the game's font lacks** leave their place empty. `slide.strays` has them, for an app to draw in a font of the system.
- **Hexen II** has letters of its own, small and large ones too. `Font.Small` and `Mark.Large` use them.

It reads no files, and knows nothing of players or settings.
