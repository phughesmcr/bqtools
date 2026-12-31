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
| Dots | Glow and fade | Are plain | `r_particles` |
| Shots, explosions and blood | Leave marks on walls | Leave none | `cl_decals` |
| The light of rockets and explosions | Stops at walls, and throws shadows | Goes through walls | `r_dynamic_shadows` |
| Fire, lava and lamps | Glow into what's around them | Don't | `r_bloom` |
| After a death | You go on from the last save | You begin the level again | `sv_autoload` |

Your own values of these settings wait while it's on. They count again after `classic 0`.

## What else you can have as it was

The switch leaves these alone, as many who know Quake well want them this way:

| Here | In Quake | To have that |
|---|---|---|
| You always run | You walk, and Shift runs | `cl_run 0` |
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

- Lamps fade from one step of their pattern to the next, and don't jump.
- Quad damage glows blue and the pentagram red. In Quake both have the same light.
- Each pixel chooses how fine its texture is. In Quake a whole face does.
- A player who gets caught in a corner that's only a unit deep comes free.

[Everything that differs on purpose](../differences.md) goes through all parts of bqtools, also compared with FTEQW and others.
