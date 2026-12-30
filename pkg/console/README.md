# console

The console of Quake's engines: commands, settings, aliases, key bindings and the line where people type. It draws nothing and runs nothing. It splits text into lines, and its callers run them: the server knows `map` and `sv_gravity`, and the client knows what its keys do.

```text
script.add("skill 2; map e1m1\n")       // from the console, a file or a program
let line = Line.from_text(script.next()?)?
line.verb                               // skill
settings.set("skill", line.value(1))
settings.number("skill")                // 2.0
```

[script.blood](script.blood) has what waits to be run, [settings.blood](settings.blood) the settings, [bindings.blood](bindings.blood) the keys, [config.blood](config.blood) writes all of that as a config, and [prompt.blood](prompt.blood) is the line that's typed.

## The language

It's that of FTEQW, without aliases in braces.

| | |
|---|---|
| `say "one; ""two"""`, `say \"one; \"two\"\n"` | One word, whatever is in it. Two quotes in a row stand for one, or a backslash before the first quote says that there are others inside |
| `echo $fov`, `echo ${fov}` | A setting's text, outside quotes and as the line runs. `$$` is a single `$`, a name that no setting has stays as it is, and so does a `$` in the text of a setting |
| `if ($fov > 100) echo wide else echo narrow` | One command or the other. Either can be several in braces, over many lines |
| `in 5 echo hi` | Runs a command five seconds later, on whatever level. What a game's program wants later is for its level |
| `wait` | Leaves the rest for the next frame |
| `bind ctrl+x quit` | A key together with `ctrl`, `alt` or `shift`, or with several of them. If a key has nothing for what's held with it, it does what it does alone |

A condition knows `=` (or `==`, `equal`), `!=`, `<`, `<=`, `>`, `>=`, `+`, `-`, `*`, `/`, `%`, `&&` (`and`), `||` (`or`), `!`, `&`, `|`, `^`, `cat` for one text after another, `isin` for a text in another, `defined NAME`, `strlen` and `int`. The name of a setting stands for its text there, with `$` or without. Nothing at all, `0`, `no`, `false`, `null` and `nil` don't hold, and all else does.

## Differences

These are from FTEQW:

- **A condition goes from left to right.** So `10 - 4 - 3` is 3, where FTEQW begins at the right and has 9.
- **`if 0 echo hi` says nothing.** In FTEQW, a condition on the same line as its command holds as soon as it comes to any text, even `0`.
- **`and` and `or` are `&&` and `||`.** In FTEQW they work on the bits of whole numbers, so that `1 and 2` doesn't hold.
- **Only the player's lines and a game's configs get settings.** FTEQW fills in `$name` for whatever a program sends too, so a server could have the player tell what's in one. A config that comes with a game doesn't get passwords, nor other settings that are the player's alone.
