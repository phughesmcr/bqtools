# Contributing

Bug reports and changes are welcome. This is also a project to learn Blood from, so a clearer way to write something is as good a reason for a change as a bug.

## Before you send a change

From the project's folder, all of these should pass. They cover every package, and GitHub runs them too:

```bash
blood pkg fetch
blood check
blood lint
blood build bqcc.main
blood build bqcvm.main
blood build bqserver.main
blood build bqclient.main
blood build bqwindow.main
blood build bqbsp.main
blood build bqvis.main
blood build bqlight.main
blood build bqlevel.main
blood build bqpack.main
blood build b2qc.main
blood build qc2b.main
blood build bqbench.main
blood build bqweb --emit cdylib --target wasm32-unknown-unknown -o bqweb.wasm
blood test
```

On Linux, install [what the window needs](docs/building.md#on-linux) first. The last build takes `wasm-ld`, from LLVM's `lld`. GitHub also runs the programs in `examples/` and checks what they print.

Blood keeps what it has worked out in `~/.cache/blood/v1/ws`, in a folder for each checkout. The file `origin` in there names the checkout. A folder can grow to gigabytes, and nothing clears it yet, so delete it when you delete the checkout. `BLOOD_DB=<folder>` has Blood use another one, which has to be outside the checkout.

- **Add a test** beside the code, in its `_tests.blood` file. No test needs game files: tests write their own small programs and levels, or use the ones in `examples/`.
- **Don't add game data**, or anything made from it.
- **Match the engines where a mod could tell.** A mod or a level that works elsewhere has to work here. When in doubt, [FTEQW](https://github.com/fte-team/fteqw/tree/f09ac7cccd2d713ddf881d3f1324703082c2cfe4) is right: that commit, playing Quake in single player with its default settings. Where the code does something odd, a comment says whether the engines do it too.
- **Do better where it couldn't.** How a level is made, lit and drawn can be better than theirs. Say what is different and why under "Differences" in the package's README, which [the list of differences](docs/differences.md) links to, and leave a way to compare.
- **Use every core for work that takes long**, with `std.tasks`. What comes out has to be the same however many there are, and a test has to say so.
- **Mind the folders.** Something in `pkg/` can't depend on an app. Leave `vendor/` as it is: `NOTICE.md` there says how to update it.
- **Say it once.** What a user can see, such as an option, a key or a setting, has its place on one page of [docs/](docs/README.md), and other pages link there. How a package works is in its own README. If you add a page, list it in `docs/README.md`.
- **Name what you follow.** If a new file follows a file in Quake or in another engine, start it with the two lines that the others have.

## Checking behaviour on real levels

The tests use levels that they build themselves. If you change physics, collision or movement, also compare what a level does before and after. With a game's `.pak`, and a script of what a player does (see [how to write one](docs/modding/testing.md#play-a-level-by-a-script)):

```bash
./bqserver play pak0.pak pak0.pak:maps/e1m1.bsp script.txt
```

Runs repeat exactly, so the two outputs should be the same unless you meant to change something. If you change `pkg/qcvm/machine/loop.blood`, time it with [`blood bench`](bench/README.md) before and after.
