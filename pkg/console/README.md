# console

The console of Quake's engines: commands, settings, aliases, key bindings and the line where people type. It draws nothing. It holds what waits to be run and splits it into lines, and its callers run them: the server here knows `map` and `sv_gravity`, and the client knows what its keys do.

```text
script.add("skill 2; map e1m1\n")       // from the console, a file or a program
let line = Line.from_text(script.next()?)?
line.verb                               // skill
settings.set("skill", line.value(1))
settings.number("skill")                // 2.0
```

| File | |
|---|---|
| [script.blood](script.blood) | Text that waits, a line at a time, with `wait` and what aliases and files insert |
| [line.blood](line.blood) | A line's words, without its quotes and comments |
| [expand.blood](expand.blood), [choice.blood](choice.blood) | Settings in the middle of a line, and `if` |
| [alias.blood](alias.blood) | Names that stand for commands, and who made them |
| [settings.blood](settings.blood) | Console variables: a text, and the number in it |
| [bindings.blood](bindings.blood), [keys.blood](keys.blood) | Commands for keys that go down and up, and what keys are called |
| [config.blood](config.blood) | The player's keys, aliases and settings as lines that bring them back |
| [prompt.blood](prompt.blood), [complete.blood](complete.blood) | The line that's typed, its history, and names that finish themselves |
| [scrollback.blood](scrollback.blood), [wrap.blood](wrap.blood) | What was said, in rows that fit a window |

## The language

It's that of FTEQW, without aliases in braces and strings that start with `\"`.

| | |
|---|---|
| `echo $fov`, `echo ${fov}` | A setting's text, outside quotes and as the line runs. `$$` is a single `$`, a name that no setting has stays as it is, and so does a `$` in the text of a setting |
| `if ($fov > 100) echo wide else echo narrow` | One command or the other. Either can be several in braces, over many lines |
| `in 5 echo hi` | Runs a command five seconds later, on whatever level. What a game's program wants later is for its level |
| `wait` | Leaves the rest for the next frame |
| `bind ctrl+x quit` | A key together with `ctrl`, `alt` or `shift`, or with several of them. If a key has nothing for what's held with it, it does what it does alone |

A condition knows `=` (or `==`, `equal`), `!=`, `<`, `<=`, `>`, `>=`, `+`, `-`, `*`, `/`, `%`, `&&` (`and`), `||` (`or`), `!`, `&`, `|`, `^`, `cat` for one text after another, `isin` for a text in another, `defined NAME`, `strlen` and `int`. The name of a setting stands for its text there, with `$` or without. Nothing at all, `0`, `no`, `false` and `null` don't hold, and all else does.

## Differences

- **A condition goes from left to right.** So `10 - 4 - 3` is 3, where FTEQW begins at the right and has 9.
- **`if 0 echo hi` says nothing.** In FTEQW, a condition on the same line as its command holds as soon as it comes to any text, even `0`.
- **`and` and `or` are `&&` and `||`.** In FTEQW they work on the bits of whole numbers, so that `1 and 2` doesn't hold.
- **Only the player's lines and a game's configs get settings.** FTEQW fills in `$name` for whatever a program sends too, so a server could have the player tell what's in one. A config that comes with a game doesn't get passwords, nor other settings that are the player's alone.
