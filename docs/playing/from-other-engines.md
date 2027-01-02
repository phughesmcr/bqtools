[All pages](../README.md) / Playing

# If you know another engine

What of theirs works here, and what bqplay does differently from FTEQW, Ironwail and QuakeSpasm.

[FTEQW, QSS, Ironwail, DarkPlaces and bqtools compared](../reference/engines.md) has long lists of what each can do.

## What you can keep

- **Your files and mods** stay [where they are](start.md#where-the-files-go).
- **Your config** works as far as we have its commands: `exec NAME` [runs one](../reference/console.md#a-config-from-another-engine).
- **A launcher** or a shortcut only needs [another program's name](../reference/command-line.md#what-launchers-write).
- **Saved games** work, [within limits](../../pkg/qcserver/README.md#saved-games).

## Differences

These are deliberate. There are more in [play](../../pkg/play/README.md#differences), about the view, the bar and the console, and in [sound](../../pkg/sound/README.md#differences).

- **The game waits and is silent while another window is in front.** FTEQW goes on, with `s_inactive` at 1. A monster shouldn't get you while you answer a message.
- **A stick counts from where it leans to, not by each axis**, and it's slow near its middle, so small motions are exact. FTEQW takes each axis by itself, and evenly. The speeds, the dead zone and the settings are Ironwail's.
- **A gamepad's buttons are close to those of the 2021 re-release**, with the triggers for jumping and firing. In FTEQW the d-pad walks. Here it chooses weapons, as a stick walks better.
- **The wheel of weapons is on the left shoulder**, and in FTEQW on the right. It shows only the weapons that you have.
- **A gamepad shakes after a hit, a shot or an explosion.** FTEQW leaves that to a mod. Ironwail goes by how loud a sound is, so a monster's roar shakes it too.
- **A gamepad's menu button lets another player in.** In FTEQW, `cl_splitscreen` says how many play, and each gamepad gets the next number.
- **`cl_sbar` is 1**, with the bar below the level as in Quake. FTEQW has 0. Only we have `cl_sbar 3`.
- **`crosshair` has two marks**, and with a number less than 0 any letter of the game's font, as in Ironwail. FTEQW has many more marks. These grow with the window.
- **`lookstrafe` counts only with `+mlook`**, which needs a key only with `freelook 0`. In FTEQW, `lookstrafe 1` alone means that the mouse never turns you.
- **`sensitivity` is 3**, as in Quake. FTEQW has 10.
- **`cl_sidespeed` is 400**, as in FTEQW, and QuakeSpasm and Ironwail have 350. With Shift they go to the side at 700 and ahead at 400, so who does both goes at 60 degrees from ahead, and here at 45. You're no slower here: no server lets anybody go faster than 320.
- **There's no `m_filter` and no `m_accel`.** The first makes the view lag behind the mouse, and the second makes turns harder to learn.
- **`cl_maxfps` goes by the display.** FTEQW stops at 250 pictures a second. There's no `vid_vsync`, as the system decides when a picture shows.
- **Water muffles the sounds**, as in Ironwail. FTEQW does something like it only with OpenAL.
- **`r_bloom` is 1**, so fire and lamps [glow a little](picture.md). FTEQW and DarkPlaces have 0.
- **The light of rockets and explosions stops at walls** and throws shadows, unless `r_dynamic_shadows` is 0. Ironwail's and QuakeSpasm's goes through them.
- **`scr_conspeed 0` has the console there at once.** In FTEQW it would never come.
- **`s_mixahead` is 0.05**, so that a shot sounds sooner. FTEQW has 0.1.

## Limits

- There's no map from above. Only [bqagent](../reference/bqagent.md#the-map) draws one, as text.
- The window opens in the size that you left it with, but not in the same place, as `ui` can't say where it was.
- While you drag the edge of the window, the view keeps its size and the sound stops.

FTEQW or Ironwail can also do these, and bqplay can't:

- **Picture**: a level lit by real-time lights, coronas, a choice of particles (`r_particledesc`), and a sky of six pictures that moves (`skywind`).
- **Bar and messages**: other layouts of the bar (`hudstyle`, `cl_hudswap`), a picture as the crosshair (`crosshairimage`), names over your team mates (`scr_autoid`), and pictures for who killed whom (`r_tracker`). Four lines of messages show at most, and the window's title names only the level (`cl_titlestats`).
- **Sound**: a choice of the device that plays. It's the one that the system uses.
- **Gamepads**: aiming by tilting the gamepad (gyro), and flick stick.
- **Recordings**: marks to jump to (`demo_jump_mark`), and making a video.
- **Servers**: `bqserver` doesn't record its games (`sv_demorecord`), though each player can [record their own](saves.md#recordings). It doesn't tell a master server about itself either (`sv_public`), so players who aren't on your network at home need its address.
- **Around the game**: voice chat, IRC, SQL and plugins.
