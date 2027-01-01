# classes

Knows what a level can have: each class of entity, with its flags, its keys and how an editor shows it. It finds that in the comments of a program's source, and writes it as an FGD for TrenchBroom. It touches no file. [`bqcc --emit=fgd`](../../docs/mapping/trenchbroom.md#your-own-mods-classes) is a command around it.

```text
let found = classes.from_quakec(source.files)     // the files that `quakec` has parsed
found.classes[0].name                             // func_door
found.notes                                       // what's wrong with a comment, and where
classes.to_fgd(found.classes, classes.FLAGS)      // the text of the file
```

`classes.from_blood` does the same for a game in Blood, where the comments start with `/// QUAKED`.

## What it reads

The line at the top of a comment always has the same form: a name, a colour, a box or a `?`, and the flags. What's below is for people, and no two mods write it alike. So only what's plain becomes a key: a line that starts with a name in quotes, and the numbered lines under it. All else stays text.

The program itself says the rest: whether there's a function for the class, whether a key's field is a number, and the model that the function gives its entity, if it does so outside of any `if`. Two forms of FTEQW and DarkPlaces count as well: a `class`, and a name that starts with `spawnfunc_`.

Nothing in QuakeC tells a function that makes an entity from any other without parameters. So a class without a comment isn't there.

## What it doesn't do

It reads no FGD. [qc2b](../qc2b/README.md) uses only its reader of comments, to put each one by the function that it's about.
