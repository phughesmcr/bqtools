[All pages](../README.md) / Reference

# Where id's compiler differs

Each difference that we know of between id's `qcc` and `bqcc --std=qcc`.

Quake's own QuakeC and Mission Pack 1 run into none of them.

## What both take, but not in the same way

What both take, but `bqcc` compiles differently:

- A call copies each argument as three words, even a float, and `qcc` can end the globals before the third. `bqcc` adds the missing words, because [the VM](../../pkg/qcvm/README.md) refuses a program that reads past the end.
- After a field that's only read, as in `self.h; a = b;` or `self.h && a = b;`, `qcc` can lose the assignment. `bqcc` doesn't.
- With a call on each side of an operator, `qcc` takes both to have the second one's type. So in `if (f() * v())`, with a float and a vector, it multiplies two vectors. `bqcc` goes by the type that each has.
- A string with a value outside a function, such as `string s = "one";`, works. `qcc` gives it an address where there's no text.

## What only qcc takes

`qcc` takes these, and `bqcc` refuses them:

- A parameter with a global's name, which `qcc` reads as the global, or two parameters with one name.
- A variable with the name of a vector's part, as in `float org_x; vector org;`. `qcc` gives such a vector too few words.
- An assignment to something that isn't a variable or a field, such as `a + b = 2;` or `1 = 2;`.
- The builtin `#-1`, which `qcc` makes a function that starts at the program's first statement.
- A `$frame` line inside a function or a declaration.
- A string compared with a number, where both come from calls, as in `s() == f()`.
- A thousand operators in a row, or anything else that nests that deep.
- A byte above 127 outside a string or a comment, which `qcc` skips like a space.
- `a--1`, which it reads as `a - -1`.
- A frame's name with a bracket or a sign such as `&` in it, as in `f($run1)`, where `qcc` looks for a frame called `run1)`. `bqcc` ends the name there.
- The name `IMMEDIATE`, which `qcc` gives its own constants.

## What only bqcc takes

`bqcc` takes these and `qcc` refuses them, besides [what came later](quakec.md#what-it-takes-of-later-quakec):

- An empty block, a field or a call right after a call, and `a -1`.
- Some of what `fteqcc` added: directives, `.5`, `1.0f`, all escapes in a string but `\n` and `\"`, a `;` too many, `void(string s, ...) f`, and `#0:name` for a builtin that's known by its name. A plain `#0` is known by the name that it's declared with, where `qcc` makes a function that does nothing.
- `dprint(")")`, where `qcc` takes the string for the bracket itself.
- The part of a vector field, such as `origin_x`, as an argument that has to be a `.float`, or declared again as one.
- A product of a float and a vector that both come from calls, assigned to a vector, as in `a = f() * v();`.
- `void(float x, void(float a) then) f`, where `qcc` calls the first parameter `a`, and doesn't know `x`.
- A path in `progs.src` with a bracket, a brace, a colon or a single quote, where `qcc` ends it.
