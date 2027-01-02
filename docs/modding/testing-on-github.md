[All pages](../README.md) / Modding

# Test a mod on GitHub

How to have GitHub compile your mod, build its level and play a script in it each time you push. If a change breaks something, GitHub sends you a mail, and the log has the line that failed.

GitHub's machines don't have Quake, and you can't put its files there. So the test plays a level of your own. What's missing of the game makes no difference to its code: the monsters have no pictures, but they move, fight and die.

## 1. What to check

A script for [bqagent](../reference/bqagent.md#scripts) says what the player does and what should come of it. This one is for [the mod with the pad](first-mod.md), and is in [hop.txt](../../examples/hop/hop.txt). The armour lies on a ledge that only the pad gets you to:

```text
expect armour == 0
wait 300 +forward until armour == 150
```

Try it on your own computer first:

```bash
./bqagent hop.bsp --program progs.dat --script hop.txt
```

## 2. What GitHub does

Put this into `.github/workflows/test.yml` of your mod. It's for a repository with the code in `src`, and the map, its pictures and the script in `maps`. `0.1.7` is the version of bqtools:

```yaml
name: Test
on: [push, pull_request]
permissions:
  contents: read
env:
  BQTOOLS: 0.1.7
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v7
      - name: Get bqtools
        env:
          GH_TOKEN: ${{ github.token }}
        run: |
          name=bqtools-cli-$BQTOOLS-linux-x86_64
          gh release download "v$BQTOOLS" --repo phughesmcr/bqtools --pattern "$name.tar.gz" --dir "$RUNNER_TEMP"
          tar -xzf "$RUNNER_TEMP/$name.tar.gz" -C "$RUNNER_TEMP"
          echo "$RUNNER_TEMP/$name" >> "$GITHUB_PATH"
      - name: Compile the code
        run: bqcc src/progs.src -o progs.dat
      - name: Build the level
        run: |
          bqpack make maps/hop.wad maps/pictures
          bqbsp maps/hop.map --leaktest
          bqvis maps/hop.bsp
          bqlight maps/hop.bsp
          bqlevel check maps/hop.bsp
      - name: Play it
        run: bqagent maps/hop.bsp --program progs.dat --script maps/hop.txt
```

Each step ends the test if its program does: `bqcc` with a mistake in the code, `bqbsp --leaktest` with a hole in the level, and `bqagent` with a line that isn't so, or with a fault in the mod's program. The log has the reason in its last lines.

If a level takes long to light, leave out `bqlight`. The script plays the same in the dark.

## Go on

- [Conditions](../reference/bqagent.md#conditions) lists what a script can check.
- `bqcc --engines` says [which engines have all that the mod calls](../reference/bqcvm.md#which-engines-have-it). Its list in the log shows when a change needs a newer engine.
- [Test a mod without a screen](testing.md) has the other ways, such as comparing two programs.
