[All pages](../README.md) / Reference

# HexenC

What the language of Hexen II adds to QuakeC. All of the game's code [in uHexen2](https://github.com/sezero/uhexen2) compiles.

`bqcc --std=hcc` compiles HexenC, the language of Hexen II's own compiler, for that game's engine. In QuakeC with `fteqcc`'s flags, `#pragma target hexen2` or `-T hexen2` makes a program for it. Quake's engines don't run one: its calls have the numbers of Quake's, and pass their first two arguments themselves.

| | |
|---|---|
| `random()`, `random(5)`, `random(1, 6)` | A number, without a function that the program declares. `randomv` gives a vector, and takes vectors |
| `thinktime door : 0.1;` | `door` thinks in 0.1 seconds |
| `void() walk = [++ $walk1 .. $walk8] { … };` | Shows the next of these frames each time, round and round, and has itself called again. From a higher number to a lower one, they go back. With `[++(w) …]` they're those of the player's weapon |
| `loop { … }`, `until (x) …`, `do … until (x);` | `while (1)`, and `while` with `!(x)` |
| `__state [$run1, run];`, `__state [++ 1 .. 8];` | What a function does that has it before its body, but from here |
| `exit;` | A `return;` |
| `void setorigin(entity e, vector to) : 2;` | The engine's function 2, as with `= #2` |
| `[$run1 run]` | A state without its comma |

`random`, `randomv` and each `[++ …]` need `-T fte` or `-T hexen2`, and are refused for `id`. The others work for any engine, where `thinktime` sets the entity's `nextthink`. Each of these words can have `__` before it, as in `__loop`. `--std=hcc` differs from `-T hexen2` in two ways, as Hexen II's own compiler did. `ifvector` and `vectorlogic` are off, so a vector counts by its `x`. And `self.enemy = f()` sets the field of what `self` is before the call, as with `--std=qcc`.

These things differ from the other compilers:

- `fteqcc` counts a `$framesave` line as a frame, so the ones after it are one too high. `bqcc` counts as Hexen II's compiler does.
- That compiler leaves out calls of `precache_file`. `bqcc` keeps them, and they do no harm.
- It can't assign to an element of an array, and `bqcc` can.
- `case 1, 2:` is refused, as in `fteqcc`. None of the game's code has it.
