[All pages](README.md) / Start here

# Get the programs

Where to download bqtools, and how to start what's in it. To make the programs yourself, see [Build from source](building.md).

The [releases page](https://github.com/phughesmcr/bqtools/releases) has three things to choose from. `0.1.4` stands for the version:

| Archive | For | What's in it |
|---|---|---|
| `bqtools-game-0.1.4-…` | Players | **bqplay**, which plays Quake and Hexen II in a window |
| `bqtools-cli-0.1.4-…` | Modders and mappers | [The tools](reference/programs.md) for the command line, the server, and **bqagent**, which plays by lines of text |
| `bqtools-web-0.1.4.zip` | Your own website | [The page](playing/browser.md) that plays in a browser, with Horde, our own game, in it |

The first two are there for these systems:

| Name ends in | System |
|---|---|
| `macos-arm64` | macOS 15 or later on Apple silicon |
| `linux-x86_64` | Linux on a processor with AVX2: Intel's since 2013, AMD's since 2015 |
| `linux-arm64` | Linux on Armv8.2 with the dot product, which a Raspberry Pi 5 has, and a 4 hasn't |

The tools are also there for Windows, in `bqtools-cli-…-windows-x86_64.zip`. That's [experimental](#the-tools-on-windows).

The first and the last have Horde in them, a small game of ours. Quake's own files aren't included. [Start playing](playing/start.md) says where bqtools finds yours, and where to get a game that's free.

## The game on a Mac

Unpack the archive, and move `bqtools.app` where you like: into `Applications`, or beside `id1`, whose Quake it then takes first.

The first time, macOS asks whether to open it, as you downloaded it. If it refuses, choose Open Anyway in System Settings, under Privacy & Security.

## The game on Linux

The archive has the program, Horde, an entry for the desktop's menu, the icon and the licences. This installs it for you alone. With `sudo` and `/usr/local` it's there for everyone:

```bash
mkdir -p ~/.local
tar -xzf bqtools-game-*-linux-*.tar.gz -C ~/.local
```

To remove it, delete the files that `tar -tzf` lists.

It needs a Vulkan driver, and glibc 2.36 or later. We tried Ubuntu 24.04 and Fedora 43. On Debian 12 the window stayed white with Mesa's software driver. Most desktops have the other libraries. On an Ubuntu without a desktop, this gets them:

```bash
sudo apt install libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6 \
  libvulkan1 mesa-vulkan-drivers libegl1 libx11-6 libxi6 libxfixes3 libasound2t64 libasound2-plugins
```

## The tools

Unpack the archive. The programs start from its folder, as in `./bqcc`, and that's how these pages write them. To call them from anywhere, put the folder into your `PATH`, and leave out the `./`.

The commands that name something in `examples/` need [the repository](https://github.com/phughesmcr/bqtools) as well: `git clone` it, or take `Source code` from the same page.

## The tools on Windows

These are experimental. All tests pass on Windows Server 2025, which GitHub has for that, and each of the tools has run on one PC with Windows 11. The processor needs AVX2. Unpack the ZIP, and start the programs from PowerShell in its folder, as in `.\bqcc`.

They aren't signed, so Windows may warn you about them. The attestation says that GitHub built them from our source, and [Check a download](#check-a-download) has the sum of each file.

What doesn't work there yet:

- **The game.** It isn't in the download, as it has no mouse look, no sound and no gamepads on Windows.
- **`*` in the name of a file.** PowerShell hands it to a program as it stands. Instead of `examples/hello/*.blood`, write `(Get-Item examples/hello/*.blood).FullName`.
- **Typing in `bqserver`.** Give it commands with `--command` or `--config` when you start it.
- **`bqagent --with-others`** waits for your next line before the game goes on.

## Check a download

`SHA256SUMS` lies beside the archives. In the folder with both:

```bash
shasum -a 256 -c SHA256SUMS --ignore-missing    # on a Mac
sha256sum -c SHA256SUMS --ignore-missing        # on Linux
```

In PowerShell, `Get-FileHash` prints the sum of a file, to compare with the one in there.

[The changelog](../CHANGELOG.md) says how to see who built a file, and what each version brings.
