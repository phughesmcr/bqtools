[All pages](README.md) / Start here

# Build from source

How to build bqtools on a Mac or on Linux. It takes Blood, Clang and a clone of the repository. The [releases page](install.md) has the programs already built.

## Blood

You need [Blood](https://github.com/anomalyco/blood#get-started) 0.0.30, and macOS 15 on Apple silicon, or Linux. On a Mac it takes Apple's Clang 17 or later. On Linux it takes Clang 16 or later, or 18 on ARM. A newer Blood refuses to build this, so name the version:

```bash
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh --version 0.0.30
```

If you have a newer one, `blood toolchain install 0.0.30` puts this one beside it. `export BLOOD_TOOLCHAIN=0.0.30` then chooses it, in the terminal that you're in.

## The tools

```bash
git clone https://github.com/phughesmcr/bqtools && cd bqtools
blood pkg fetch
blood build bqcc.main
blood build bqcvm.main
./bqcc examples/hello/progs.src -o hello.dat
./bqcvm run hello.dat main
```

Each program goes into the folder that you're in. The last two lines compile a little QuakeC, the language of Quake's game code, and run it:

```text
6 * 7 = 42
10! = 3628800
vlen('6.000000 8.000000 0.000000') = 10
```

These are the other tools:

```bash
for app in bqserver bqbsp bqvis bqlight bqlevel bqpack bqagent; do blood build $app.main --lto full; done
```

`--lto full` takes a few times as long to build, and the programs work the same without it. With it, a picture that the processor draws takes half the time, and `bqserver check` a little more than half. [Notes on Blood](developing/blood.md#notes-on-blood-0030) says why.

## The game in a window

On a Mac this is enough:

```bash
blood build bqplay.main --lto full
./bqplay
```

### On Linux

Building takes Clang 19 or later, LLD, the headers of a few libraries, and `wgpu-native` 29, which draws with Vulkan. On Ubuntu 24.04:

```bash
sudo apt install clang-19 lld-19 unzip libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev
curl -fL "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-$(uname -m)-release.zip" -o /tmp/wgpu.zip
unzip /tmp/wgpu.zip -d /tmp/wgpu-native
sudo cp -r /tmp/wgpu-native/include/webgpu /usr/local/include/
sudo cp /tmp/wgpu-native/lib/libwgpu_native.a /usr/local/lib/
blood build bqplay.main --lto full
```

Ubuntu 24.04's own `clang` is version 18, and Blood finds the newer one beside it. The headers have to be in `/usr/local` or `/usr`. If some are missing, the program builds all the same, but can't open a window.

These should be the packages of other systems. Nobody has tried them:

| System | Packages |
|---|---|
| Fedora | `clang lld unzip wayland-devel libxcb-devel libxkbcommon-devel freetype-devel harfbuzz-devel fontconfig-devel` |
| Arch | `clang lld unzip wayland libxcb libxkbcommon freetype2 harfbuzz fontconfig` |

These things differ from a Mac:

- **The window is one of X11**, and under Wayland one of Xwayland, since `ui` can't hold the mouse in Wayland itself.
- **The processor draws the level by default.** `vid_renderer gl`, or "graphics card" in the menu, has the card do it, with [gles](../pkg/gles/README.md) and OpenGL ES 3. We tried that with Mesa's software driver, and with an RTX 4090 under WSL, where it takes `GALLIUM_DRIVER=d3d12 MESA_D3D12_DEFAULT_ADAPTER_NAME=NVIDIA`.
- **A point is always one pixel**, so the window opens small on a screen with many pixels to the inch. Fill the screen, or drag its edge.
- **A gamepad** is read from `/dev/input`, if [the system lets you](../pkg/gamepad/README.md).

We tried it on Ubuntu 24.04 in a container, with X11 and with Wayland, and not on a real desktop.

## The web page

[Play in a web page](playing/browser.md#make-the-page) says how. It takes `wasm-ld` besides Blood, which comes with LLVM's `lld`.

## Archives to hand out

```bash
sh release/build.sh         # the game, the tools and the web page
sh release/build.sh game    # one of them: game, cli or web
sh release/check.sh         # tries what came out
```

They go into `dist/`, and [Get the programs](install.md) says how to install them. The web page takes `zip` too, and on a Mac the game's archive takes Xcode 26. A Mac opens an app that it built itself without a warning. An archive made on Linux needs a glibc as new as that of the computer that made it.

## Change the code

[CONTRIBUTING.md](../CONTRIBUTING.md) says what has to pass before you send a change, and [the tour](developing/tour.md) where to start reading.
