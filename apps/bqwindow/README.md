# bqwindow

Plays Quake and Hexen II in a window. **[PLAYING.md](../../PLAYING.md)** is the manual: the keys, the menu, the settings and games with others. This page is about building bqwindow, and what it does differently from other engines.

```bash
blood build bqwindow.main
./bqwindow
```

It runs on a Mac and [on Linux](#on-linux). Blood's own [ui](https://github.com/anomalyco/blood/tree/dev/pkg/ui) opens the window, and [play](../../pkg/play/README.md) is the game.

## An app to double-click

```bash
sh apps/bqwindow/app.sh
```

On a Mac this makes `bqtools.app` in the folder that you're in. Move it where you like: into `Applications`, or beside `id1`, whose Quake it then takes first. Apple hasn't signed it. A Mac that built it gives no warning. On any other, Open Anyway in System Settings, under Privacy & Security, starts it.

On Linux it takes [what the window is built with](#on-linux) and makes an archive, such as `bqtools-0.1.0-linux-x86_64.tar.gz`. It has the program, an entry for the desktop's menu, the icon and the licences. This installs it for you alone. With `sudo` and `/usr/local` it's there for everyone:

```bash
mkdir -p ~/.local
tar -xzf bqtools-*-linux-*.tar.gz -C ~/.local
```

To remove it, delete the files that `tar -tzf` lists. Another computer needs the same kind of processor and a Vulkan driver. An archive made on Ubuntu 24.04 also needs glibc 2.38 or later. Most desktops have the other libraries. On an Ubuntu without a desktop, this gets them:

```bash
sudo apt install libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6 \
  libvulkan1 mesa-vulkan-drivers libegl1 libx11-6 libxi6 libxfixes3 libasound2t64 libasound2-plugins
```

## On Linux

Building takes Clang 19 or later, LLD, the headers of a few libraries, and `wgpu-native` 29, which draws with Vulkan. On Ubuntu 24.04:

```bash
sudo apt install clang-19 lld-19 unzip libwayland-dev libxcb1-dev libxcb-randr0-dev libxkbcommon-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev
curl -fL "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-$(uname -m)-release.zip" -o /tmp/wgpu.zip
unzip /tmp/wgpu.zip -d /tmp/wgpu-native
sudo cp -r /tmp/wgpu-native/include/webgpu /usr/local/include/
sudo cp /tmp/wgpu-native/lib/libwgpu_native.a /usr/local/lib/
export BLOOD_CC=clang-19
blood build bqwindow.main
```

Ubuntu's `clang` is version 18, so `BLOOD_CC` names the newer one, for `app.sh` and `blood test` as well. The headers have to be in `/usr/local` or `/usr`. If some are missing, the program builds all the same, but can't open a window.

These should be the packages of other systems. Nobody has tried them:

| System | Packages |
|---|---|
| Fedora | `clang lld unzip wayland-devel libxcb-devel libxkbcommon-devel freetype-devel harfbuzz-devel fontconfig-devel` |
| Arch | `clang lld unzip wayland libxcb libxkbcommon freetype2 harfbuzz fontconfig` |

These things differ from a Mac:

- **The window is one of X11**, and under Wayland one of Xwayland, since `ui` can't hold the mouse in Wayland itself.
- **The processor draws the level by default.** `vid_renderer gl`, or "graphics card" in the menu, has the card do it, with [gles](../../pkg/gles/README.md) and OpenGL ES 3. We only tried that with Mesa's software driver.
- **A point is always one pixel**, so the window opens small on a screen with many pixels to the inch. Fill the screen, or drag its edge.
- **A gamepad** is read from `/dev/input`, if [the system lets you](../../pkg/gamepad/README.md).

We tried it on Ubuntu 24.04 in a container, with X11 and with Wayland, and not on a real desktop.

## What draws the level

On a Mac the graphics card does, with [card](../../pkg/card/README.md). If it can't, [render](../../pkg/render/README.md) does the work on every core of the processor. The two pictures are the same but for a pixel here and there.

The game runs in 72 frames a second. The view goes on between them, as often as the display shows a new picture. While you stand still, only what moves is drawn again, and water, the sky and flickering lights go on 24 times a second.

## Differences

These are deliberate. [play](../../pkg/play/README.md#differences) has those of the view, the bar and the console, and [sound](../../pkg/sound/README.md#differences) those of the sound.

- **The game waits and is silent while another window is in front.** FTEQW goes on, with `s_inactive` at 1. A monster shouldn't get you while you answer a message.
- **A stick counts from where it leans to, not by each axis**, and it's slow near its middle, so small motions are exact. FTEQW takes each axis by itself, and evenly. The speeds, the dead zone and the settings are Ironwail's.
- **A gamepad's buttons are close to those of the 2021 re-release**, with the triggers for jumping and firing. In FTEQW the d-pad walks. Here it chooses weapons, as a stick walks better.
- **The wheel of weapons is on the left shoulder**, and in FTEQW on the right. It shows only the weapons that you have.
- **A gamepad shakes after a hit, a shot or an explosion.** FTEQW leaves that to a mod. Ironwail goes by how loud a sound is, so a monster's roar shakes it too.
- **A gamepad's menu button lets another player in.** In FTEQW, `cl_splitscreen` says how many play, and each gamepad gets the next number.
- **`cl_sbar` is 1**, with the bar below the level as in Quake. FTEQW has 0. Only we have `cl_sbar 3`.
- **`crosshair` has two marks.** FTEQW has many more. These grow with the window.
- **`lookstrafe` counts only with `+mlook`**, which needs a key only with `freelook 0`. In FTEQW, `lookstrafe 1` alone means that the mouse never turns you.
- **`sensitivity` is 3**, as in Quake. FTEQW has 10.
- **There's no `m_filter` and no `m_accel`.** The first makes the view lag behind the mouse, and the second makes turns harder to learn.
- **`cl_maxfps` goes by the display.** FTEQW stops at 250 pictures a second. There's no `vid_vsync`, as the system decides when a picture shows.
- **Water muffles the sounds**, as in Ironwail. FTEQW does something like it only with OpenAL.
- **`scr_conspeed 0` has the console there at once.** In FTEQW it would never come.
- **`s_mixahead` is 0.05**, so that a shot sounds sooner. FTEQW has 0.1.

## Limits

- There's no map from above, as [bqclient](../bqclient/README.md) has.
- The window opens in the size that you left it with, but not in the same place, as `ui` can't say where it was.
- While you drag the edge of the window, the view keeps its size and the sound stops.
