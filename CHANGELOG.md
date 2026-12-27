# Changelog

What each version brings, for those who use it. The text of a version is also that of [its page](https://github.com/phughesmcr/bqtools/releases).

## 0.1.0

The first version with finished programs to download. A small game of our own, Horde, comes with the window and the web page: ten waves of machines in an old foundry. Its sounds are mixed from [recordings that people gave away](https://github.com/phughesmcr/bqtools/blob/v0.1.0/examples/forge/recordings/CREDITS.md). Playing Quake takes its files, or [LibreQuake](https://github.com/lavenderdotpet/LibreQuake/releases), which is free.

| Download | What it's for |
|---|---|
| `bqtools-game` | Plays Quake and Hexen II in a window: an app for the Mac, and a folder with `bin` and `share` for Linux |
| `bqtools-cli` | The programs for the command line: compilers, tools for levels and archives, a server, and the game in a terminal |
| `bqtools-web` | The game as a web page, for a website of your own. To play in ours, there's nothing to download: <https://phughesmcr.github.io/bqtools/> |

**For players.** Quake, its mission packs, the 2021 re-release and Hexen II, with menus, saved games, music, gamepads, split screen, and multiplayer on Quake and QuakeWorld servers. Walls and skins can have relief and gloss, and models are lit from where their light comes from. The sticks have a dead zone and a curve each, and `ignore` silences a player. The web page has touch controls.

**For modders.** `bqcc` compiles QuakeC as `fteqcc` does, warns of likely mistakes, and works in your editor, where it can also rename a function in every file. You can also rewrite a mod's code while the game runs: it uses each change that you save, without restarting the level. `bqcvm` debugs a program and turns it back into source. `bqserver check` plays every level of a mod and says what goes wrong.

**For mappers.** `bqbsp`, `bqvis` and `bqlight` make a level from the map of an editor, with coloured light. `--lux` also saves the directions that the light comes from. `bqlevel` looks into a finished level and turns it back into a map. `bqpack` makes PAK, PK3 and WAD files.

**For Blood coders.** You can read a compiler, a virtual machine, a renderer and a game server, none of which has C of our own. You can also write Quake mods in Blood.

### What it runs on

- **A Mac** with Apple silicon, and macOS 15 or later. The app and the programs are signed and notarised. macOS only asks, the first time, whether to open something that you downloaded.
- **Linux** with glibc 2.36 or later. We tried Ubuntu 24.04 and Fedora 43. On Debian 12 the programs for the command line work, but the window of the game stayed white with the driver that draws without a card. On x86-64 the processor needs AVX2, which Intel's Core has since its fourth generation, and every Ryzen. On arm64 it needs Armv8.2 with the dot product, which a Raspberry Pi 5 has, and a Raspberry Pi 4 hasn't.
- **Windows** isn't supported yet.

[Get the programs](https://github.com/phughesmcr/bqtools/blob/v0.1.0/docs/install.md) says how to install them, and which libraries the game takes on Linux.

### Known limits

- On Linux the processor draws the level, unless you set `vid_renderer gl`. The graphics card has only been tried with Mesa's software driver.
- The window is one of X11. On a desktop with Wayland it needs Xwayland.
- The web page has no multiplayer, and uses one core. It can be played by touch, but nobody has tried that on a real phone yet.
- `bqlight` doesn't know [a few keys of ericw-tools](https://github.com/phughesmcr/bqtools/blob/v0.1.0/docs/mapping/from-ericw-tools.md#keys-that-do-nothing) yet.
- This is a version before 1.0, so options and formats of our own can still change. So can saved games.

### Check a download

`SHA256SUMS` has the checksum of each file. In the folder with your downloads:

```bash
shasum -a 256 --check --ignore-missing SHA256SUMS
```

The files of a release can't change once it's there. With GitHub's own program, `gh release verify-asset v0.1.0 FILE --repo phughesmcr/bqtools` shows that yours is one of them. `gh attestation verify FILE --repo phughesmcr/bqtools` shows that GitHub built a file for Linux, or the web page, from this source. The files for the Mac have Apple's signature in its place: `codesign --verify --strict --check-notarization -R=notarized bqtools.app`.
