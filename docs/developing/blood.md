[All pages](../README.md) / Developing

# What Blood does here

Where to see each part of [Blood](https://github.com/anomalyco/blood) at work, one source that runs in three ways, and what we ran into.

## By feature

| Feature | A good place to see it |
|---|---|
| Effects: `needs` lists everything a function can touch | [bqcvm/cli/commands.blood](../../apps/bqcvm/cli/commands.blood) |
| Services and layers: `main` provides the real system, tests an imaginary one | [qcvm/machine/outside.blood](../../pkg/qcvm/machine/outside.blood), [bqcvm/cli/commands_tests.blood](../../apps/bqcvm/cli/commands_tests.blood) |
| Parallel work: every level at once, with the results in order | [bqserver/cli/check.blood](../../apps/bqserver/cli/check.blood) |
| `scope`, `fork` and channels: `compile_along` compiles what another core has checked so far | [qcc/compile.blood](../../pkg/qcc/compile.blood) |
| Atomics, and a `linear struct`: a ring between two threads that never wait for each other | [speaker/ring.blood](../../pkg/speaker/ring.blood) |
| Typed errors: `fails`, `?` and `catch` | [bqcvm/cli/open.blood](../../apps/bqcvm/cli/open.blood) |
| Enums and exhaustive `match` | [qcserver/physics/turn.blood](../../pkg/qcserver/physics/turn.blood), [qcserver/game/outbox.blood](../../pkg/qcserver/game/outbox.blood) |
| Recursive enums and your own `Show` | [qcvm/machine/expressions_tests.blood](../../pkg/qcvm/machine/expressions_tests.blood) |
| Generics, traits, and enums that derive their own names | [qcvm/machine/definitions.blood](../../pkg/qcvm/machine/definitions.blood) |
| A derive of your own: `@derive(Words)` turns a struct into the numbers that a shader reads | [drawcalls/words.blood](../../pkg/drawcalls/words.blood) |
| Value types and borrowing | [vec/vec3.blood](../../pkg/vec/vec3.blood), [qcvm/machine/memory.blood](../../pkg/qcvm/machine/memory.blood) |
| Constant tables | [progs/op.blood](../../pkg/progs/op.blood) |
| Contracts: `requires` and `ensures` | [qcvm/machine/calls.blood](../../pkg/qcvm/machine/calls.blood), [qcvm/builtins/random.blood](../../pkg/qcvm/builtins/random.blood) |
| Safe code that is fast: an `enum` with operands in its cases, and `defer` | [qcvm/machine/loop.blood](../../pkg/qcvm/machine/loop.blood) |
| SIMD, with [a page on the assembly](simd.md) | [render/pixels/eights.blood](../../pkg/render/pixels/eights.blood), [render/pixels/fill.blood](../../pkg/render/pixels/fill.blood) |
| Inlined closures: one loop for walls, liquids and the sky, with a closure for what each shows at a pixel | [render/pixels/fill.blood](../../pkg/render/pixels/fill.blood) |
| Objective-C through an `extern service`, with [linear handles](#linear-handles-for-metals-objects) | [metal/system.blood](../../pkg/metal/system.blood), [metal/gear.blood](../../pkg/metal/gear.blood) |
| Functions that are only found while the program runs, [without `std.Unsafe` in any signature](#how-gles-provides-stdunsafe) | [gles/gear.blood](../../pkg/gles/gear.blood), [gles/library.blood](../../pkg/gles/library.blood) |
| Refinement types: `Places` is a number from 1 to 16, so what takes one has no check to forget. A `Slot` is always inside of the texture that shadows share | [qcserver/game/players.blood](../../pkg/qcserver/game/players.blood), [render/shadows/sides.blood](../../pkg/render/shadows/sides.blood) |
| Budgets: a test that fails if the interpreter allocates | [qcvm/machine/run_tests.blood](../../pkg/qcvm/machine/run_tests.blood) |
| Model checking: `verify` tries every order in which two tasks can fill and empty their queues, or packets can get lost | [play/session/load_tasks_tests.blood](../../pkg/play/session/load_tasks_tests.blood), [nq/order_tests.blood](../../pkg/nq/order_tests.blood) |
| Fuzzing: damaged files never crash it | [progs/load_tests.blood](../../pkg/progs/load_tests.blood), [qcserver/world/level_tests.blood](../../pkg/qcserver/world/level_tests.blood) |
| `verify.compare`: random programs do the same at full speed as one statement at a time | [qcvm/machine/loop_tests.blood](../../pkg/qcvm/machine/loop_tests.blood) |
| Property tests: random programs against Blood's own answers | [qcvm/machine/expressions_tests.blood](../../pkg/qcvm/machine/expressions_tests.blood), [bench/transpiled_tests.blood](../../bench/transpiled_tests.blood) |

## One source runs three ways

[hello.blood](../../examples/hello/hello.blood) runs natively, as WebAssembly, and on Quake's virtual machine:

```bash
blood run hello.main

blood build hello.main --target wasm32-wasip1 -o hello.wasm
node --no-warnings examples/wasi.mjs hello.wasm

./bqcc examples/hello/hello.blood -o hello.dat
./bqcvm run hello.dat play
```

## Bounds checks that cost next to nothing

This is how [the virtual machine](../../pkg/qcvm/machine/loop.blood) subtracts:

```rust
.SubF { a, b, c } => {
    g.set_float(c, g.float(a) - g.float(b))
    continue
}
```

`a`, `b` and `c` come from the program's file. The loader has checked them, so the check that Blood makes at each access never fails, and the processor soon counts on that. On x86-64 this is left, without the last write, which several instructions share:

```asm
cmp    %r13,%r11
jbe    7171a
cmp    %r8,%r11
jbe    71744
cmp    %r15,%r11
jbe    717ae
vmovss (%r10,%r13,4),%xmm0
vsubss (%r10,%r8,4),%xmm0,%xmm0
```

Operands had 16 bits before, and with room for all of those the compiler left the checks out. Programs had to do with 65,536 globals for that. Now an operand has 32 bits, and the loop isn't slower: it spends its time on finding out what comes next. So an instruction is a case of an `enum` with its operands in it, and one `match` takes out all of them.

## Linear handles for Metal's objects

Metal counts who holds each of its objects, and one that nobody lets go of stays for ever. In [metal](../../pkg/metal/gear.blood) such an object is in a `linear struct`, so the compiler makes sure that each is released once:

```rust
linear struct Held { priv object: Object }

fn Held.release(move h: Held) needs { System } {
    let Held { object } = move h
    if std.os.target() is .MacOs { System.release(object) }
}
```

Take out the line that releases the source of the shaders once they're compiled, and the package no longer compiles:

```text
linear value `text` must be consumed before scope exit (metal:metal.compile)
hint: consume `text` on every exit path (e.g. `close(move text)` or return it)
```

"Every exit path" includes the `?`s. Opening the card makes nine things, one after another, and any can fail. So after each but the last there's an `errdefer` that lets go of it. The `Card` that comes out is linear too, so a program that forgets `Card.close` doesn't compile either. Sockets and the thread that plays sound are held in the same way.

## How `gles` provides `std.Unsafe`

On Linux nothing links OpenGL: [gles](../../pkg/gles/README.md) looks up its functions while the program runs, and without them there's just no card. Calling an address that was looked up needs `std.Unsafe`, as nobody can check what's there. If `Card.open` had that after its `needs`, so would whoever calls it, up to `main`.

Blood lets a function provide `std.Unsafe` for itself if C could call it as well. So that's what `gles` has, seven of them, and it calls them through an `extern service`, as if they were from a C library:

```rust
pub extern service System {
    priv fn finish(gear: Gear, mut to: [u8], mut why: [u8]) -> Outcome = "bq_gles_finish"
}

@c_fn("bq_gles_finish")
priv fn gles_finish(gear: Gear, mut to: [u8], mut why: [u8]) -> Outcome {
    provide { std.Unsafe, Inside } {
        defer gear.context.leave(gear.calls)
        told(try gear.read(mut to), mut why)
    }
}
```

A program then needs `gles.System` and nothing more, and all that's unsafe is in one file. The price is that only what C knows gets through: plain numbers, slices and a `@repr(C)` struct. An error can't, so `told` turns it into a number and a text, and `checked` makes an error of them again on the other side.

## Bugs that shrink

[A test](../../pkg/qcvm/machine/expressions_tests.blood) makes up arithmetic, and the virtual machine has to agree with Blood. Swap `a` and `b` in the line above and run `blood test -k "expressions come"`. The test fails, and shrinks the failure to `(0.25 - 0.0)`.

## Notes on Blood 0.0.29

We ran into these while writing this, on earlier versions. The first two we tried again on 0.0.29, and drawing there is as fast as on 0.0.26:

- **Functions can't be compared.** `==` on a field that holds one is refused with `trait_impl`. Quake asks whether `self.touch == Demon_JumpTouch`, so the translation keeps a `bool` beside the field.
- **A method of a `priv` type can't be called with a dot from another file.** `p.twice()` is refused with `no method`, and `Pic.twice(p)` works. A free `priv` function, a constant or the name of a type can be used in the other files of its package, as long as nothing stands before it. So free functions here are `priv` unless other packages call them. A `priv` method is one that its own file keeps to itself. A method that a whole package shares and nobody else should call has neither word, neither `pub` nor `priv`, and nor has its type. Today that's as open as `pub`, and Blood's [style guide](https://github.com/anomalyco/blood/blob/v0.0.29/docs/style.md) plans for it to mean just this. Fields are different: a `priv` field is closed to other packages, but not to other files of its own. So the fields of a `pub` type are either `pub` or `priv`.
- **Tail calls aren't guaranteed**, so the interpreter is a loop around a `match`.
- **`@inline(always)` has its limits in a large program.** `blood build` compiles a program in pieces. A piece gets copies of the small functions that it calls from other pieces, but only so many of those that these call in turn. The rest stay calls. When our [renderer](../../pkg/render/README.md) learnt to blend textures eight pixels at a time, that went past the limit, and drawing with sharp ones took 8.0 ms and not 4.0. `blood build --lto full` compiles everything as one piece, and then it takes 3.8 ms.
