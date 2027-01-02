# Contributing

Bug reports and changes are welcome. This is also a project to learn Blood from, so a clearer way to write something is as good a reason for a change as a bug.

## Before you send a change

From the project's folder, all of these should pass. They cover every package. GitHub runs them too, but only on Linux and Windows, so nothing there tests what only a Mac compiles:

```bash
blood pkg fetch
blood check
blood lint
blood test
blood build bqbench.main
sh release/build.sh
sh release/check.sh
```

`sh .github/before-push.sh` runs the first four and looks over what you committed: that it's signed, that links go somewhere, and that nothing names your computer. Its start says how to have it look for more, and how to run the tests on another computer.

`release/build.sh` builds every app and puts the downloads of a release into `dist/`, and `release/check.sh` tries them. On Linux, install [what the window needs](docs/building.md#on-linux) first, and `zip`. The web page takes `wasm-ld`, from LLVM's `lld`. Without it, `sh release/build.sh game cli` builds the rest. GitHub also runs the programs in `examples/` and checks what they print.

On Windows, `release/build.sh` and `release/check.sh` run in Git's bash, and make no web page. `bqbench` can't time other compilers there.

If you change something that draws, plays sound or reads a gamepad and have a Mac, run `sh .github/tests.sh mac` on it, which tests only that. If you have none, say so, and we'll run it.

Blood keeps what it has worked out in `~/.cache/blood/v1/ws`, in a folder for each checkout. The file `origin` in there names the checkout. A folder can grow to gigabytes, so delete it when you delete the checkout. `blood cache prune --max-gb 5` brings all of them together down to 5 GB, and with `--dry-run` it only says what it would remove. `BLOOD_DB=<folder>` has Blood use another one, which has to be outside the checkout.

- **Add a test** beside the code, in its `_tests.blood` file. No test needs game files: tests write their own small programs and levels, or use the ones in `examples/`.
- **Don't add game data**, or anything made from it.
- **Match the engines where a mod could tell.** A mod or a level that works elsewhere has to work here. What id's own engine, [Ironwail and Quakespasm-Spiked](docs/reference/engines.md) agree on is Quake. For what only [FTEQW](https://github.com/fte-team/fteqw/tree/f09ac7cccd2d713ddf881d3f1324703082c2cfe4) has, FTEQW is right. Where the first three disagree, keep what's there unless a mod breaks by it. Where the code does something odd, a comment says whether the engines do it too.
- **Tell a quirk that mods live with from the right way to do it.** Mods of version 6 are made for Quake's oddities or work around them, so there the oddities stay. A program of version 7 is made for FTEQW, and gets the better way that FTEQW has.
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

Runs repeat exactly, so the two outputs should be the same unless you meant to change something.

[`bqbench games`](bench/README.md#trying-the-engine-on-real-games) does this for every level of the games that you have, and needs no script. Save a run before your change, and compare one after it:

```bash
./bqbench games ~/quake --save before.txt
./bqbench games ~/quake --compare before.txt
```

If you change `pkg/qcvm/machine/loop.blood`, time it with [`blood bench`](bench/README.md) before and after.

## Making a release

This is for whoever looks after the repository. The version stands in `pkg/tool/version.blood` and once more in `apps/bqplay/package.blood`, and `CHANGELOG.md` has to say what's in it. `sh release/version.sh` prints it, and fails if the two differ. Before step 1, take out the line "Not released yet." in `CHANGELOG.md`: `release/notes.sh` refuses it, and so does the workflow.

1. Try it: once the tests of the last push to `main` have passed, start the workflow "Release" by hand there. It builds everything for Linux, Windows and the web page, tries it, and keeps the files for a week. It makes no release. If the tests haven't passed yet, it runs them too.
2. Push the tag: `git tag -s v0.1.6 -m "bqtools 0.1.6" && git push origin v0.1.6`. GitHub makes a draft with the files of step 1, which only those see who can write to the repository. If that commit has no trial that went well, or its files are gone, it does all of step 1 first.
3. On a Mac, check out the tag, test it, and fetch the draft's files: `git switch --detach v0.1.6`, `blood test --all-reaching`, and `rm -rf dist && gh release download v0.1.6 -D dist`.
4. Build those for the Mac beside them: `sh release/build.sh game cli`.
5. Sign them, as the start of `release/sign.sh` says, and try them: `sh release/check.sh`.
6. Add them to the draft: `gh release upload v0.1.6 dist/*macos* dist/SHA256SUMS --clobber`.
7. Read the draft, and publish it. From then on neither its files nor its tag can change, and the version can't be used again, even if you delete the release. A mistake takes a new version.
8. Put the page online: start the workflow "Pages" by hand, on `main`. It takes the page from the newest release.

If the tag's workflow fails because of something in the source, nothing is published yet: delete the draft, if there's one, and the tag, which only those who look after the repository can, and go on from step 1.

GitHub often has no Mac free, so a person's Mac builds the files for it. The key for signing stays there too. That's why the attestation, which says that GitHub built a file, is only for the others.
