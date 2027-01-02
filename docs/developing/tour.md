[All pages](../README.md) / Developing

# A tour of the code

Where to start reading, from the outside in. [What Blood does here](blood.md) lists places by feature of the language, [Packages](packages.md) what each is for, and [How a frame goes through the packages](frame.md) how they work together.

Quake (1996) keeps its rules out of the engine. What an ogre does, how a door opens and how much a rocket hurts are written in a small language, QuakeC, and compiled to a file called `progs.dat`. `qcvm` runs that file, and `qcserver` is the part of the engine that the file talks to.

The tour goes through these parts, from the outside in: the VM (`qcvm`, with the file format in `progs`), the server (`qcserver`), and the clients (`play`, and the apps on top of it). You need to know nothing about Quake. After the third stop you'll have a good idea of how it all works.

A name from another package starts with that package's, such as `progs.Program`. Within a package no file imports another: the folders are only there for readers.

The tour leaves out the compilers and the renderer. To read those, start with [quakec](../../pkg/quakec/README.md), which reads QuakeC, [mapc](../../pkg/mapc/README.md), which makes a level from a map, or [render](../../pkg/render/README.md), which draws it.

## 1. The front door

[bqcvm/main.blood](../../apps/bqcvm/main.blood), then [bqcvm/cli/commands.blood](../../apps/bqcvm/cli/commands.blood)

`main` provides the real system, runs a command, and turns an error into a message and an exit status.

- **The type is the interface.** `Command` is an enum with a case for each command and a field for each argument. `@derive(cli.Command)` writes the parser and the help from it, so neither can fall behind.
- **Effects.** A Blood function lists what it touches after `needs`. `Command.run` needs files, output, a `qcvm.Outside`, and `Tasks` to work on several things at once. `print_info`, one call further in, needs only output, so you know it opens no files.
- **Typed errors.** `fails` lists what can go wrong, `?` passes it up, and `catch` handles each kind by name.
- **A path isn't text.** A file's name can have bytes that no text has, so `cli.RawOperand` and `std.path.OsPath` carry it to the disk as it is.

## 2. A file becomes a program

[progs/op.blood](../../pkg/progs/op.blood), [progs/program.blood](../../pkg/progs/program.blood), [progs/load.blood](../../pkg/progs/load.blood)

- **Tables, not code.** `OPS` has a row for each instruction: its name, what it does, and what its operands mean. `Opcode` has a method for each column. The loader checks files with it, and the lister prints with it.
- **Check once, at the edge.** `Program.from_bytes` either returns a program whose every operand is in range or fails with a `progs.Error` that says which statement is wrong. The interpreter needn't check again. The fields are `priv`, so only `progs` can change them.
- **Permission from outside.** `progs` and `quakec`, which reads QuakeC, have `caps: []` in their packages. They can't open a file, use the network or print, unless the caller hands them the means, and then the signature says so after `needs`.
- **Say it in the type.** In the file a function with a negative address is a builtin. In `Function` it is `.Code(first)` or `.Builtin(number)`, so no other code has to know the trick.

## 3. The machine

[qcvm/machine/memory.blood](../../pkg/qcvm/machine/memory.blood), [qcvm/machine/run.blood](../../pkg/qcvm/machine/run.blood), [qcvm/machine/loop.blood](../../pkg/qcvm/machine/loop.blood), [qcvm/machine/calls.blood](../../pkg/qcvm/machine/calls.blood), [qcvm/machine/fault.blood](../../pkg/qcvm/machine/fault.blood)

The interpreter is a loop around a `match`. There are two: `loop.blood` does the statements that only move numbers or work them out, as fast as it can, and `run.blood` does those that need the rest of the VM. QuakeC has no stack frames, so `calls.blood` saves a function's variables and puts them back, which is what makes recursion work.

- **Stop, don't call out.** When a program asks for a builtin, `Vm.resume` returns which one. The VM needs no callbacks and no knowledge of who runs it: the host answers, then resumes.
- **A small type with a clear job.** `Memory` is an array of words, and `float`, `vector` and `entity` say how to read one.
- **Rules that check themselves.** `CallStack.leave` says `requires s.depth() > 0`, so a call that breaks the rule stops there and gets the blame. [qcvm/builtins/random.blood](../../pkg/qcvm/builtins/random.blood) has the other half: `ensures`, a promise about the result.
- **Borrowing is the default.** `Memory.float(m, ..)` only looks. `mut m` may change it, and `move` gives it away. The signature says which.
- **Safe can be fast.** [qcvm/machine/instruction.blood](../../pkg/qcvm/machine/instruction.blood) makes a form of its own of a program when it's loaded: an `enum` with the operands in its cases. The loop has one `match` for all of an instruction. Every operand has been checked by then, so the checks that Blood makes never fail, and cost next to nothing. Which field of which entity to load is up to the program, so `Rows` checks that every time.
- **Two statements in one go.** A comparison is nearly always followed by a jump that asks for its result. The loop does both at once, as the slowest part of an interpreter is to find out what comes next.
- **`defer` for what must happen on every way out.** The loop keeps its place in a local, which is quicker, and one `defer` writes it back whether the loop returns or fails.
- **A bad program can't hurt the host.** Everything that can go wrong is a variant of `Fault.Kind`. There are limits on how deep calls go, how many statements a call can run, how many entities there are, and how much memory their fields and a program's own text take. Time has none: a `find` is one statement, and it walks every entity. A host that runs what strangers wrote can limit the work instead, which counts that too.
- **A service of its own.** [qcvm/machine/outside.blood](../../pkg/qcvm/machine/outside.blood) is a small effect: a `service` whose layers only have to print, a `layer` that does and one that keeps quiet. Most tests use that one.

## 4. Naming what the engine knows

[qcvm/machine/definitions.blood](../../pkg/qcvm/machine/definitions.blood), [qcvm/entities/entity.blood](../../pkg/qcvm/entities/entity.blood), [qcvm/entities/fields.blood](../../pkg/qcvm/entities/fields.blood)

Each game puts its variables somewhere else, so the engine finds them by name.

- **Enums that name themselves.** `std.Enum` derives `trace_endpos` from `.TraceEndpos`. A misspelled field is a compile error, not a crash in the middle of a level.
- **A derive of our own.** A game in Blood puts `@derive(qc.Game)` on its world. [qc/derive.blood](../../pkg/qc/derive.blood) looks through the arena to the struct on each entity, copies the fields that the engine shares, and names any that are missing.
- **Generics.** `Definitions<Known>` serves both globals and fields. Its functions ask only for the traits that they use.
- **A number with a meaning.** An `Entity` is one `u32`, but no one can pass a frame number for it.

Together they make engine code read like the game: `vm.set_vector(e, .Velocity, ZERO)?`.

## 5. The shape of a level

[vec/vec3.blood](../../pkg/vec/vec3.blood), [collide/tree.blood](../../pkg/collide/tree.blood), [qcserver/world/trace.blood](../../pkg/qcserver/world/trace.blood)

"What does this box hit first on its way from here to there?" Bullets, footsteps and falling all come down to that.

- **Value types.** `Vec3` derives `Copy`, so vectors pass around freely. `Vec3 { z: 0.0, ..v }` is `v` with one part changed.
- **A recursive shape.** A `Branch` is a `Node` or a `Leaf`, and every `match` has to deal with both.
- **Comments that say why.** Some sums here are in `f64` and some in `f32`, because a monster would end up elsewhere if they weren't.

## 6. Things that move

[qcserver/physics/turn.blood](../../pkg/qcserver/physics/turn.blood), then whichever you like: [fly](../../pkg/qcserver/physics/fly.blood), [slide](../../pkg/qcserver/physics/slide.blood), [push](../../pkg/qcserver/physics/push.blood), [swing](../../pkg/qcserver/physics/swing.blood), [monsters](../../pkg/qcserver/physics/monsters.blood), [chase](../../pkg/qcserver/physics/chase.blood), [players](../../pkg/qcserver/physics/players.blood)

- **`match` as a table of contents.** `move_entity` is one line for each kind of movement. The compiler knows if you forget one.
- **Named defaults.** `Input { forward: 400.0 }` leaves the rest of the controls alone, thanks to defaults in the `struct`.

## 7. What programs ask for

[qcvm/table/table.blood](../../pkg/qcvm/table/table.blood), [qcvm/table/maths.blood](../../pkg/qcvm/table/maths.blood), [qcvm/builtins/run.blood](../../pkg/qcvm/builtins/run.blood), [qcserver/server.blood](../../pkg/qcserver/server.blood), and [qcvm/builtins/sprintf.blood](../../pkg/qcvm/builtins/sprintf.blood) for a small parser

- **Turn numbers into names early.** Programs ask for builtin 14, or for `spawn`. Both become `.Entities(.Spawn)` before anything runs, and the rest of the code only knows that.
- **Enums within an enum.** There are hundreds of builtins, too many for one `match`. `Builtin` only names the subject, such as `.Maths(call)`, and each subject has an `enum` and a `match` of its own, on a page or two. The compiler still knows if you forget one.
- **One `match` hands on to another.** `Server.builtin` does what needs a level, and gives the rest to `Vm.builtin`.
- **`Option` for "maybe".** `read_directive` returns `.None` for a format that makes no sense, and `let .Some(d) = .. else { .. }` leaves the rest of the function flat.

## 8. A whole game

[qcserver/game/start.blood](../../pkg/qcserver/game/start.blood), [qcserver/game/frame.blood](../../pkg/qcserver/game/frame.blood), [qcserver/game/outbox.blood](../../pkg/qcserver/game/outbox.blood), [seen/event.blood](../../pkg/seen/event.blood)

- **Events instead of callbacks.** The game doesn't play a sound, it adds `.Sound { .. }` to a list. That keeps graphics and audio out of it, and lets a test compare what happened with `==`.
- **Failures are data.** When a monster's code breaks, `frame` returns it in a list and the others go on.

[qcserver/messages/read.blood](../../pkg/qcserver/messages/read.blood), [qcserver/view/view.blood](../../pkg/qcserver/view/view.blood), [seen/view.blood](../../pkg/seen/view.blood), [engine/engine.blood](../../pkg/engine/engine.blood)

- **Bytes become values at once.** A program sends an explosion as raw network bytes, one builtin call at a time. They come out as `.Burst { kind: .Explosion, .. }`, and the rest of the code sees no bytes.
- **Looking changes nothing.** `Server.view` borrows the server and returns a value. Ask twice and you get the same, which makes it easy to test.
- **Try it on a copy.** `Game.enter` starts a level in a clone of the server. If anything fails, the old one was never touched.

[qcvm/state/adopt.blood](../../pkg/qcvm/state/adopt.blood), then [qcserver/game/adopt.blood](../../pkg/qcserver/game/adopt.blood), change a game's program [while it runs](../modding/live.md#the-code)

- **Two programs, one memory.** Each program has its own numbers for its variables, functions and texts, but both have the names. So the memory stays, and `Vm.adopt` gives each number in it the new program's meaning.
- **What can't go along has a type.** A monster may be about to run a function that is gone. `Vm.adopt` returns that as a `Stray`. It knows nothing of monsters, so the server decides what this one does instead.
- **A shortcut, checked against the long way.** [Its test](../../pkg/qcvm/state/adopt_tests.blood) fills the memory at random. `adopt` has to leave the same state as a game that was saved, and loaded with the new program.

[bqserver/cli/check.blood](../../apps/bqserver/cli/check.blood) runs every level in a PAK at once, on all the processor's cores.

- **Threads that can't trip over each other.** `par_map_dynamic` gives each level to whichever thread is free, and hands back the results in order. Each level gets a server of its own. Blood refuses to compile a task that uses a service that isn't marked `shareable`.

## 9. A client

[play/session/session.blood](../../pkg/play/session/session.blood), [scene/stage/stage.blood](../../pkg/scene/stage/stage.blood), [bqplay/window.blood](../../apps/bqplay/window.blood), [bqplay/hud/hud.blood](../../apps/bqplay/hud/hud.blood), [automap/plan.blood](../../pkg/automap/plan.blood)

- **One file touches the screen.** `window.blood` has the window. The rest takes a key and a time and returns values, so its tests press keys and read what shows without one. That's also why bqplay, bqweb and bqagent can share most of it.
- **Time is a value too.** The game has 72 frames a second, and a screen can have more. [scene/stage/motion.blood](../../pkg/scene/stage/motion.blood) is a move from one pose to another, and any time in it can be asked for, so nothing has to count pictures.
- **Ask for a function, not a server.** The floor plan, from which bqagent draws its map, takes `contents: vec.Vec3 -> i32 fails E`. The game passes the level, and the tests a drawing made of text. `E` lets either fail in its own way, or not at all.
- **A layer can offer two services.** `Printed.Kept` in [play/session/printed.blood](../../pkg/play/session/printed.blood) is the `qcvm.Outside` that programs print to, and also the `Printed` that the client takes the text from.
- **A layer can go on top of another.** `engine.ProgramFiles` gives a program the files of its game, and leaves printing to the layer below it. A `bundle` such as `Printed.Outside` names the two together.

## 10. The tests

Each file's tests are beside it, in `*_tests.blood`. Three helpers make them short:

- [progs/testing/assembler_tests.blood](../../pkg/progs/testing/assembler_tests.blood) writes programs, one instruction at a time.
- [qcserver/testing/programs_tests.blood](../../pkg/qcserver/testing/programs_tests.blood) has the little game that several tests share, with the QuakeC they stand for.
- [collide/testing/room_tests.blood](../../pkg/collide/testing/room_tests.blood) builds a level with a floor and a cube.

Good ones to start with:

- [qcvm/machine/run_tests.blood](../../pkg/qcvm/machine/run_tests.blood) captures what a program prints with `Stdio.Capture`. It also shows that a warm interpreter allocates nothing: `@budget(max_heap_allocs: 0)` stops the test at the first allocation.
- [disk/archive_tests.blood](../../pkg/disk/archive_tests.blood) reads and writes files that only exist in memory, with `MemFs`.
- [bqserver/cli/commands_tests.blood](../../apps/bqserver/cli/commands_tests.blood) plays a whole game that way. The commands can't tell, because they only ever asked for `std.sys.Fs`.
- [qcvm/machine/expressions_tests.blood](../../pkg/qcvm/machine/expressions_tests.blood) makes up expressions, runs them on the VM, and checks the answers against Blood's own arithmetic.
- [bench/transpiled_tests.blood](../../bench/transpiled_tests.blood) makes up whole games in Blood that print what runs in which order. As QuakeC they have to print the same. [bench/translated_tests.blood](../../bench/translated_tests.blood) goes the other way, and [bench/round_trip_tests.blood](../../bench/round_trip_tests.blood) compiles QuakeC, turns it back into source, and runs both.
- [qcserver/world/level_tests.blood](../../pkg/qcserver/world/level_tests.blood) has a fuzz test. It takes a `std.Tape` of random choices, and Blood runs it many times. Try more with `blood test -k "damaged levels" --seeds 1000`.

## Change something

1. In `pkg/qcvm/machine/loop.blood`, swap the `a` and `b` of `.SubF` and run `blood test -k "expressions come"`. The test finds a big expression that goes wrong, and shows you a small one.
2. In `pkg/qcserver/game/settings.blood`, set `sv_gravity` to 100 and run `blood test`. Which tests notice?
3. Add a command to `pkg/qcserver/game/player_commands.blood` that heals the player, and a test beside the others in `pkg/qcserver/game/commands_tests.blood`.
4. Add a variant to `Event` in `pkg/seen/event.blood`. The compiler stops at each `match` that names every variant. Give the one in `print_texts`, in `bqserver`, a `_` at its end, and the compiler no longer tells you about that place.
