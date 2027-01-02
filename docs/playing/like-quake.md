[All pages](../README.md) / Playing

# What differs from Quake

A monster, a weapon or a trap does what the game's own program says, as in 1996. But some of what you see and feel is different here. This page says what, and how to have it as it was.

## The switch

**Feel** in the menu, under **Options** and **Game**, goes from modern to classic. In the console it's `classic 1`. It changes these:

| | Modern | Classic, as in Quake | Setting |
|---|---|---|---|
| Your weapon | Low | Higher, so that the status bar hides less of it | `r_viewmodel_quake` |
| A shot of yours | Kicks the view smoothly | Kicks it at once | `v_gunkick` |
| Models | Move smoothly | Go from pose to pose, ten times a second | `r_lerpmodels` |
| Monsters | Walk smoothly | Go from step to step | `r_lerpmove` |
| Explosions, blood and trails | Fire, smoke and drops | Dots, and the fireball of Quake | `cl_particles_quake` |
| Dots | Are round, glow and fade | Are plain squares | `r_particles` |
| Shots, explosions and blood | Leave marks on walls | Leave none | `cl_decals` |
| The light of rockets and explosions | Stops at walls, and throws shadows | Goes through walls | `r_dynamic_shadows` |
| That light | Is orange, and falls on walls that face it | Is white, and also falls on walls that turn away from it | `r_light_quake` |
| Flames and bright colours | Shine on top of the light around them | Look as they were painted | `r_light_quake` |
| Lamps | Fade from step to step | Jump ten times a second | `r_light_quake` |
| Monsters and items | Have the light of the floor and walls around them, from its true side | Have that of one spot under them, always from the east | `r_light_quake` |
| Clouds, water, slime and lava | Are calm | Have smaller clouds, which go twice as fast, and shorter waves | `r_flow_quake` |
| Fire, lava and lamps | Glow into what's around them | Don't | `r_bloom` |
| Sounds | Are smooth | Are rougher, as each value of a sound stays until the next | `s_linearresample` |
| After a death | You go on from the last save | You begin the level again | `sv_autoload` |

Your own values of these settings wait while it's on. They count again after `classic 0`.

Classic also ends as Quake for DOS did: when you quit, the terminal that you started `bqplay` from shows the game's last page, in colours. It's in your own copy of the game, as `end1.bin` or `end2.bin`. Without that file nothing shows, and neither does it on Windows, where the terminal doesn't wait for a game with a window.

## What else you can have as it was

The switch leaves these alone, as many who know Quake well want them this way:

| Here | In Quake | To have that |
|---|---|---|
| You always run | You walk, and Shift runs | `cl_run 0` |
| A key moves you in the next picture | You move with the game's next frame, 72 times a second | `cl_nopred 1` |
| In a game on another machine, your weapons fire with the key | They fire once the server says so | `cl_predict_weapons 0` |
| The mouse looks up and down | Only while you hold a key | `freelook 0` |
| You can look almost straight up and down | 70 degrees up and 80 down | `cl_minpitch -70; cl_maxpitch 80` |
| Shots go where you look | They go up or down to a monster near your aim | `sv_aim 0.93` |
| There's a crosshair | There's none, until you ask for it | `crosshair 0` |
| A wide window shows more at the sides | The picture is always as wide as `fov` says | `fov_adapt 0` |
| A weapon keeps its shape in a wide view | It gets longer with it | `r_viewmodel_fov 0` |
| The picture is brighter | Darker, unless you change it | `gamma 1; contrast 1` |
| Water muffles sounds | It doesn't | `snd_waterfx 0` |
| The game saves by itself | Only you save | `sv_autosave 0` |
| The re-release's newer models show, if you have them | The first ones | `r_enhancedmodels 0` |

[The console](../reference/console.md#keep-a-setting) says how to keep a setting.

## What stays different

There's no setting for these:

- A colour can have any brightness here. In Quake's own renderer each has 64 shades, out of 256 colours, so dark corners are rougher and tinted there.
- Under water, the picture sways slowly. In Quake it bends in short waves, and has at most 320 by 200 pixels.
- When you're hurt or under water, the colour lies over the view alone. In Quake it also covers the status bar, the console and all texts.
- An explosion also lights up boxes of ammo and health, and in Quake it doesn't. The light of a shot ends softly, and there it has an edge.
- The weapon always shows if you want it. In Quake it's gone if `fov` is over 90.
- Quad damage glows blue and the pentagram red. In Quake both have the same light.
- Each pixel chooses how fine its texture is. In Quake a whole face does.
- Who runs ahead and to the side at once goes at 45 degrees. In Quake it depends: with Shift it's 60, as `cl_sidespeed` is 350 there and Shift doubles it, and with "Always Run" in its menu 41. The speed is the same everywhere, as the server allows 320.
- At the end of a level, the time has thousandths.
- A player who gets caught in a corner that's only a unit deep comes free.

[Everything that differs on purpose](../differences.md) goes through all parts of bqtools, also compared with FTEQW and others.
