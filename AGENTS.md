This is a Blood workspace: tools in `apps/`, what they share in `pkg/`, example games in `examples/`, copies of others' code in `vendor/`, what editors need in `editors/`, and benchmarks and fuzzing in `bench/`.
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
CONTRIBUTING.md has what to run, how to test and what to leave out.

## Working

- `workspace.blood` names the version of Blood. Check that what you know of the language is for that one: `blood guide` always is.
- After a fresh clone, run `blood pkg fetch` first.
- While you work, test one package: e.g. `blood test pkg/quakec`, or `blood test -k "part of a name"`. Only run all tests once, at the end.
- `sh .github/before-push.sh` runs the checks that `main` has to pass. For a change to text alone, `--text` leaves out Blood's.
- Look a name up before you use it: `blood map --sig 'std.*index*'`. These are easy to guess wrong:

| Not there | Instead |
|---|---|
| `xs.contains(x)`, `.index_of`, `.fold` on `[T]` and `[T; N]` | `xs.any { y => y == x }`, `xs.find_index { .. }`, a loop. A `Vec` has all three |
| `list.join(", ")` | `std.text.join(list, ", ")` |
| `list.position { .. }` | `list.find_index { .. }` |
| `std.u64.parse(s)` | `std.num.parse_u64(s)` |
| `std.f32.FRAC_PI_2` | `std.f32.HALF_PI` |
| `i.signum()`, `i.to_bits()` on whole numbers | `if`, `i.to_u32()` |

- `+`, `-` and `*` on whole numbers stop the program when the result doesn't fit, such as a `u32` that would go below 0. `x.to_u8()` just drops the bits that don't fit. A float loses what's after the point, and stops at the smallest or largest number of the type. So check a length from a file before you convert it.
- A damaged file is refused with a reason, and never stops the program. Each reader of a format has a test for that.

## Code

- Use what the language has for a thing. Blocks go after a call, `xs.map { x => .. }`, except in the header of an `if` or a `while`.
- Lines are at most 120 characters, except for long strings. `blood lint` has nothing to say, except about `vendor/`.
- A comment says why, or what the engines do. If something is there only because of a flaw in Blood, name the version.
- If a file follows one of another project, its first line names the licence, as `SPDX-License-Identifier`, and the second says which file it is. The commits of the engines are in `docs/reference/engines.md`. A file that follows none needs neither.

## Names, sources and licences

- No package and no program has "quake" in its name. `quakec` is the exception, as that's what the language is called.
- The project is GPL-2.0-or-later. Take code only from where that allows it, and say so in `COPYRIGHT`, or for a whole package in its own `NOTICE.md` in `vendor/`.
- Doom 3 and TrenchBroom are GPL-3: read about their ideas, and copy nothing.
- Don't open the source of `quake2-rerelease-dll`, and take no code from Half-Life's SDK. Their licences don't fit ours.
- What id's engine, Ironwail and Quakespasm-Spiked agree on is the measure for what a mod can tell, FTEQW for what only it has and for programs of version 7, and the 2021 re-release for what has to run. Do better than both wherever a mod can't tell.

## Text

This goes for documentation, messages, commits and releases.

- Say plainly what something is or does, in short whole sentences. No slogans, no fragments, and no three words in a row for effect.
- Only claim what somebody tried. If it wasn't tried, say so.
- A commit's first line says what changes for whoever reads it: "Test on fewer of GitHub's Macs at a time, as it often has no more free".
