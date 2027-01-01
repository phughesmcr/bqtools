# lettering

Text that keeps the letters of a game's font, and the messages that show over the view.

Quake's font has more than ASCII: gold letters, frames and small pictures. Marks such as `^1` colour letters too. Here each letter of that kind is one character for private use in an ordinary `str`, so the text can be cut, wrapped and measured like any other.

```rust
let text = lettering.game_text(b"\x02You got the ^1Quad")    // the first byte makes all of it gold
lettering.glyph(c)                                           // for a `c` in it: which picture of the font, and its tint
lettering.plain(text)                                        // You got the Quad, for a screen without that font
lettering.gilded("Go on")                                    // a text of ours, in gold

let messages = lettering.Messages.new()
messages.print(b"You got the ", now)                         // a game often sends a line in pieces
messages.print(b"shells\n", now)
messages.shown(now)                                          // the newest lines, for a few seconds
messages.log                                                 // all that was said, for the console
```

- **`readable`** is for names of files, what players type and errors that have either in them. It takes out control characters and what changes the direction of writing. `one_line` does the same for what a stranger sent, and leaves no end of a line.
- **Nothing here can command a terminal.** Whatever bytes a stranger sends, `plain` leaves only letters, digits, signs and the ends of lines.

A time is any clock in seconds that only goes forward. [console](../console/README.md) has the `Scrollback` that keeps the log.
