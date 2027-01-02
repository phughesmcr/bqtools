[All pages](../README.md) / Playing

# The picture and the status bar

The settings for what you see. The menu has most of them under **Options**. The others go into [the console](../reference/console.md), which also says [how to keep them](../reference/console.md#keep-a-setting). [What differs from Quake](like-quake.md) has those that bring back how it was.

## The window and the view

| Setting | Default | |
|---|---|---|
| `vid_fullscreen` | 0 | 1 fills the screen |
| `vid_width`, `vid_height` | 1152, 720 | The size of the window, in points. It opens in the size that you left it with |
| `vid_renderer` | | Who draws the level: `metal` or `gl` is the graphics card, and `sw` the processor. Without a value it's the card on a Mac, and the processor on Linux and Windows |
| `r_renderscale` | 1 | How many pixels to draw for each of the window's, across and down, from 0.1 to 2 |
| `vid_multisample` | 0 | 2 or 4 smooth the edges, if the card draws |
| `gl_texture_anisotropy` | 1 | Up to 16, for clear floors far away, if the card draws |
| `gl_picmip` | 0 | 1 to 5 halve finer pictures and those of the sky that often, across and down, which saves memory |
| `gl_texturemode` | nn | `nn` has sharp texels, `ll` smooth ones, and `nll` sharp ones near by. [render](../../pkg/render/README.md#smooth-textures) has them all |
| `cl_maxfps` | 0 | How many pictures a second at most. 0 is as many as the display shows |
| `gamma`, `contrast` | 0.7, 1.3 | How bright it is. Below 1, `gamma` makes the dark parts brighter. `contrast` multiplies all of it |
| `fov` | 90 | How many degrees a picture of 4 by 3 shows from left to right. A wider one shows more |
| `fov_adapt` | 1 | At 0, `fov` goes for the whole width of any picture |
| `zoom_fov` | 30 | The same while you look closer with `+zoom` or `togglezoom` |
| `chase_active` | 0 | 1 looks at you from behind |
| `chase_back`, `chase_right`, `chase_up` | 100, 0, 16 | Where that camera is |
| `crosshair` | 1 | 1 is a cross, 2 a dot and 0 nothing. A number less than 0 is a letter of the game's own font, as in Ironwail: -43 is letter 43, a `+` |
| `crosshaircolor`, `crosshairalpha`, `scr_crosshairscale` | 0xffffff, 1, 1 | Its colour, how solid it is, and its size |
| `crosshairsize` | 8 | Its size as FTEQW has it: 16 is twice as large, on top of `scr_crosshairscale` |
| `r_drawviewmodel` | 1 | Your weapon. 0 hides it, and between 0 and 1 you can look through it |
| `r_viewmodel_fov` | 90 | The field of view for the weapon, whatever `fov` is. 0 is as `fov`, and so is `cl_gun_fovscale 0` |
| `cl_gun_x`, `cl_gun_y`, `cl_gun_z` | 0 | How far the weapon is moved to the right, up and ahead |
| `r_viewmodel_quake` | 0 | 1 holds the weapon as high as Quake did: higher, the more of the status bar shows |
| `r_enhancedmodels` | 1 | Whether to show the re-release's newer models, if the game has them |
| `lang` | | The language of the re-release's texts: `en`, `fr`, `de`, `it`, `ru` or `es`. Without a value it's the system's |

### What moves the view

| Setting | Default | |
|---|---|---|
| `cl_bob`, `cl_bobcycle`, `cl_bobup` | 0.02, 0.6, 0.5 | How far you bob as you walk, how many seconds two steps take, and how much of that is on the way up. `cl_bob 0` keeps the view level |
| `cl_rollangle` | 2 | How many degrees the view tilts as you step to the side |
| `v_gunkick` | 2 | How your shots kick the view: 0 not at all, 1 at once as in Quake, and 2 smoothly |
| `v_kickpitch`, `v_kickroll`, `v_kicktime` | 0.6, 0.6, 0.5 | How far a hit throws your head, up or down and to the side, and for how many seconds |
| `r_waterwarp` | 1 | How far the view sways under water. 0 keeps it still |
| `v_idlescale` | 0 | How much the view sways while you stand |

### What it shows

| Setting | Default | |
|---|---|---|
| `r_dynamic` | 1 | Whether shots, rockets and explosions light up what's around them |
| `r_dynamic_shadows` | 4 | How many of those lights throw shadows at once, up to 4. The others stop at walls. With 1 all of them only do that, and with 0 they go through walls as in Quake. If the processor draws, it's 2 at most, and only walls and doors throw shadows. It's 2 [in a browser](browser.md) |
| `r_bloom` | 1 | How strongly fire, lava, teleporters and lamps glow into what's around them, up to 2. 0 is not at all, as in Quake. If the processor draws, there's none. It's 0 on a phone [in a browser](browser.md). In the menu it's **Glow around lights** |
| `r_flatlightstyles` | 0 | 1 keeps a level's lamps from flickering, each as bright as it is on average. In the menu it's **Flickering lamps** |
| `r_light_quake` | 0 | 1 has light fall as in Quake's own renderer. Lamps jump, explosions and shots are white and also light up walls that turn away from them, flames look as they were painted, and a monster has the light right under it |
| `r_flow_quake` | 0 | 1 has clouds, water, slime and lava move as there: smaller clouds, twice as fast, and shorter waves |
| `gl_flashblend` | 0 | 1 shows those lights as balls instead, as the first GLQuake did |
| `r_shadows` | 0 | How dark the round shadow under a monster or an item is, from 0 to 1. It's there without any light nearby |
| `r_noshadow_list` | bolts and lasers | Models without one, with commas between their names |
| `cl_particles_quake` | 0 | 1 shows explosions, shots, blood and trails as dots, as Quake did, and 0 as fire, smoke, sparks and drops. A mod's own effects stay as they are. In the menu it's **Fire and blood** |
| `r_particles` | 1 | How dots look: 1 has them glow, streak and fade, 2 makes them plain squares as in Quake, and 0 leaves out dots, fire, smoke and a mod's effects. In the menu it's **Sparks and dots** |
| `cl_decals` | 1 | Whether explosions, shots and blood leave marks on walls. 0 also takes away those that are there |
| `cl_decals_max` | 1024 | How many marks there can be, up to 4096. The oldest goes for a new one |
| `cl_decals_time`, `cl_decals_fadetime` | 60, 5 | After how many seconds a mark begins to fade, and how long that takes it |
| `cl_deadbodyfilter` | 0 | 1 hides players who lie dead, and 2 also those who are falling |
| `cl_gibfilter` | 0 | 1 hides what's left of players and monsters that were blown to pieces, but not a monster's head |
| `r_lerpmodels` | 1 | Which models go smoothly from pose to pose. 1 leaves out the flash of a gun and the models of `r_nolerp_list`, 2 leaves out nothing, and with 0 none do, as in the first Quake. In the menu it's **Smooth movement**: on, full and off |
| `r_lerpmove` | 1 | 0 has monsters go from step to step at once |
| `r_nolerp_list` | flames and two weapons | Models that go from pose to pose at once unless `r_lerpmodels` is 2, with commas between their names |
| `gl_overbright` | 1 | Whether light can make a wall brighter than it was painted |
| `gl_fullbrights` | 1 | Whether some colours shine in the dark, such as lamps and eyes |
| `r_fastsky` | 0 | 1 gives the sky one colour |
| `r_skyfog` | 0.5 | How much of the sky a level's fog hides |
| `r_wateralpha` | 1 | How much water hides, from 0 to 1, in levels that are made for it and don't say it themselves |
| `external_vis` | 1 | Whether a level takes what can be seen from where from a `.vis` file. With one from VisPatch, `r_wateralpha` works in id's own levels too. It's `maps/NAME.vis`, or one file for all levels in a game's folder, such as `id1/id1.vis`. 0 goes without, from the next level on |
| `r_slimealpha`, `r_lavaalpha`, `r_telealpha` | 0 | The same for slime, lava and teleporters. 0 is as `r_wateralpha` |
| `gl_polyblend`, `gl_cshiftpercent` | 1, 100 | Whether the view gets a tint under water, after a hit and with powers, and how strong that is |
| `gl_cshiftpercent_contents`, `_damage`, `_bonus`, `_powerup` | 100 | The same for one kind of tint alone: under water, after a hit, for an item, and with a power |
| `con_notifytime`, `scr_centertime` | 3, 2 | How many seconds a message stays, and a text in the middle |
| `scr_showfps`, `scr_showspeed` | 0 | 1 shows how many pictures there are in a second, or how fast you go |
| `scr_clock` | 0 | 1 shows the time in the level, and 2 the time of day |

### How you move

| Setting | Default | |
|---|---|---|
| `cl_run` | 1 | 0 walks, and Shift runs |
| `cl_nopred` | 0 | A key moves you in the next picture. 1 waits for the game's next frame, or for the server's answer. In the menu it's **Walk at once**, under **Options** and **Mouse and gamepad** |
| `cl_predict_weapons` | 1 | Your weapons [fire with the key](with-others.md#weapons-that-fire-at-once) in a game on another machine. 0 waits for the server's answer. In the menu it's **Shoot at once** |
| `cl_forwardspeed`, `cl_sidespeed`, `cl_upspeed` | 400 | How fast you run, in units a second. Walking is half of that. Up to 200 it's how fast you walk, and running is twice that, as Quake's old configs have it |
| `cl_movespeedkey` | 2 | How many times as fast as walking it is to run |
| `cl_backspeed` | | The same for walking back. Without a value it's as fast as ahead |
| `cl_yawspeed`, `cl_pitchspeed` | 140, 150 | How fast the keys turn you, and look up and down, in degrees a second |
| `cl_minpitch`, `cl_maxpitch` | -89, 89 | How far up and down you can look. In Quake it's -70 and 80 |

## The map

`M` shows the level from above, with north up and you as the white arrow in the middle. Press it again, and the map is small in the corner, and once more, and it's gone. The game goes on meanwhile. `cl_map` keeps it: 0 is none, 1 is over the view, and 2 in the corner.

- **It has only what you have seen**, and it keeps that when you die, load a save or start the level again. On the next level it begins anew.
- **The bright part is your own storey**: brown is floor and darker what lies lower, with water, slime and lava in their colours. Doors are orange, as they were when you last saw them. Grey is what you have seen from above or from below.
- **It gives nothing away.** Monsters, items and other players aren't on it, and a secret door looks like any wall.

With several [at one screen](hosting.md#several-at-one-screen), each player has a map of their own, and `M` shows them all.

## The status bar

| Setting | Default | |
|---|---|---|
| `viewsize` | 100 | 110 hides the row with the weapons, and 120 the whole bar. `+` and `-` change it |
| `cl_sbar` | 1 | 1 has the bar below the level, 2 lets the level show through its ground, 0 leaves out the ground, and 3 has names and numbers instead of pictures |
| `scr_sbaralpha` | 0.75 | With `cl_sbar 2` and in most mods, how solid the ground is |
| `scr_sbarscale`, `scr_menuscale`, `scr_conscale` | 0 | How many pixels a texel is wide in the bar, in the menu, and in the console and messages. 0 goes by the size of the window |
| `scr_consize`, `scr_conalpha`, `scr_conspeed` | 0.5, 0.9, 2000 | How much of the window the console takes, how solid it is, and how fast it comes. At 0 it's there at once |

In a deathmatch, whoever has about as many frags as you is listed to the right of the bar. For that the bar moves to the left as far as it has to. A window without room for it has no list, and neither has Hexen II. With `cl_sbar 3`, three of you are above the strip, in a window that's wide enough.

### A mod's own bar and view

Many mods draw the bar themselves, or the whole view, with a program called `csprogs.dat`. `cl_nocsqc 1` goes back to ours, from the next level on.

In a game on another machine, your own `csprogs.dat` runs. If the server counts on another one, yours only draws the bar. With `cl_download_csprogs 1`, or **Run their programs** in the menu, the server's program comes and runs instead. The default is 0, since it's code from somebody you may not know. [qcclient](../../pkg/qcclient/README.md#what-it-cant-do) says what such a program can't do.

## What draws the level

On a Mac the graphics card does, with [metal](../../pkg/metal/README.md). On Linux and Windows it does if you set `vid_renderer gl`, with [gles](../../pkg/gles/README.md). If it can't, [render](../../pkg/render/README.md) does the work on every core of the processor. The two pictures are the same but for a pixel here and there.

The game runs in 72 frames a second. The view goes on between them, as often as the display shows a new picture. While you stand still, only what moves is drawn again, and water, the sky and flickering lights go on 24 times a second.
