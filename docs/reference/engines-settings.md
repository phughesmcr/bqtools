[All pages](../README.md) / Reference

# Settings in five engines

Which settings each of the five engines has, and what each is at the start.

This is a snapshot: FTEQW at commit `f09ac7c`, Quakespasm-Spiked (QSS) at `4c0c55f`, Ironwail at `d5979e2`, DarkPlaces at `d93f9c4` of [Xonotic's copy](https://github.com/xonotic/darkplaces), and bqtools as it is here. The others were read from their sources and not from running them, and [a test](../../apps/bqplay/pages_tests.blood) holds the column of bqtools against the program. The [comparison of the engines](engines.md) says what they can do, and [the commands](engines-commands.md) and [QuakeC](engines-quakec.md) have pages of their own. Many of the descriptions are what the engines say of theirs: see [COPYRIGHT](../../COPYRIGHT).

A value is what the setting is before any config. `-` means that the engine has no such setting, and `""` that it is empty. "As" gives the name in that engine, if it's another. "Not built" is code that FTEQW's usual build leaves out. One name in two engines doesn't always mean quite the same, and the same default doesn't either. DarkPlaces gives Quake's games other values for some, before their configs, and those are here.

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools |
|---|---|---|---|---|---|
| Settings here | 1375 | 301 | 293 | 1426 | 228 |
| In all five | 91 | 91 | 91 | 91 | 91 |

What is said about the settings of FTEQW and DarkPlaces is shortened from their own help. For what bqtools' settings do, see [the picture](../playing/picture.md), [controls](../playing/controls.md), [gamepads](../playing/gamepads.md), [sound](../playing/sound.md) and [the server](../playing/server.md). bqtools also takes many of the other names in this list from a config, and [says nothing about them](../playing/from-other-engines.md).

## The view and the weapon

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `chase_active` | `0` | `0` | `0` | `0` | `0` | Look from behind the player |
| `chase_back` | `48` | `100` | `100` | `48` | `100` | How far behind |
| `chase_overhead` | - | - | - | `0` | - | chase cam looks straight down if this is not zero |
| `chase_pitchangle` | - | - | - | `55` | - | chase cam pitch angle |
| `chase_right` | `0` | `0` | `0` | - | `0` | How far to the right |
| `chase_stevie` | - | - | - | `0` | - | (GOODVSBAD2 only) chase cam view from above |
| `chase_up` | `24` | `16` | `16` | `24` | `16` | How far above |
| `cl_autotrack` | `auto` | - | - | - | - | Specifies the default tracking mode at the start of the map |
| `cl_autotrack_team` | "" | - | - | - | - | Specifies a team name that should be auto-tracked (players on other teams will not be candidates for autotracking) |
| `cl_bob` | `0.02` | `0.02` | `0.02` | `0.02` | `0.02` | Controls how much the camera position should bob up down as the player runs around |
| `cl_bob2` | - | - | - | `0` | - | sideways view bobbing amount |
| `cl_bob2cycle` | - | - | - | `0.6` | - | sideways view bobbing speed |
| `cl_bob2smooth` | - | - | - | `0.05` | - | how fast the view goes back when you stop touching the ground |
| `cl_bob_limit` | - | - | - | `7` | - | limits bobbing to this much distance from view\_ofs |
| `cl_bob_limit_heightcheck` | - | - | - | `0` | - | check ceiling and floor height against cl\_bob\_limit and scale down all view bobbing if could result in camera being in solid |
| `cl_bob_limit_heightcheck_dontcrosswatersurface` | - | - | - | `1` | - | limit cl\_bob\_limit to not crossing liquid surfaces also |
| `cl_bob_velocity_limit` | - | - | - | `400` | - | limits the xyspeed value in the bobbing code |
| `cl_bobcycle` | `0.6` | `0.6` | `0.6` | `0.6` | `0.6` | Seconds for two steps |
| `cl_bobfall` | - | - | - | `0` | - | how much the view swings down when falling (influenced by the speed you hit the ground with) |
| `cl_bobfallcycle` | - | - | - | `3` | - | speed of the bobfall swing |
| `cl_bobfallminspeed` | - | - | - | `200` | - | necessary amount of speed for bob-falling to occur |
| `cl_bobmodel` | `0` | - | - | `1` | - | Controls whether the viewmodel should bob up and down as the player runs around |
| `cl_bobmodel_classic` | - | - | - | `1` | - | classic Quake-style forward gun bobbing |
| `cl_bobmodel_forward` | - | - | - | `0` | - | gun bobbing forward movement amount |
| `cl_bobmodel_side` | `0.15` | - | - | `0.15` | - | gun bobbing sideways sway amount |
| `cl_bobmodel_speed` | `7` | - | - | `7` | - | gun bobbing speed |
| `cl_bobmodel_up` | `0.06` | - | - | `0.06` | - | gun bobbing upward movement amount |
| `cl_bobup` | `0.5` | `0.5` | `0.5` | `0.5` | `0.5` | How much of a step is on the way up |
| `cl_chasecam` | `1` | - | - | - | - |  |
| `cl_crossx` | `0` | - | - | - | - |  |
| `cl_crossy` | `0` | - | - | - | - |  |
| `cl_deathfade` | - | - | - | `0` | - | fade screen to dark red when dead, value represents how fast the fade is (higher is faster) |
| `cl_deathnoviewmodel` | - | - | - | `1` | - | hides gun model when dead |
| `cl_deathscoreboard` | - | - | - | `1` | - | shows scoreboard (+showscores) while dead |
| `cl_followmodel` | - | - | - | `0` | - | enables gun following |
| `cl_followmodel_side_highpass` | - | - | - | `5` | - | gun following sideways highpass in 1/s |
| `cl_followmodel_side_highpass1` | - | - | - | `30` | - | gun following sideways pre-highpass in 1/s |
| `cl_followmodel_side_limit` | - | - | - | `6` | - | gun following sideways limit |
| `cl_followmodel_side_lowpass` | - | - | - | `10` | - | gun following sideways lowpass in 1/s |
| `cl_followmodel_side_speed` | - | - | - | `0.25` | - | gun following sideways speed |
| `cl_followmodel_up_highpass` | - | - | - | `2` | - | gun following upward highpass in 1/s |
| `cl_followmodel_up_highpass1` | - | - | - | `60` | - | gun following upward pre-highpass in 1/s |
| `cl_followmodel_up_limit` | - | - | - | `5` | - | gun following upward limit |
| `cl_followmodel_up_lowpass` | - | - | - | `10` | - | gun following upward lowpass in 1/s |
| `cl_followmodel_up_speed` | - | - | - | `0.5` | - | gun following upward speed |
| `cl_gun_fovscale` | - | `1` | `1` | - | `1` | Keep the weapon's shape with a wide field of view |
| `cl_gun_x` | - | - | `0` | - | `0` | Move the weapon to the side |
| `cl_gun_y` | - | - | `0` | - | `0` | Move the weapon up |
| `cl_gun_z` | - | - | `0` | - | `0` | Move the weapon forward |
| `cl_gunanglex` | `0` | - | - | - | - |  |
| `cl_gunangley` | `0` | - | - | - | - |  |
| `cl_gunanglez` | `0` | - | - | - | - |  |
| `cl_gunx` | `0` | - | - | - | - |  |
| `cl_guny` | `0` | - | - | - | - |  |
| `cl_gunz` | `0` | - | - | - | - |  |
| `cl_hightrack` | `0` | - | - | - | - | Obsolete. If you want hightrack, use '[cl\_]autotrack high' instead |
| `cl_itembobheight` | - | - | - | `0` | - | how much items bob up and down (try 8) |
| `cl_itembobspeed` | - | - | - | `0.5` | - | how frequently items bob up and down |
| `cl_leanmodel` | - | - | - | `0` | - | enables gun leaning |
| `cl_leanmodel_side_highpass` | - | - | - | `3` | - | gun leaning sideways highpass in 1/s |
| `cl_leanmodel_side_highpass1` | - | - | - | `30` | - | gun leaning sideways pre-highpass in 1/s |
| `cl_leanmodel_side_limit` | - | - | - | `35` | - | gun leaning sideways limit |
| `cl_leanmodel_side_lowpass` | - | - | - | `20` | - | gun leaning sideways lowpass in 1/s |
| `cl_leanmodel_side_speed` | - | - | - | `0.7` | - | gun leaning sideways speed |
| `cl_leanmodel_up_highpass` | - | - | - | `15` | - | gun leaning upward highpass in 1/s |
| `cl_leanmodel_up_highpass1` | - | - | - | `5` | - | gun leaning upward pre-highpass in 1/s |
| `cl_leanmodel_up_limit` | - | - | - | `50` | - | gun leaning upward limit |
| `cl_leanmodel_up_lowpass` | - | - | - | `20` | - | gun leaning upward lowpass in 1/s |
| `cl_leanmodel_up_speed` | - | - | - | `0.65` | - | gun leaning upward speed |
| `cl_maxpitch` | - | `90` | `90` | - | `89` | How far down you can look |
| `cl_minpitch` | - | `-90` | `-90` | - | `-89` | How far up you can look |
| `cl_rollalpha` | `20` | - | - | - | - | Controls the speed at which the view rolls according to sideways movement |
| `cl_rollangle` | `2.0` | `2.0` | `2.0` | `2.0` | `2` | Controls the maximum view should tilt while strafing |
| `cl_rollspeed` | `200` | `200` | `200` | `200` | `200` | Controls the speed required to reach cl\_rollangle's tilt |
| `crosshair` | `1` | `0` | `0` | `0` | `1` | Show a crosshair, or which |
| `crosshair_color_alpha` | - | - | - | `1` | - | how opaque the crosshair should be |
| `crosshair_color_blue` | - | - | - | `0` | - | customizable crosshair color |
| `crosshair_color_green` | - | - | - | `0` | - | customizable crosshair color |
| `crosshair_color_red` | - | - | - | `1` | - | customizable crosshair color |
| `crosshair_size` | - | - | - | `1` | - | adjusts size of the crosshair on the screen |
| `crosshairalpha` | `1` | - | - | - | `1` | How solid the crosshair is |
| `crosshaircolor` | `255 255 255` | - | - | - | `0xffffff` | The crosshair's colour |
| `crosshaircorrect` | `0` | - | - | - | - | Moves the crosshair around to represent the impact point of a weapon positioned below the actual view position |
| `crosshairimage` | "" | - | - | - | - | Enables the use of an external/custom crosshair image |
| `crosshairsize` | `8` | - | - | - | `8` | The crosshair's size |
| `fov` | `90` | `90` | `90` | `90` | `90` | field of vision, 1-170 degrees, standard fov is 90, nquake defaults to 108 |
| `fov_adapt` | - | `1` | `1` | - | `1` | Widen the field of view on a wide screen |
| `gl_cshiftpercent` | `100` | `100` | `100` | - | `100` | How strong all the tints of the view are |
| `gl_cshiftpercent_bonus` | - | `100` | `100` | - | `100` | How strong the tint of a pickup is |
| `gl_cshiftpercent_contents` | - | `100` | `100` | - | `100` | How strong the tint of liquids is |
| `gl_cshiftpercent_damage` | - | `100` | `100` | - | `100` | How strong the tint of damage is |
| `gl_cshiftpercent_powerup` | - | `100` | `100` | - | `100` | How strong the tint of a powerup is |
| `gl_polyblend` | `1` | `1` | `1` | `1` | `1` | Controls whether temporary whole-screen colour changes should be honoured or not |
| `gl_polyblend_edgesize` | `128` | - | - | - | - | This constrains colour shifts to the edge of the screen, with the value specifying the size of those borders |
| `r_drawviewmodel` | `1` | `1` | `1` | `1` | `1` | Show the weapon |
| `r_drawviewmodelinvis` | `0` | - | - | - | - |  |
| `r_viewmodel_fov` | "" | - | - | - | `90` | field of vision, 1-170 degrees, standard fov is 90, nquake defaults to 108 |
| `r_viewmodel_quake` | `0` | `0` | `0` | `0` | `0` | Hold the weapon higher over a whole status bar, as Quake did |
| `scr_fov_mode` | `4` | - | - | - | - | Controls what the fov cvar actually controls |
| `scr_ofsx` | - | `0` | `0` | - | `0` | Move the eyes forward |
| `scr_ofsy` | - | `0` | `0` | - | `0` | Move the eyes to the side |
| `scr_ofsz` | - | `0` | `0` | - | `0` | Move the eyes up |
| `v_bonusflash` | `1` | - | - | - | - | Controls the strength of temporary screen flashes when picking up items (gl\_polyblend must be enabled) |
| `v_brightness` | - | - | - | `0` | - | brightness of black, useful for monitors that are too dark |
| `v_centermove` | `0.15` | `0.15` | `0.15` | `0.15` | - | How long to walk before the view goes level |
| `v_centerspeed` | `500` | `500` | `500` | `500` | - | How fast the view goes level |
| `v_color_black_b` | - | - | - | `0` | - | desired color of black |
| `v_color_black_g` | - | - | - | `0` | - | desired color of black |
| `v_color_black_r` | - | - | - | `0` | - | desired color of black |
| `v_color_enable` | - | - | - | `0` | - | enables black-grey-white color correction curve controls |
| `v_color_grey_b` | - | - | - | `0.5` | - | desired color of grey |
| `v_color_grey_g` | - | - | - | `0.5` | - | desired color of grey |
| `v_color_grey_r` | - | - | - | `0.5` | - | desired color of grey |
| `v_color_white_b` | - | - | - | `1` | - | desired color of white |
| `v_color_white_g` | - | - | - | `1` | - | desired color of white |
| `v_color_white_r` | - | - | - | `1` | - | desired color of white |
| `v_contentblend` | `1` | - | - | - | - | Controls the strength of underwater colour tints (gl\_polyblend must be enabled) |
| `v_contrast` | - | - | - | `1` | - | brightness of white (values above 1 give a brighter image with increased color saturation, unlike v\_gamma) |
| `v_contrastboost` | `1.0` | - | - | `1` | - | Amplifies contrast in dark areas |
| `v_cshift_empty` | `130 80 50 0` | - | - | - | - | The colour tint to use when in the open air (additionally scaled by v\_contentblend |
| `v_cshift_lava` | `255 80 0 150` | - | - | - | - | The colour tint to use when burried in lava (ouchie!) (additionally scaled by v\_contentblend |
| `v_cshift_slime` | `0 25 5 150` | - | - | - | - | The colour tint to use when submerged in slime (additionally scaled by v\_contentblend |
| `v_cshift_water` | `130 80 50 128` | - | - | - | - | The colour tint to use when underwater (additionally scaled by v\_contentblend |
| `v_damagecshift` | `1` | - | - | - | - | Controls the strength of damage-taken colour tints (gl\_polyblend must be enabled) |
| `v_deathtilt` | `1` | - | - | `1` | - | Specifies whether to tilt the view when dead |
| `v_deathtiltangle` | - | - | - | `80` | - | what roll angle to use when tilting the view while dead |
| `v_depthsortentities` | `0` | - | - | - | - | Reorder entities for transparency such that the furthest entities are drawn first, allowing nearer transparent entities to |
| `v_flipped` | - | - | - | `0` | - | mirror the screen (poor man's left handed mode) |
| `v_gamma` | - | - | - | `1` | - | inverse gamma correction value, a brightness effect that does not affect white or black, and tends to make the image grey and dull |
| `v_gammainverted` | `0` | - | - | - | - | Boolean that controls whether the gamma should be inverted (like quake) or not |
| `v_glslgamma_2d` | - | - | - | `1` | - | applies GLSL gamma to 2d pictures (HUD, fonts) |
| `v_glslgamma_video` | - | - | - | `1` | - | applies GLSL gamma to played video, could be a fraction, requires r\_glslgamma\_2d 1 |
| `v_gunkick` | `0` | `1` | `2` | - | `2` | Controls the strength of view angle changes when firing weapons |
| `v_gunkick_q2` | `1` | - | - | - | - | Controls the strength of view angle changes when firing weapons (in Quake2) |
| `v_idlescale` | `0` | `0` | `0` | `0` | `0` | Enable swishing of the view (whether idle or otherwise) |
| `v_ipitch_cycle` | `1` | `1` | `1` | `1` | - | How fast the view nods with `v_idlescale` |
| `v_ipitch_level` | `0.3` | `0.3` | `0.3` | `0.3` | - | How far the view nods with `v_idlescale` |
| `v_iroll_cycle` | `0.5` | `0.5` | `0.5` | `0.5` | - | How fast the view tilts with `v_idlescale` |
| `v_iroll_level` | `0.1` | `0.1` | `0.1` | `0.1` | - | How far the view tilts with `v_idlescale` |
| `v_isometric` | - | - | - | `0` | - | changes view to isometric (non-perspective) |
| `v_isometric_flipcullface` | - | - | - | `0` | - | flips the backface culling |
| `v_isometric_locked_orientation` | - | - | - | `1` | - | camera rotation is fixed |
| `v_isometric_relx` | - | - | - | `0` | - | camera position\*forward |
| `v_isometric_rely` | - | - | - | `0` | - | camera position\*left |
| `v_isometric_relz` | - | - | - | `0` | - | camera position\*up |
| `v_isometric_rot_pitch` | - | - | - | `60` | - | camera rotation |
| `v_isometric_rot_roll` | - | - | - | `0` | - | camera rotation |
| `v_isometric_rot_yaw` | - | - | - | `135` | - | camera rotation |
| `v_isometric_tx` | - | - | - | `0` | - | camera position (player-relative) |
| `v_isometric_ty` | - | - | - | `0` | - | camera position (player-relative) |
| `v_isometric_tz` | - | - | - | `0` | - | camera position (player-relative) |
| `v_isometric_usevieworiginculling` | - | - | - | `0` | - | check visibility to the player location (can look pretty weird) |
| `v_isometric_verticalfov` | - | - | - | `512` | - | vertical field of view in game units (horizontal is computed using aspect ratio based on this) |
| `v_isometric_xx` | - | - | - | `1` | - | camera matrix |
| `v_isometric_xy` | - | - | - | `0` | - | camera matrix |
| `v_isometric_xz` | - | - | - | `0` | - | camera matrix |
| `v_isometric_yx` | - | - | - | `0` | - | camera matrix |
| `v_isometric_yy` | - | - | - | `1` | - | camera matrix |
| `v_isometric_yz` | - | - | - | `0` | - | camera matrix |
| `v_isometric_zx` | - | - | - | `0` | - | camera matrix |
| `v_isometric_zy` | - | - | - | `0` | - | camera matrix |
| `v_isometric_zz` | - | - | - | `1` | - | camera matrix |
| `v_iyaw_cycle` | `2` | `2` | `2` | `2` | - | How fast the view turns with `v_idlescale` |
| `v_iyaw_level` | `0.3` | `0.3` | `0.3` | `0.3` | - | How far the view turns with `v_idlescale` |
| `v_kickpitch` | `0.6` | `0.6` | `0.6` | `0.6` | `0.6` | This controls part of the strength of viewangle changes from taking damage |
| `v_kickroll` | `0.6` | `0.6` | `0.6` | `0.6` | `0.6` | This controls part of the strength of viewangle changes from taking damage |
| `v_kicktime` | `0.5` | `0.5` | `0.5` | `0.5` | `0.5` | This controls how long viewangle changes from taking damage will last |
| `v_pentcshift` | `1` | - | - | - | - | Controls the strength of pentagram-of-protection colour tints (gl\_polyblend must be enabled) |
| `v_powerupshell` | `0` | - | - | - | - |  |
| `v_psycho` | - | - | - | `0` | - | easter egg - R.I.P |
| `v_quadcshift` | `1` | - | - | - | - | Controls the strength of quad-damage colour tints (gl\_polyblend must be enabled) |
| `v_ringcshift` | `1` | - | - | - | - | Controls the strength of ring-of-invisibility colour tints (gl\_polyblend must be enabled) |
| `v_suitcshift` | `1` | - | - | - | - | Controls the strength of envirosuit colour tints (gl\_polyblend must be enabled) |
| `v_viewheight` | `0` | - | - | - | - |  |
| `v_yshearing` | - | - | - | `0` | - | be all out of gum (set this to the maximum angle to allow Y shearing for - try values like 75) |
| `viewsize` | `100` | `100` | `100` | `100` | `100` | The size of the view, and what the status bar leaves out |
| `zoom_fov` | - | - | `30` | - | `30` | The field of view of `+zoom` |
| `zoom_speed` | - | - | `8` | - | - | How fast the view zooms |

## The console, menu and status bar

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `cl_clock` | `0` | - | - | - | - |  |
| `cl_clock_x` | `0` | - | - | - | - |  |
| `cl_clock_y` | `-1` | - | - | - | - |  |
| `cl_cursor` | "" | - | - | - | - |  |
| `cl_cursor_bias_x` | `0.0` | - | - | - | - |  |
| `cl_cursor_bias_y` | `0.0` | - | - | - | - |  |
| `cl_cursor_scale` | `1.0` | - | - | - | - |  |
| `cl_hudswap` | `0` | - | - | - | - |  |
| `cl_map` | - | - | - | - | `0` | The level from above: 1 over the view, 2 in its corner |
| `cl_sbar` | `0` | - | - | - | `1` | The kind of status bar |
| `cl_sbaralpha` | `0.75` | `0.75` as `scr_sbaralpha` | `0.75` as `scr_sbaralpha` | `0.4` as `sbar_alpha_bg` | `0.75` as `scr_sbaralpha` | How solid the status bar is |
| `cl_showblur` | - | - | - | `0` | - | shows the current alpha level of motionblur |
| `cl_showdate` | - | - | - | `0` | - | shows current date (useful on screenshots) |
| `cl_showdate_format` | - | - | - | `%Y-%m-%d` | - | format string for date |
| `cl_showfps` | - | - | - | `0` | - | shows your rendered fps (frames per second) |
| `cl_showsound` | - | - | - | `0` | - | shows number of active sound sources, sound latency, and other statistics |
| `cl_showspeed` | - | - | - | `0` | - | shows your current speed (qu per second); number selects unit |
| `cl_showspeed_factor` | - | - | - | `2.54` | - | multiplier of the centimeter for cl\_showspeed |
| `cl_showtime` | - | - | - | `0` | - | shows current time of day (useful on screenshots) |
| `cl_showtime_format` | - | - | - | `%H:%M:%S` | - | format string for time of day |
| `cl_showtopspeed` | - | - | - | `0` | - | shows your top speed (kept on screen for max 3 seconds); value -1 takes over the unit from cl\_showspeed, otherwise it's an |
| `cl_worldbasename` | - | - | - | "" | - | name of current worldmodel without maps/ prefix or extension |
| `cl_worldmessage` | - | - | - | "" | - | title of current level |
| `cl_worldname` | - | - | - | "" | - | name of current worldmodel |
| `cl_worldnamenoextension` | - | - | - | "" | - | name of current worldmodel without extension |
| `com_highlightcolor` | set by the build | - | - | - | - | ANSI colour to be used for highlighted text, used when com\_parseutf8 is active |
| `con_centernotify` | `0` | - | - | - | - |  |
| `con_chat` | - | - | - | `0` | - | how many chat lines to show in a dedicated chat area |
| `con_chatpos` | - | - | - | `0` | - | where to put chat (negative |
| `con_chatrect` | - | - | - | `0` | - | use con\_chatrect\_x and \_y to position con\_notify and con\_chat freely instead of con\_chatpos |
| `con_chatrect_x` | - | - | - | "" | - | where to put chat, relative x coordinate of left edge on screen (use con\_chatwidth for width) |
| `con_chatrect_y` | - | - | - | "" | - | where to put chat, relative y coordinate of top edge on screen (use con\_chat for line count) |
| `con_chatsize` | - | - | - | `8` | - | chat text size in virtual 2D pixels (if con\_chat is enabled) |
| `con_chatsound` | - | - | - | `1` | - | enables chat sound to play on message |
| `con_chatsound_file` | - | - | - | `sound/misc/talk.wav` | - | The sound to play for chat messages |
| `con_chatsound_team_file` | - | - | - | `sound/misc/talk2.wav` | - | The sound to play for team chat messages |
| `con_chatsound_team_mask` | - | - | - | `40` | - | Magic ASCII code that denotes a team chat message |
| `con_chattime` | - | - | - | `30` | - | how long chat lines last, in seconds |
| `con_chatwidth` | - | - | - | `1.0` | - | relative chat window width |
| `con_closeontoggleconsole` | - | - | - | `1` | - | allows toggleconsole binds to close the console as well; when set to 2, this even works when not at the start of the line in |
| `con_completion_exec` | - | - | - | `*.cfg` | - | completion pattern for the exec command |
| `con_completion_playdemo` | - | - | - | `*.dem` | - | completion pattern for the playdemo command |
| `con_completion_timedemo` | - | - | - | `*.dem` | - | completion pattern for the timedemo command |
| `con_displaypossibilities` | `1` | - | - | - | - |  |
| `con_echochat` | `0` | - | - | - | - |  |
| `con_logcenterprint` | `1` | `1` | `1` | - | - | Specifies whether to print centerprints on the console |
| `con_maxcols` | - | - | `0` | - | - | The most letters in a line of the console |
| `con_maxlines` | `1024` | - | - | - | - |  |
| `con_nickcompletion` | - | - | - | `1` | - | tab-complete nicks in console and message input |
| `con_nickcompletion_flags` | - | - | - | `11` | - | Bitfield: 0: add nothing after completion |
| `con_notify` | - | - | - | `4` | - | how many notify lines to show |
| `con_notify_w` | `1` | - | - | - | - |  |
| `con_notify_x` | `0` | - | - | - | - |  |
| `con_notify_y` | `0` | - | - | - | - |  |
| `con_notifyalign` | - | - | - | "" | - | how to align notify lines |
| `con_notifycenter` | - | - | `0` | - | - | Messages in the middle of the screen |
| `con_notifyfade` | - | - | `0` | - | - | Messages fade out |
| `con_notifyfadetime` | - | - | `0.5` | - | - | Seconds to fade a message out |
| `con_notifylines` | `4` | - | - | - | - |  |
| `con_notifysize` | - | - | - | `8` | - | notify text size in virtual 2D pixels |
| `con_notifytime` | `3` | `3` | `3` | `3` | `3` | Seconds that messages stay at the top |
| `con_notifytime_chat` | `8` | - | - | - | - |  |
| `con_numnotifylines_chat` | `8` | - | - | - | - |  |
| `con_ocranaleds` | `2` | - | - | - | - |  |
| `con_savehistory` | `1` | - | - | - | - | Write/update conhistory.txt |
| `con_separatechat` | `0` | - | - | - | - |  |
| `con_showcompletion` | `1` | - | - | - | - |  |
| `con_stayhidden` | `1` | - | - | - | - | 0: allow console to pounce on the user 1 |
| `con_textfont` | "" | - | - | - | - | Specifies the font file to use |
| `con_textsize` | `8` | - | - | `8` | - | Resize the console text to be a different height, scaled separately from the hud |
| `con_timeformat` | `(%H:%M:%S)` | - | - | - | - |  |
| `con_timestamps` | `0` | - | - | - | - |  |
| `con_window` | `0` | - | - | - | - | States whether the console should be a floating window as in source engine games, or a top-of-the-screen-only thing |
| `condump_stripcolors` | - | - | - | `0` | - | strip color codes from console dumps |
| `gl_conback` | "" | - | - | - | - | Specifies which conback shader/image to use |
| `hud_miniscores_show` | `1` | - | - | - | - |  |
| `hud_tracking_show` | `1` | - | - | - | - |  |
| `hudstyle` | - | - | `2` | - | - | Which status bar |
| `lang` | set by the build | - | - | - | "" | This cvar contains the language\_dialect code of your language, used to find localisation strings |
| `language` | - | - | `auto` | - | - | The language of texts |
| `log_dest_udp` | - | - | - | "" | - | UDP address to log messages to (in QW rcon compatible format); multiple destinations can be separated by spaces; DO NOT |
| `log_developer` | `0` | - | - | - | - | Enables logging of console prints when set to 1 |
| `log_dir` | "" | - | - | - | - |  |
| `log_dosformat` | `1` | - | - | - | - |  |
| `log_enable` | `0` | - | - | - | - |  |
| `log_enable_players` | `0` | - | - | - | - |  |
| `log_enable_rcon` | `1` | - | - | - | - |  |
| `log_file` | - | - | - | "" | - | filename to log messages to |
| `log_file_stripcolors` | - | - | - | `0` | - | strip color codes from log messages |
| `log_name` | `qconsole` | - | - | - | - |  |
| `log_name_players` | `players` | - | - | - | - |  |
| `log_name_rcon` | `rcon` | - | - | - | - |  |
| `log_readable` | `7` | - | - | - | - | Bitfield describing what to convert/strip |
| `log_rotate_files` | `0` | - | - | - | - |  |
| `log_rotate_size` | `131072` | - | - | - | - |  |
| `log_timestamps` | `1` | - | - | - | - |  |
| `m_preset_chosen` | `0` | - | - | - | - |  |
| `menu_options_colorcontrol_correctionvalue` | - | - | - | `0.5` | - | intensity value that matches up to white/black dither pattern, should be 0.5 for linear color |
| `menu_progs` | - | - | - | `menu.dat` | - | name of quakec menu.dat file |
| `sb_alpha` | `0.7` | - | - | - | - |  |
| `sb_filtertext` | "" | - | - | - | - |  |
| `sb_hidedead` | `1` | - | - | - | - |  |
| `sb_hideempty` | `0` | - | - | - | - |  |
| `sb_hidefull` | `0` | - | - | - | - |  |
| `sb_hidenetquake` | `0` | - | - | - | - |  |
| `sb_hidenotempty` | `0` | - | - | - | - |  |
| `sb_hideproxies` | `1` | - | - | - | - |  |
| `sb_hidequakeworld` | `0` | - | - | - | - |  |
| `sb_showaddress` | `0` | - | - | - | - |  |
| `sb_showfraglimit` | `0` | - | - | - | - |  |
| `sb_showgamedir` | `0` | - | - | - | - |  |
| `sb_showmap` | `0` | - | - | - | - |  |
| `sb_showping` | `0` | - | - | - | - |  |
| `sb_showplayers` | `1` | - | - | - | - |  |
| `sb_showtimelimit` | `0` | - | - | - | - |  |
| `sb_sortcolumn` | `0` | - | - | - | - |  |
| `sbar_alpha_fg` | - | - | - | `1` | - | opacity value of the statusbar weapon/item icons and numbers |
| `sbar_flagstatus_pos` | - | - | - | `115` | - | pixel position of the Nexuiz flag status icons, from the bottom |
| `sbar_flagstatus_right` | - | - | - | `0` | - | moves Nexuiz flag status icons to the right |
| `sbar_gametime` | - | - | - | `1` | - | shows an overlay for the time left in the current match/level (or current game time if there is no timelimit set) |
| `sbar_hudselector` | - | - | - | `0` | - | selects which of the builtin hud layouts to use (meaning is somewhat dependent on gamemode, so nexuiz has a very different set |
| `sbar_info_pos` | - | - | - | `0` | - | pixel position of the info strings (such as showfps), from the bottom |
| `sbar_miniscoreboard_size` | - | - | - | `-1` | - | sets the size of the mini deathmatch overlay in items, or disables it when set to 0, or sets it to a sane default when set to -1 |
| `sbar_scorerank` | - | - | - | `1` | - | shows an overlay for your score (or team score) and rank in the scoreboard |
| `scr_allowsnap` | `0` | - | - | - | - | Whether to allow server-requested screenshot requests to check for gpu driver hacks |
| `scr_autoid` | `1` | - | - | - | - | Display nametags above all players while spectating |
| `scr_autoid_armor` | `1` | - | - | - | - | Display armour as part of nametags (when known) |
| `scr_autoid_enemycolour` | set by the build | - | - | - | - | The colour for the text on the nametags of non-team members |
| `scr_autoid_health` | `1` | - | - | - | - | Display health as part of nametags (when known) |
| `scr_autoid_team` | `0` | - | - | - | - | Display nametags above team members |
| `scr_autoid_teamcolour` | set by the build | - | - | - | - | The colour for the text on the nametags of team members |
| `scr_autoid_weapon` | `1` | - | - | - | - | Display the player's best weapon as part of their nametag (when known) |
| `scr_autoid_weapon_mask` | `126` | - | - | - | - | Mask of bits for weapon icons to actually show |
| `scr_centerprintbg` | - | - | `2` | - | - | What's behind messages in the middle |
| `scr_centerprinttext` | "" | - | - | - | - |  |
| `scr_centersbar` | `2` | - | - | - | - |  |
| `scr_centertime` | `2` | `2` | `2` | `2` | `2` | Centerprint messages will be displayed for this long before disappearing |
| `scr_clock` | - | `0` | `0` | - | `0` | Show a clock |
| `scr_conalpha` | `0.7` | `0.5` | `0.5` | `0.9` | `0.9` | How opaque the console should be when there's still stuff going on behind |
| `scr_conalpha2factor` | - | - | - | `0` | - | opacity of console background gfx/conback2 relative to scr\_conalpha; when 0, gfx/conback2 is not drawn |
| `scr_conalpha3factor` | - | - | - | `0` | - | opacity of console background gfx/conback3 relative to scr\_conalpha; when 0, gfx/conback3 is not drawn |
| `scr_conalphafactor` | - | - | - | `1` | - | opacity of console background gfx/conback relative to scr\_conalpha; when 0, gfx/conback is not drawn |
| `scr_conbrightness` | - | - | `1.0` | `1` | - | How bright the picture behind the console is |
| `scr_conforcewhiledisconnected` | - | - | - | `1` | - | 1 forces fullscreen console while disconnected, 2 also forces it when the listen server has started but the client is still |
| `scr_conheight` | - | - | - | `0.5` | - | fraction of screen height occupied by console (reduced as necessary for visibility of loading progress and infobar) |
| `scr_conscroll2_x` | - | - | - | `0` | - | scroll speed of gfx/conback2 in x direction |
| `scr_conscroll2_y` | - | - | - | `0` | - | scroll speed of gfx/conback2 in y direction |
| `scr_conscroll3_x` | - | - | - | `0` | - | scroll speed of gfx/conback3 in x direction |
| `scr_conscroll3_y` | - | - | - | `0` | - | scroll speed of gfx/conback3 in y direction |
| `scr_conscroll_x` | - | - | - | `0` | - | scroll speed of gfx/conback in x direction |
| `scr_conscroll_y` | - | - | - | `0` | - | scroll speed of gfx/conback in y direction |
| `scr_consize` | `0.5` | - | - | - | `0.5` | Proportion of the screen to be covered by the console when its focused |
| `scr_conspeed` | `2000` | `500` | `2000` | - | `2000` | How fast the console careers onto the screen |
| `scr_conwidth` | - | `0` | `0` | - | - | The width of the console |
| `scr_crosshairscale` | - | `1` | `1` | - | `1` | The crosshair's size |
| `scr_demobar_timeout` | - | - | `1` | - | - | Seconds that a demo's progress bar stays |
| `scr_diskicontimeout` | `0.3` | - | - | - | - |  |
| `scr_infobar_height` | - | - | - | `8` | - | the height of the infobar items |
| `scr_infoscale` | - | - | `2.0` | - | - | The size of the clock and other numbers |
| `scr_loadingrefresh` | `0` | - | - | - | - | Force redrawing of the loading screen, in order to display EVERY resource that is loaded |
| `scr_loadingscreen_aspect` | `0` | - | - | - | - | Controls the aspect of levelshot images |
| `scr_loadingscreen_background` | - | - | - | `0` | - | show the last visible background during loading screen (costs one screenful of video memory) |
| `scr_loadingscreen_barcolor` | - | - | - | `0 0 1` | - | rgb color of loadingscreen progress bar |
| `scr_loadingscreen_barheight` | - | - | - | `8` | - | the height of the loadingscreen progress bar |
| `scr_loadingscreen_count` | - | - | - | `1` | - | number of loading screen files to use randomly (named loading.tga, loading2.tga, loading3.tga, ...) |
| `scr_loadingscreen_firstforstartup` | - | - | - | `0` | - | remove loading.tga from random scr\_loadingscreen\_count selection and only display it on client startup, 0 = normal, 1 = |
| `scr_loadingscreen_maxfps` | - | - | - | `20` | - | maximum FPS for loading screen so it will not update very often (this reduces loading time with lots of models) |
| `scr_loadingscreen_picture` | `gfx/loading` | - | - | `gfx/loading` | - | picture shown during loading |
| `scr_loadingscreen_scale` | `1` | - | - | `1` | - | scale factor of the background |
| `scr_loadingscreen_scale_base` | - | - | - | `0` | - | 0 = console pixels, 1 = video pixels |
| `scr_loadingscreen_scale_limit` | `2` | - | - | `0` | - | 0 = no limit, 1 = until first edge hits screen edge, 2 = until last edge hits screen edge, 3 = until width hits screen width, |
| `scr_menubgalpha` | - | - | `0.7` | - | - | How dark it is behind the menu |
| `scr_menubgstyle` | - | - | `-1` | - | - | How the background of the menu looks |
| `scr_menuforcewhiledisconnected` | - | - | - | `0` | - | forces menu while disconnected |
| `scr_menuscale` | - | `1` | `1` | - | `0` | The menu's size |
| `scr_neticontimeout` | `0.3` | - | - | - | - |  |
| `scr_pixelaspect` | - | - | `1` | - | - | How wide a pixel of the bar and menus is, such as 5:6 |
| `scr_printspeed` | `16` | `8` | `8` | `0` | - | How rapidly each character is displayed during outro messages |
| `scr_refresh` | - | - | - | `1` | - | allows you to completely shut off rendering for benchmarking purposes |
| `scr_sbarscale` | - | `1` | `1` | `1` | `0` | The status bar's size |
| `scr_scoreboard_afk` | `1` | - | - | - | - | Show 'afk' in the packetloss column when they're afk |
| `scr_scoreboard_backgroundalpha` | `0.5` | - | - | - | - | Further multiplier for the background alphas |
| `scr_scoreboard_drawtitle` | `1` | - | - | - | - | Wastes screen space when looking at the scoreboard |
| `scr_scoreboard_fillalpha` | `0.7` | - | - | - | - | Transparency amount for newstyle scoreboard |
| `scr_scoreboard_forcecolors` | `0` | - | - | - | - | Makes the scoreboard colours obey enemycolor/teamcolor rules |
| `scr_scoreboard_newstyle` | `1` | - | - | - | - | Display team colours and stuff in a style popularised by Electro |
| `scr_scoreboard_ping_status` | `25 50 100 150` | - | - | - | - | Threshholds required to switch ping display from green to white, yellow, megenta and red |
| `scr_scoreboard_showflags` | `2` | - | - | - | - | Display flag caps+touches on the scoreboard, where our fragfile.dat supports them |
| `scr_scoreboard_showfrags` | `0` | - | - | - | - | Display kills+deaths+teamkills, as determined by fragfile.dat-based conprint parsing |
| `scr_scoreboard_showhealth` | `3` | - | - | - | - | Display health information when playing mvd/qtv streams |
| `scr_scoreboard_showlocation` | `1` | - | - | - | - | Display player location names when playing mvd/qtv streams, if available |
| `scr_scoreboard_showruleset` | `1` | - | - | - | - |  |
| `scr_scoreboard_showweapon` | `1` | - | - | - | - | Display weapon information when playing mvd/qtv streams |
| `scr_scoreboard_teamscores` | `1` | - | - | - | - | Makes +showscores act as +showteamscores |
| `scr_scoreboard_teamsort` | `0` | - | - | - | - | On the scoreboard, sort players by their team BEFORE their personal score |
| `scr_scoreboard_titleseperator` | `1` | - | - | - | - |  |
| `scr_screenshot_alpha` | - | - | - | `0` | - | try to write an alpha channel to screenshots (debugging feature) |
| `scr_screenshot_gammaboost` | - | - | - | `1` | - | gamma correction on saved screenshots and videos, 1.0 saves unmodified images |
| `scr_screenshot_jpeg` | - | - | - | `1` | - | save jpeg instead of targa or PNG |
| `scr_screenshot_jpeg_quality` | - | - | - | `0.9` | - | image quality of saved jpeg |
| `scr_screenshot_name` | - | - | - | `dp` | - | prefix name for saved screenshots (changes based on -game commandline, as well as which game mode is running; the date is |
| `scr_screenshot_name_in_mapdir` | - | - | - | `0` | - | if set to 1, screenshots are placed in a subdirectory named like the map they are from |
| `scr_screenshot_png` | - | - | - | `0` | - | save png instead of targa |
| `scr_screenshot_timestamp` | - | - | - | `1` | - | use a timestamp based number of the type YYYYMMDDHHMMSSsss instead of sequential numbering |
| `scr_showdisk` | `0` | - | - | - | - |  |
| `scr_showdisk_x` | `-24` | - | - | - | - |  |
| `scr_showdisk_y` | `0` | - | - | - | - |  |
| `scr_showfps` | - | `0` | `0` | - | `0` | Show frames a second |
| `scr_showloading` | `1` | - | - | - | - |  |
| `scr_showobituaries` | `0` | - | - | - | - |  |
| `scr_showspeed` | - | - | `0` | - | `0` | Show the player's speed |
| `scr_showspeed_ofs` | - | - | `0` | - | - | Moves the speed meter up or down |
| `scr_sshot_compression` | `75` | - | - | - | - | Requsted compression ratio as a percentage |
| `scr_sshot_prefix` | `screenshots/fte-` | - | - | - | - |  |
| `scr_sshot_type` | `png` | - | - | - | - | This specifies the default extension(and thus file format) for screenshots |
| `scr_stipple` | - | - | - | `0` | - | interlacing-like stippling of the display |
| `scr_turtlefps` | `10` | - | - | - | - |  |
| `scr_usekfont` | `0` | `0` | `0` | - | - | Exists for compat with the quake rerelease, changing the behaviour of QC's sprint/bprint/centerprint builtins |
| `show_fps` | `0` | - | - | - | - | Displays the current framerate on-screen |
| `show_fps_x` | `-1` | - | - | - | - |  |
| `show_fps_y` | `-1` | - | - | - | - |  |
| `show_speed` | `0` | - | - | - | - |  |
| `show_speed_x` | `-1` | - | - | - | - |  |
| `show_speed_y` | `-9` | - | - | - | - |  |
| `showdrop` | `0` | - | - | - | - |  |
| `showpause` | `1` | `1` | `1` | `1` | - | Show the word Paused |
| `showturtle` | `0` | `0` | `0` | `0` | - | Enables a low-framerate indicator |
| `ui_live_preview` | - | - | `1` | - | - | Show the game while a setting of the picture changes |
| `ui_mouse` | - | - | `1` | - | - | Use the mouse in menus |
| `ui_mouse_sound` | - | - | `0` | - | - | Sound as the mouse moves over a menu |
| `ui_search_timeout` | - | - | `1` | - | - | Seconds until a typed search starts afresh |
| `ui_sound_throttle` | - | - | `0.1` | - | - | Seconds between two such sounds |
| `vid_conautoscale` | `2` | `1` as `scr_conscale` | `1` as `scr_conscale` | - | `0` as `scr_conscale` | The console's size |
| `vid_conheight` | `0` | - | - | `480` | - | Specifies the virtual height of the screen |
| `vid_conwidth` | `0` | - | - | `640` | - | Specifies the virtual width of the screen |
| `vid_conwidthauto` | - | - | - | `1` | - | automatically update vid\_conwidth to match aspect ratio |

## Keys, mouse and gamepad

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `cfg_unbindall` | - | `1` | `1` | - | - | Start a kept config with `unbindall` |
| `cl_anglespeedkey` | `1.5` | `1.5` | `1.5` | `1.5` | - | How much faster keys turn you as you run |
| `cl_backspeed` | "" | `200` | `200` | `400` | "" | Speed backward |
| `cl_fastaccel` | `1` | - | - | - | - | Begin moving at full speed instantly, instead of waiting a frame or so |
| `cl_forwardspeed` | `400` | `200` | `200` | `400` | `400` | Speed forward |
| `cl_iDrive` | `1` | - | - | - | - | Effectively releases movement keys when the opposing key is pressed |
| `cl_instantrotate` | `1` | - | - | - | - |  |
| `cl_movespeedkey` | `2.0` | `2.0` | `2.0` | `2.0` | `2` | How much faster you go as you run |
| `cl_pitchspeed` | `150` | `150` | `150` | `150` | `150` | How fast keys look up and down |
| `cl_prydoncursor` | "" | - | - | `0` | - | enables a mouse pointer which is able to click on entities in the world, useful for point and click mods, see |
| `cl_prydoncursor_notrace` | - | - | - | `0` | - | disables traceline used in prydon cursor reporting to the game, saving some cpu time |
| `cl_queueimpulses` | `0` | - | - | - | - | Queues unsent impulses instead of replacing them |
| `cl_run` | `0` | `0` as `cl_alwaysrun` | `1` as `cl_alwaysrun` | - | `1` | Run without holding a key |
| `cl_sidespeed` | `400` | `350` | `350` | `350` | `400` | Speed to the side |
| `cl_smartjump` | `1` | - | - | - | - | Makes the jump button act as +moveup when in water |
| `cl_upspeed` | `400` | `200` | `200` | `400` | `400` | Speed up and down in water |
| `cl_weaponforgetorder` | `0` | - | - | - | - | The 'weapon' command will lock in its weapon choice, instead of choosing a different weapon between select+fire |
| `cl_weaponhide` | `0` | - | - | - | - | HACK: Attempt to switch weapon to another in order to cheat your killer out of any possible weapon upgrades |
| `cl_weaponhide_preference` | `2 1` | - | - | - | - | The weapon you would like to try to switch to when cl\_weaponhide is active |
| `cl_weaponpreselect` | `0` | - | - | - | - | HACK: Controls the interaction between the weapon and +attack commands (does not affect impulse) |
| `cl_yawspeed` | `140` | `140` | `140` | `140` | `140` | How fast keys turn |
| `freelook` | - | - | `1` | `1` | `1` | The mouse looks up and down |
| `gyro_calibration_x` | - | - | `0` | - | - | What the gyro reads at rest |
| `gyro_calibration_y` | - | - | `0` | - | - | What the gyro reads at rest |
| `gyro_calibration_z` | - | - | `0` | - | - | What the gyro reads at rest |
| `gyro_enable` | - | - | `1` | - | - | Aim by turning the gamepad |
| `gyro_mode` | - | - | `2` | - | - | When the gyro aims: 0 always, 1 while the button is held, 2 while it isn't |
| `gyro_noise_thresh` | - | - | `1.5` | - | - | Smooths small motions of the gyro |
| `gyro_pitchsensitivity` | - | - | `2.5` | - | - | How fast the gyro looks up and down |
| `gyro_turning_axis` | - | - | `0` | - | - | Which turn of the gamepad looks sideways |
| `gyro_yawsensitivity` | - | - | `2.5` | - | - | How fast the gyro turns |
| `in_builtinkeymap` | `0` | - | - | - | - |  |
| `in_debugkeys` | - | `0` | `0` | - | - | Print each key's code |
| `in_dinput` | `0` | - | - | - | - | Enables the use of dinput for mouse movements |
| `in_disablemacosxmouseaccel` | - | `1` | `1` | - | - | Turn off the Mac's mouse acceleration |
| `in_forceseat` | `0` | - | - | - | - | Overrides the device identifiers to control a specific client from any device |
| `in_nonstandarddeadkeys` | `1` | - | - | - | - | Discard input events that result in multiple keys |
| `in_pitch_max` | - | - | - | `90` | - | how far you can aim downward (quake used 80) |
| `in_pitch_min` | - | - | - | `-90` | - | how far you can aim upward (quake used -70) |
| `in_rawinput` | `0` | - | - | - | - | Enables rawinput support for mice in XP onwards |
| `in_rawinput_keyboard` | `0` | - | - | - | - | Enables rawinput support for keyboards in XP onwards as well as just mice |
| `in_rawinput_rdp` | `0` | - | - | - | - | Activate Remote Desktop Protocol devices too |
| `in_simulatemultitouch` | `0` | - | - | - | - |  |
| `in_skipplayerone` | `1` | - | - | - | - | Do not auto-assign joysticks/game-controllers to the first player |
| `in_vraim` | `1` | - | - | - | - | When set to 1, the 'view' angle sent to the server is controlled by your vr headset instead of separately |
| `in_windowed_mouse` | `1` | - | - | - | `1` | Catch the mouse in a window |
| `in_xflip` | `0` | - | - | - | - |  |
| `in_xinput` | `1` | - | - | - | - | Enables the use of xinput for controllers |
| `joy_active` | - | - | - | `0` | - | indicates that a joystick is active (detected and enabled) |
| `joy_always_active` | - | - | `0` | - | - | Gamepad works while another window is in front |
| `joy_axisforward` | - | - | - | `1` | - | which joystick axis to query for forward/backward movement |
| `joy_axiskeyevents` | - | - | - | `0` | - | generate uparrow/leftarrow etc |
| `joy_axiskeyevents_deadzone` | - | - | - | `0.5` | - | deadzone value for axes |
| `joy_axispitch` | - | - | - | `3` | - | which joystick axis to query for looking up/down |
| `joy_axisside` | - | - | - | `0` | - | which joystick axis to query for right/left movement |
| `joy_axisup` | - | - | - | `-1` | - | which joystick axis to query for up/down movement |
| `joy_axisyaw` | - | - | - | `2` | - | which joystick axis to query for looking right/left |
| `joy_deadzone_look` | - | `0.175` | `0.175` | - | `0.175` | How far the looking stick moves before it counts |
| `joy_deadzone_move` | - | `0.175` | `0.175` | - | `0.175` | How far the walking stick moves before it counts |
| `joy_deadzone_trigger` | - | `0.2` | `0.2` | - | - | How far a trigger moves before it counts |
| `joy_deadzoneforward` | - | - | - | `0` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_deadzonepitch` | - | - | - | `0` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_deadzoneside` | - | - | - | `0` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_deadzoneup` | - | - | - | `0` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_deadzoneyaw` | - | - | - | `0` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_detected` | - | - | - | `0` | - | number of joysticks detected by engine |
| `joy_device` | - | - | `0` | - | - | Which gamepad |
| `joy_enable` | - | `1` | - | `0` | - | Use a gamepad |
| `joy_exponent` | - | `2` | `2` | - | `2` | The curve of the looking stick |
| `joy_exponent_move` | - | `2` | `2` | - | `2` | The curve of the walking stick |
| `joy_flick` | - | - | `0` | - | - | Flick the right stick to turn, and gyro to aim |
| `joy_flick_adjust_speed` | - | - | `30.0` | - | - | How fast the turn follows the stick |
| `joy_flick_deadzone` | - | - | `0.9` | - | - | How far the stick moves before it's a flick |
| `joy_flick_noise_thresh` | - | - | `2.0` | - | - | Smooths small turns of the stick |
| `joy_flick_recenter` | - | - | `0.0` | - | - | Look level again after a flick |
| `joy_flick_time` | - | - | `0.125` | - | - | Seconds that a flick's turn takes |
| `joy_index` | - | - | - | `0` | - | selects which joystick to use if you have multiple (0 uses the first controller, 1 uses the second, ...) |
| `joy_invert` | - | `0` | `0` | - | `0` | Up is down on the stick |
| `joy_outer_threshold_look` | - | `0.02` | `0.02` | - | - | How near the rim counts as full, to look |
| `joy_outer_threshold_move` | - | `0.02` | `0.02` | - | - | How near the rim counts as full, to walk |
| `joy_rumble` | - | - | `0.3` | - | `0.5` | How strongly the gamepad shakes |
| `joy_sdl2_trigger_deadzone` | - | - | - | `0.5` | - | deadzone for triggers to be registered as key presses |
| `joy_sensitivity_pitch` | - | `130` | `130` | - | `130` | How fast the stick looks up and down |
| `joy_sensitivity_yaw` | - | `240` | `240` | - | `240` | How fast the stick turns |
| `joy_sensitivityforward` | - | - | - | `-1` | - | movement multiplier |
| `joy_sensitivitypitch` | - | - | - | `1` | - | movement multiplier |
| `joy_sensitivityside` | - | - | - | `1` | - | movement multiplier |
| `joy_sensitivityup` | - | - | - | `1` | - | movement multiplier |
| `joy_sensitivityyaw` | - | - | - | `-1` | - | movement multiplier |
| `joy_swapmovelook` | - | `0` | `0` | - | `0` | Swap the sticks |
| `joy_x360_axisforward` | - | - | - | `1` | - | which joystick axis to query for forward/backward movement |
| `joy_x360_axispitch` | - | - | - | `3` | - | which joystick axis to query for looking up/down |
| `joy_x360_axisside` | - | - | - | `0` | - | which joystick axis to query for right/left movement |
| `joy_x360_axisup` | - | - | - | `-1` | - | which joystick axis to query for up/down movement |
| `joy_x360_axisyaw` | - | - | - | `2` | - | which joystick axis to query for looking right/left |
| `joy_x360_deadzoneforward` | - | - | - | `0.266` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_x360_deadzonepitch` | - | - | - | `0.266` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_x360_deadzoneside` | - | - | - | `0.266` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_x360_deadzoneup` | - | - | - | `0.266` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_x360_deadzoneyaw` | - | - | - | `0.266` | - | deadzone tolerance, suggested values are in the range 0 to 0.01 |
| `joy_x360_sensitivityforward` | - | - | - | `1` | - | movement multiplier |
| `joy_x360_sensitivitypitch` | - | - | - | `-1` | - | movement multiplier |
| `joy_x360_sensitivityside` | - | - | - | `1` | - | movement multiplier |
| `joy_x360_sensitivityup` | - | - | - | `1` | - | movement multiplier |
| `joy_x360_sensitivityyaw` | - | - | - | `-1` | - | movement multiplier |
| `joy_xinputavailable` | - | - | - | `0` | - | indicates which devices are being reported by the Windows XInput API (first controller = 1, second = 2, third = 4, fourth = 8, |
| `joyadvaxisr` | `turnright` | - | - | - | - |  |
| `joyadvaxisr_scale` | `1.0` | - | - | - | - |  |
| `joyadvaxisu` | `lookup` | - | - | - | - |  |
| `joyadvaxisu_scale` | `1.0` | - | - | - | - |  |
| `joyadvaxisv` | "" | - | - | - | - |  |
| `joyadvaxisv_scale` | `1.0` | - | - | - | - |  |
| `joyadvaxisx` | `moveright` | - | - | - | - |  |
| `joyadvaxisx_scale` | `1.0` | - | - | - | - |  |
| `joyadvaxisy` | `moveback` | - | - | - | - |  |
| `joyadvaxisy_scale` | `1.0` | - | - | - | - |  |
| `joyadvaxisz` | "" | - | - | - | - |  |
| `joyadvaxisz_scale` | `1.0` | - | - | - | - |  |
| `joyexponent` | `1` | - | - | - | - | Scales joystick/controller sensitivity non-linearly to increase precision in the center |
| `joyforwardsensitivity` | `1.0` | - | - | - | - |  |
| `joyforwardthreshold` | `0.17` | - | - | - | - |  |
| `joyonly` | `0` | - | - | - | - | If true, treats "game controllers" as regular joysticks |
| `joypitchsensitivity` | `0.5` | - | - | - | - |  |
| `joypitchthreshold` | `0.19` | - | - | - | - |  |
| `joyradialdeadzone` | "" | - | - | - | - | Treat controller dead zones as a pair, rather than per-axis |
| `joyrollsensitivity` | `1.0` | - | - | - | - |  |
| `joyrollthreshold` | `0.118` | - | - | - | - |  |
| `joysidesensitivity` | `1.0` | - | - | - | - |  |
| `joysidethreshold` | `0.17` | - | - | - | - |  |
| `joystick` | `0` | - | - | - | - |  |
| `joyupsensitivity` | `1.0` | - | - | - | - |  |
| `joyupthreshold` | `0.118` | - | - | - | - |  |
| `joyyawsensitivity` | `1.0` | - | - | - | - |  |
| `joyyawthreshold` | `0.19` | - | - | - | - |  |
| `lookspring` | `0` | `0` | `0` | `0` | `0` | Recentre the camera when the mouse-look is released |
| `lookstrafe` | `0` | `0` | `0` | `0` | `0` | Mouselook enables mouse strafing |
| `m_accel` | `0` | - | - | - | - | Values >0 will amplify mouse movement proportional to velocity |
| `m_accel_noforce` | `0` | - | - | - | - |  |
| `m_accel_offset` | `0` | - | - | - | - | Used when m\_accel\_style is 1 |
| `m_accel_power` | `2` | - | - | - | - | Used when m\_accel\_style is 1 |
| `m_accel_senscap` | `0` | - | - | - | - | Used when m\_accel\_style is 1 |
| `m_accel_style` | `1` | - | - | - | - | 1 = Quake Live mouse acceleration, 0 = Old style accelertion |
| `m_accelerate` | - | - | - | `1` | - | linear mouse acceleration factor (set to 1 to disable the linear acceleration and use only the power or natural acceleration; |
| `m_accelerate_filter` | - | - | - | `0` | - | linear mouse acceleration factor filtering lowpass constant in seconds (set to 0 for no filtering) |
| `m_accelerate_maxspeed` | - | - | - | `10000` | - | above this speed in px/s, full acceleration is done, with a linear slope between (applied only on linear acceleration) |
| `m_accelerate_minspeed` | - | - | - | `5000` | - | below this speed in px/s, no acceleration is done, with a linear slope between (applied only on linear acceleration) |
| `m_accelerate_natural_accelsenscap` | - | - | - | `0` | - | Horizontal asymptote that sets the maximum value for the natural mouse acceleration curve, value 2, for example, means that |
| `m_accelerate_natural_offset` | - | - | - | `0` | - | below this speed in px/ms, no natural acceleration is done |
| `m_accelerate_natural_strength` | - | - | - | `0` | - | How quickly the accelsensitivity approaches the m\_accelerate\_natural\_accelsenscap, values are compressed between 0 and 1 but |
| `m_accelerate_power` | - | - | - | `2` | - | acceleration power (must be above 1 to be useful) |
| `m_accelerate_power_offset` | - | - | - | `0` | - | below this speed in px/ms, no power acceleration is done |
| `m_accelerate_power_senscap` | - | - | - | `0` | - | maximum acceleration factor generated by power acceleration; use 0 for unbounded |
| `m_accelerate_power_strength` | - | - | - | `0` | - | strength of the power mouse acceleration effect |
| `m_filter` | `0` | - | - | `0` | - | smoothes mouse movement, less responsive but smoother aiming |
| `m_forcewheel` | `1` | - | - | - | - | 0: ignore mousewheels in apis where it is abiguous |
| `m_forcewheel_threshold` | `32` | - | - | - | - | Mousewheel graduations smaller than this will not trigger mousewheel deltas |
| `m_forward` | `1` | `1` | `1` | `1` | `1` | How fast the mouse walks you forward |
| `m_helpismedia` | `0` | - | - | - | - |  |
| `m_longpressthreshold` | `1` | - | - | - | - | How long to press for it to register as a long press (touchscreens) |
| `m_pitch` | `0.022` | `0.022` | `0.022` | `0.022` | `0.022` | How fast the mouse looks up and down |
| `m_side` | `0.8` | `0.8` | `0.8` | `0.8` | `0.8` | How fast the mouse walks you to the side |
| `m_slidethreshold` | `10` | - | - | - | - | How far your finger needs to move to be considered a slide event (touchscreens) |
| `m_threshold_noforce` | `0` | - | - | - | - |  |
| `m_touchmajoraxis` | `1` | - | - | - | - | When using a touchscreen, use only the major axis for strafing |
| `m_touchstrafe` | `0` | - | - | - | - | 0: entire screen changes angles only |
| `m_yaw` | `0.022` | `0.022` | `0.022` | `0.022` | `0.022` | How fast the mouse turns |
| `nomouse` | - | - | - | - | `0` | Start without the mouse |
| `prox_inmenu` | `0` | - | - | - | - |  |
| `sensitivity` | `10` | `3` | `3` | `3` | `3` | How fast the mouse is |
| `xinput_leftvibrator` | `0` | - | - | - | - |  |
| `xinput_rightvibrator` | `0` | - | - | - | - |  |

## Particles and effects

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `cl_beam_alpha` | `1` | - | - | - | - | Specifies the translucency of the lightning beam segments |
| `cl_beam_trace` | `0` | - | - | - | - | Clips the length of any beams according to any walls they may have impacted |
| `cl_beams_instantaimhack` | - | - | - | `0` | - | makes your lightning gun aiming update instantly |
| `cl_beams_lightatend` | - | - | - | `0` | - | make a light at the end of the beam |
| `cl_beams_polygons` | - | - | - | `1` | - | use beam polygons instead of models |
| `cl_beams_quakepositionhack` | - | - | - | `1` | - | makes your lightning gun appear to fire from your waist (as in Quake and QuakeWorld) |
| `cl_deadbodyfilter` | `0` | - | - | - | `0` | Hide corpses |
| `cl_decals` | - | - | - | `1` | `1` | enables decals (bullet holes, blood, etc) |
| `cl_decals_bias` | - | - | - | `0.125` | - | distance to bias decals from surface to prevent depth fighting |
| `cl_decals_fadetime` | - | - | - | `1` | `5` | how long decals take to fade away |
| `cl_decals_max` | - | - | - | `4096` | `1024` | maximum number of decals allowed to exist in the world at once |
| `cl_decals_models` | - | - | - | `0` | - | enables decals on animated models |
| `cl_decals_newsystem_bloodsmears` | - | - | - | `1` | - | enable use of particle velocity as decal projection direction rather than surface normal |
| `cl_decals_newsystem_immediatebloodstain` | - | - | - | `2` | - | 0: no on-spawn blood stains; 1 |
| `cl_decals_newsystem_intensitymultiplier` | - | - | - | `2` | - | boosts intensity of decals (because the distance fade can make them hard to see otherwise) |
| `cl_decals_time` | - | - | - | `20` | `60` | how long before decals start to fade away |
| `cl_dlights_decaybrightness` | - | - | - | `1` | - | reduces brightness of light flashes over time |
| `cl_dlights_decayradius` | - | - | - | `1` | - | reduces size of light flashes over time |
| `cl_explosions_alpha_end` | - | - | - | `0` | - | end alpha of an explosion shell (just before it disappears) |
| `cl_explosions_alpha_start` | - | - | - | `1.5` | - | starting alpha of an explosion shell |
| `cl_explosions_lifetime` | - | - | - | `0.5` | - | how long an explosion shell lasts |
| `cl_explosions_size_end` | - | - | - | `128` | - | ending alpha of an explosion shell (just before it disappears) |
| `cl_explosions_size_start` | - | - | - | `16` | - | starting size of an explosion shell |
| `cl_expsprite` | `1` | - | - | - | - | Display a central sprite in explosion effects |
| `cl_gibfilter` | `0` | - | - | - | `0` | Hide gibs |
| `cl_lerp_players` | `0` | - | - | - | - | Set this to make other players smoother, though it may increase effective latency |
| `cl_muzzleflash` | `1` | - | - | - | - |  |
| `cl_particles` | - | - | - | `1` | - | enables particle effects |
| `cl_particles_alpha` | - | - | - | `1` | - | multiplies opacity of particles |
| `cl_particles_blood` | - | - | - | `1` | - | enables blood effects |
| `cl_particles_blood_alpha` | - | - | - | `1` | - | opacity of blood, does not affect decals |
| `cl_particles_blood_bloodhack` | - | - | - | `1` | - | make certain quake particle() calls create blood effects instead |
| `cl_particles_blood_decal_alpha` | - | - | - | `1` | - | opacity of blood decal |
| `cl_particles_blood_decal_scalemax` | - | - | - | `2` | - | maximal random scale of decal |
| `cl_particles_blood_decal_scalemin` | - | - | - | `1.5` | - | minimal random scale of decal |
| `cl_particles_bubbles` | - | - | - | `1` | - | enables bubbles (used by multiple effects) |
| `cl_particles_bulletimpacts` | - | - | - | `1` | - | enables bulletimpact effects |
| `cl_particles_collisions` | - | - | - | `1` | - | allow costly collision detection on particles (sparks that bounce, particles not going through walls, blood hitting surfaces, etc) |
| `cl_particles_explosions_shell` | - | - | - | `0` | - | enables polygonal shell from explosions |
| `cl_particles_explosions_sparks` | - | - | - | `1` | - | enables sparks from explosions |
| `cl_particles_forcetraileffects` | - | - | - | `0` | - | force trails to be displayed even if a non-trail draw primitive was used (debug/compat feature) |
| `cl_particles_quake` | - | - | - | `0` | `0` | 0: Fancy particles; 1 |
| `cl_particles_quality` | - | - | - | `1` | - | multiplies number of particles |
| `cl_particles_rain` | - | - | - | `1` | - | enables rain effects |
| `cl_particles_size` | - | - | - | `1` | - | multiplies particle size |
| `cl_particles_smoke` | - | - | - | `1` | - | enables smoke (used by multiple effects) |
| `cl_particles_smoke_alpha` | - | - | - | `0.5` | - | smoke brightness |
| `cl_particles_smoke_alphafade` | - | - | - | `0.55` | - | brightness fade per second |
| `cl_particles_snow` | - | - | - | `1` | - | enables snow effects |
| `cl_particles_sparks` | - | - | - | `1` | - | enables sparks (used by multiple effects) |
| `cl_particles_visculling` | - | - | - | `0` | - | perform a costly check if each particle is visible before drawing |
| `cl_r2g` | `0` | - | - | - | - | Uses progs/grenade.mdl instead of progs/missile.mdl when 1 |
| `cl_stainmaps` | - | - | - | `0` | - | stains lightmaps, much faster than decals but blurred |
| `cl_stainmaps_clearonload` | - | - | - | `1` | - | clear stainmaps on map restart |
| `cl_truelightning` | `0` | - | - | - | - | Manipulate the end position of the player's own beams, to hide lag |
| `gl_part_flame` | `1` | - | - | - | - | Enable particle emitting from models |
| `r_bloodstains` | `1` | `1` | - | - | - | How strong bloodstains are |
| `r_decal_noperpendicular` | `1` | `1` | - | - | - | When enabled, decals will not be generated on planes at a steep angle from clipped decal orientation |
| `r_drawexplosions` | - | - | - | `1` | - | enables rendering of explosion shells (see also cl\_particles\_explosions\_shell) |
| `r_explosionclip` | - | - | - | `1` | - | enables collision detection for explosion shell (so that it flattens against walls and floors) |
| `r_explosionlight` | `1` | - | - | - | - |  |
| `r_explosionlight_colour` | `4.0 2.0 0.5` | - | - | - | - | This controls the initial RGB values of EF\_EXPLOSION effects |
| `r_explosionlight_fade` | `0.784 0.92 0.48` | - | - | - | - | This controls the per-second RGB decay values of EF\_EXPLOSION effects |
| `r_grenadetrail` | `1` | - | - | - | - |  |
| `r_lightningbeam_color_blue` | - | - | - | `1` | - | color of the lightning beam effect |
| `r_lightningbeam_color_green` | - | - | - | `1` | - | color of the lightning beam effect |
| `r_lightningbeam_color_red` | - | - | - | `1` | - | color of the lightning beam effect |
| `r_lightningbeam_qmbtexture` | - | - | - | `0` | - | load the qmb textures/particles/lightning.pcx texture instead of generating one, can look better |
| `r_lightningbeam_repeatdistance` | - | - | - | `128` | - | how far to stretch the texture along the lightning beam effect |
| `r_lightningbeam_scroll` | - | - | - | `5` | - | speed of texture scrolling on the lightning beam effect |
| `r_lightningbeam_thickness` | - | - | - | `8` | - | thickness of the lightning beam effect |
| `r_muzzleflash_colour` | `1.5 1.3 1.0 200` | - | - | - | - | This controls the initial RGB+radius of EF\_MUZZLEFLASH/svc\_muzzleflash effects |
| `r_muzzleflash_fade` | `1.5 0.75 0.375 1000` | - | - | - | - | This controls the per-second RGB+radius decay of EF\_MUZZLEFLASH/svc\_muzzleflash effects |
| `r_part_beams` | `1` | `1` | - | - | - | Beams from scripted particles |
| `r_part_classic_expgrav` | `10` | - | - | - | - | Scaler for how fast classic explosion particles should accelerate due to gravity |
| `r_part_classic_opaque` | `0` | - | - | - | - | Disables transparency on classic particles, for the oldskool look |
| `r_part_classic_square` | `0` | - | - | - | - | Enables square particles, for the oldskool look |
| `r_part_contentswitch` | `1` | `1` | - | - | - | Enable particle effects to change based on content (ex |
| `r_part_density` | `1` | `1` | - | - | - | How many scripted particles there are |
| `r_part_maxdecals` | `8192` | `8192` | - | - | - | The most decals |
| `r_part_maxparticles` | `65536` | `65536` | - | - | - | The most particles |
| `r_part_rain` | `0` | `1` | - | - | - | Enable particle effects to emit off of surfaces |
| `r_part_rain_quantity` | `1` | `1` | - | - | - | How much rain and snow |
| `r_part_sparks` | `1` | `1` | - | - | - | Show sparks |
| `r_part_sparks_textured` | `1` | `1` | - | - | - | Show sparks with textures |
| `r_part_sparks_trifan` | `1` | `1` | - | - | - | Show sparks as fans of triangles |
| `r_particle_tracelimit` | `0x7fffffff` | `0x7fffffff` | - | - | - | Number of traces to allow per frame for particle physics |
| `r_particledesc` | "" | `classic` | - | - | - | The particle scripts to load |
| `r_particles` | - | `1` | `2` | - | `1` | Show particles, and their shape |
| `r_particlesystem` | `script` | - | - | - | - |  |
| `r_powerupglow` | `1` | - | - | - | - |  |
| `r_quadparticles` | - | `1` | - | - | - | Draw particles as squares, not triangles |
| `r_rocketlight` | `1` | - | - | - | - |  |
| `r_rocketlight_colour` | `2.0 1.0 0.25 200` | - | - | - | - | This controls the RGB+radius values of MF\_ROCKET effects |
| `r_rockettrail` | `1` | - | - | - | - |  |
| `r_stainfadeammount` | `1` | - | - | - | - |  |
| `r_stainfadetime` | `1` | - | - | - | - |  |
| `r_stains` | `0` | - | - | - | - |  |
| `r_temporalscenecache` | "" | "" as `r_scenecache` | - | - | - | Keep the level's polygons on the card |

## Shadows and light

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `dpcompat_noretouchground` | `0` | - | - | - | - | Prevents entities that are already standing on an entity from touching the same entity again |
| `gl_flashblend` | `0` | `0` | - | `0` | `0` | Show lights as glowing balls |
| `gl_flashblendscale` | `0.35` | - | - | - | - |  |
| `gl_fullbrights` | - | `1` | `1` | - | `1` | Colours that glow in the dark |
| `gl_overbright` | `1` | `1` | - | - | `1` | Let walls be brighter than their texture |
| `gl_overbright_all` | `0` | - | - | - | - |  |
| `gl_overbright_models` | `0` | `1` | `1` | - | - | Doubles the brightness of models, to match QuakeSpasm's misfeature of the same name |
| `mod_lightgrid` | - | `1` | - | - | - | Use a level's light grid |
| `mod_lightpoint_distance` | `8192` | - | - | - | - | This is the maximum distance to trace when searching for a ground surface for lighting info on map formats without light more |
| `mod_lightscale_broken` | `0` | `1` | - | - | - | When active, replicates a bug from vanilla - the radius of r\_dynamic lights is scaled by per-surface texture scale rather than |
| `mod_litsprites_force` | `0` | - | - | - | - | If set to 1, sprites will be lit according to world lighting (including rtlights), like Tenebrae |
| `r_ambient` | - | - | - | `0` | - | brightens map, value is 0-128 |
| `r_coronas` | `0` | - | - | `0` | - | Draw coronas on realtime lights |
| `r_coronas_fadedist` | `256` | - | - | - | - | Coronas will fade out over this distance |
| `r_coronas_intensity` | `1` | - | - | - | - | Alternative intensity multiplier for coronas |
| `r_coronas_mindist` | `128` | - | - | - | - | Coronas closer than this will be invisible, preventing near clip plane issues |
| `r_coronas_occlusion` | "" | - | - | - | - | Specifies that coronas should be occluded more carefully |
| `r_coronas_occlusionquery` | - | - | - | `0` | - | fades coronas according to visibility, requires OpenGL 4.4 |
| `r_coronas_occlusionsizescale` | - | - | - | `0.1` | - | size of light source for corona occlusion checksum the proportion of hidden pixels controls corona intensity |
| `r_deluxemapping` | `1` | - | - | - | - | Enables bumpmapping based upon precomputed light directions |
| `r_dynamic` | `1` | `1` | `1` | `1` | `1` | 0: no standard dlights at all |
| `r_dynamic_shadows` | - | - | - | - | `4` | How many lights of rockets and explosions cast shadows at once |
| `r_editlights` | `0` | - | - | `0` | - | enables .rtlights file editing mode |
| `r_editlights_current_ambient` | - | - | - | `0` | - | ambient intensity of selected light |
| `r_editlights_current_angles` | - | - | - | `0 0 0` | - | angles of selected light |
| `r_editlights_current_color` | - | - | - | `1 1 1` | - | color of selected light |
| `r_editlights_current_corona` | - | - | - | `0` | - | corona intensity of selected light |
| `r_editlights_current_coronasize` | - | - | - | `0` | - | corona size of selected light |
| `r_editlights_current_cubemap` | - | - | - | `0` | - | cubemap of selected light |
| `r_editlights_current_diffuse` | - | - | - | `1` | - | diffuse intensity of selected light |
| `r_editlights_current_normalmode` | - | - | - | `0` | - | normalmode flag of selected light |
| `r_editlights_current_origin` | - | - | - | `0 0 0` | - | origin of selected light |
| `r_editlights_current_radius` | - | - | - | `0` | - | radius of selected light |
| `r_editlights_current_realtimemode` | - | - | - | `0` | - | realtimemode flag of selected light |
| `r_editlights_current_shadows` | - | - | - | `0` | - | shadows flag of selected light |
| `r_editlights_current_specular` | - | - | - | `1` | - | specular intensity of selected light |
| `r_editlights_current_style` | - | - | - | `0` | - | style of selected light |
| `r_editlights_cursordistance` | `1024` | - | - | `1024` | - | maximum distance of cursor from eye |
| `r_editlights_cursorgrid` | `1` | - | - | `4` | - | snaps cursor to this grid size |
| `r_editlights_cursorpushback` | `0` | - | - | `0` | - | how far to pull the cursor back toward the eye, for some reason |
| `r_editlights_cursorpushoff` | `4` | - | - | `4` | - | how far to push the cursor off the impacted surface |
| `r_editlights_drawproperties` | - | - | - | `1` | - | draw properties of currently selected light |
| `r_editlights_import_ambient` | `0` | - | - | - | - | ambient light scaler for imported lights |
| `r_editlights_import_diffuse` | `1` | - | - | - | - | diffuse light scaler for imported lights |
| `r_editlights_import_radius` | `1` | - | - | - | - | changes size of light entities loaded from a map |
| `r_editlights_import_specular` | `1` | - | - | - | - | specular light scaler for imported lights |
| `r_editlights_quakelightsizescale` | - | - | - | `1` | - | changes size of light entities loaded from a map |
| `r_flatlightstyles` | - | `0` | `0` | - | `0` | Stop lights from flickering |
| `r_light_quake` | - | - | - | - | `0` | Light as in Quake's own renderer |
| `r_fullbright` | `0` | `0` | `0` | `0` | `0` | Ignore world lightmaps, drawing \*everything\* fully lit |
| `r_fullbright_directed` | - | - | - | `0` | - | render fullbright things (unlit worldmodel and EF\_FULLBRIGHT entities, but not fullbright shaders) using a constant light |
| `r_fullbright_directed_ambient` | - | - | - | `0.5` | - | ambient light multiplier for directed fullbright |
| `r_fullbright_directed_diffuse` | - | - | - | `0.75` | - | diffuse light multiplier for directed fullbright |
| `r_fullbright_directed_pitch` | - | - | - | `20` | - | constant pitch direction ('height') of the fake light source to use for fullbright |
| `r_fullbright_directed_pitch_relative` | - | - | - | `0` | - | whether r\_fullbright\_directed\_pitch is interpreted as absolute (0) or relative (1) pitch |
| `r_fullbrights` | - | - | - | `1` | - | enables glowing pixels in quake textures (changes need r\_restart to take effect) |
| `r_fullbrightSkins` | `0.8` | - | - | - | - | Force the use of fullbright skins on other players |
| `r_glsl_deluxemapping` | - | - | - | `1` | - | use per pixel lighting on deluxemap-compiled q3bsp maps (or a value of 2 forces deluxemap shading even without deluxemaps) |
| `r_glsl_emissive` | `1` | - | - | - | - | When set, specifies that the \_luma or \_glow textures are emissive |
| `r_glsl_offsetmapping` | `0` | - | - | `0` | - | Enables the use of paralax mapping, adding fake depth to textures |
| `r_glsl_offsetmapping_lod` | - | - | - | `0` | - | apply distance-based level-of-detail correction to number of offsetmappig steps, effectively making it render faster on large |
| `r_glsl_offsetmapping_lod_distance` | - | - | - | `32` | - | first LOD level distance, second level (-50% steps) is 2x of this, third (33%) - 3x etc |
| `r_glsl_offsetmapping_reliefmapping` | `0` | - | - | `0` | - | Changes the paralax sampling mode to be a bit nicer, but noticably more expensive at high resolutions |
| `r_glsl_offsetmapping_reliefmapping_refinesteps` | - | - | - | `5` | - | relief mapping refine steps (these are a binary search executed as the last step as given by |
| `r_glsl_offsetmapping_reliefmapping_steps` | - | - | - | `10` | - | relief mapping steps (note |
| `r_glsl_offsetmapping_scale` | `0.04` | - | - | `0.04` | - | how deep the offset mapping effect is |
| `r_glsl_offsetmapping_steps` | - | - | - | `2` | - | offset mapping steps (note |
| `r_glsl_pbr` | `0` | - | - | - | - | Force PBR shading |
| `r_glsl_postprocess` | - | - | - | `0` | - | use a GLSL postprocessing shader |
| `r_glsl_postprocess_uservec1` | - | - | - | `0 0 0 0` | - | a 4-component vector to pass as uservec1 to the postprocessing shader (only useful if default.glsl has been customized) |
| `r_glsl_postprocess_uservec1_enable` | - | - | - | `1` | - | enables postprocessing uservec1 usage, creates USERVEC1 define (only useful if default.glsl has been customized) |
| `r_glsl_postprocess_uservec2` | - | - | - | `0 0 0 0` | - | a 4-component vector to pass as uservec2 to the postprocessing shader (only useful if default.glsl has been customized) |
| `r_glsl_postprocess_uservec2_enable` | - | - | - | `1` | - | enables postprocessing uservec2 usage, creates USERVEC1 define (only useful if default.glsl has been customized) |
| `r_glsl_postprocess_uservec3` | - | - | - | `0 0 0 0` | - | a 4-component vector to pass as uservec3 to the postprocessing shader (only useful if default.glsl has been customized) |
| `r_glsl_postprocess_uservec3_enable` | - | - | - | `1` | - | enables postprocessing uservec3 usage, creates USERVEC1 define (only useful if default.glsl has been customized) |
| `r_glsl_postprocess_uservec4` | - | - | - | `0 0 0 0` | - | a 4-component vector to pass as uservec4 to the postprocessing shader (only useful if default.glsl has been customized) |
| `r_glsl_postprocess_uservec4_enable` | - | - | - | `1` | - | enables postprocessing uservec4 usage, creates USERVEC1 define (only useful if default.glsl has been customized) |
| `r_glsl_precache` | `0` | - | - | - | - | Force all relevant glsl permutations to load upfront |
| `r_glsl_saturation` | - | - | - | `1` | - | saturation multiplier (only working in glsl!) |
| `r_glsl_saturation_redcompensate` | - | - | - | `0` | - | a 'vampire sight' addition to desaturation effect, does compensation for red color, r\_glsl\_restart is required |
| `r_glsl_skeletal` | - | - | - | `1` | - | render skeletal models faster using a gpu-skinning technique |
| `r_glsl_skybox_autorotate` | `1` | - | - | - | - | Defines the axis around which skyboxes will rotate (the first three values) |
| `r_glsl_skybox_orientation` | `0 0 0 0` | - | - | - | - | Defines the axis around which skyboxes will rotate (the first three values) |
| `r_glsl_turbscale_reflect` | `1` | - | - | - | - | Controls the strength of the water reflection ripples (used by the altwater glsl code) |
| `r_glsl_turbscale_refract` | `1` | - | - | - | - | Controls the strength of the underwater ripples (used by the altwater glsl code) |
| `r_glsl_vertextextureblend_usebothalphas` | - | - | - | `0` | - | use both alpha layers on vertex blended surfaces, each alpha layer sets amount of 'blend leak' on another layer, requires |
| `r_hdr_framebuffer` | `0` | - | - | - | - | If enabled, the map will be rendered into a high-precision image framebuffer |
| `r_hdr_glowintensity` | - | - | - | `1` | - | how bright light emitting textures should appear |
| `r_hdr_irisadaptation` | `0` | - | - | `0` | - | adjust scene brightness according to light intensity at player location |
| `r_hdr_irisadaptation_fade_down` | `0.5` | - | - | `0.5` | - | fade rate at which value adjusts to brightness |
| `r_hdr_irisadaptation_fade_up` | `0.1` | - | - | `0.1` | - | fade rate at which value adjusts to darkness |
| `r_hdr_irisadaptation_maxvalue` | `4` | - | - | `4` | - | maximum value that can result from multiplier / brightness |
| `r_hdr_irisadaptation_minvalue` | `0.5` | - | - | `0.5` | - | minimum value that can result from multiplier / brightness |
| `r_hdr_irisadaptation_multiplier` | `2` | - | - | `2` | - | brightness at which value will be 1.0 |
| `r_hdr_irisadaptation_radius` | - | - | - | `15` | - | lighting within this many units of the eye is averaged |
| `r_hdr_irisadaptation_value` | - | - | - | `1` | - | current value as scenebrightness multiplier, changes continuously when irisadaptation is active |
| `r_hdr_scenebrightness` | - | - | - | `1` | - | global rendering brightness |
| `r_lightflicker` | `1` | `1` | - | - | - | Let dynamic lights flicker |
| `r_lightmap` | `0` | `0` | `0` | - | `0` | Show light without textures |
| `r_lightmap_format` | "" | - | - | - | - | Overrides the default texture format used for lightmaps |
| `r_lightmap_saturation` | `1` | - | - | - | - |  |
| `r_lightprepass` | `0` | - | - | - | - | Experimental. Attempt to use a different lighting mechanism (aka |
| `r_lightstylescale` | `1` | - | - | - | - |  |
| `r_lightstylesmooth` | `0` | - | - | - | - |  |
| `r_lightstylesmooth_limit` | `2` | - | - | - | - |  |
| `r_lightstylespeed` | `10` | - | - | - | - |  |
| `r_noshadow_list` | `r_noEntityCastShadowList` | `progs/flame2.mdl,progs/flame.md...` | `progs/flame2.mdl,progs/flame.md...` | - | `progs/bolt1.mdl,progs/bolt2.mdl...` | Models in this list will not cast shadows |
| `r_shadow_bouncegrid` | - | - | - | `0` | - | perform particle tracing for indirect lighting (Global Illumination / radiosity) using a 3D texture covering the scene, only |
| `r_shadow_bouncegrid_blur` | - | - | - | `0` | - | apply a 1-radius blur on bouncegrid to denoise it and deal with boundary issues with surfaces |
| `r_shadow_bouncegrid_dynamic_bounceminimumintensity` | - | - | - | `0.05` | - | stop bouncing once intensity drops below this fraction of the original particle color |
| `r_shadow_bouncegrid_dynamic_culllightpaths` | - | - | - | `0` | - | skip accumulating light in the bouncegrid texture where the light paths are out of view (dynamic mode only) |
| `r_shadow_bouncegrid_dynamic_directionalshading` | - | - | - | `1` | - | use diffuse shading rather than ambient, 3D texture becomes 8x as many pixels to hold the additional data |
| `r_shadow_bouncegrid_dynamic_dlightparticlemultiplier` | - | - | - | `1` | - | if set to a high value like 16 this can make dlights look great, but 0 is recommended for performance reasons |
| `r_shadow_bouncegrid_dynamic_hitmodels` | - | - | - | `0` | - | enables hitting character model geometry (SLOW) |
| `r_shadow_bouncegrid_dynamic_lightradiusscale` | - | - | - | `5` | - | particles stop at this fraction of light radius (can be more than 1) |
| `r_shadow_bouncegrid_dynamic_maxbounce` | - | - | - | `5` | - | maximum number of bounces for a particle (minimum is 0) |
| `r_shadow_bouncegrid_dynamic_maxphotons` | - | - | - | `25000` | - | upper bound on photons to shoot per update, divided proportionately between lights - normally the number of photons is |
| `r_shadow_bouncegrid_dynamic_quality` | - | - | - | `1` | - | amount of photons that should be fired (this is multiplied by spacing ^ 2 to make it adaptive with spacing changes) |
| `r_shadow_bouncegrid_dynamic_spacing` | - | - | - | `64` | - | unit size of bouncegrid pixel |
| `r_shadow_bouncegrid_dynamic_updateinterval` | - | - | - | `0` | - | update bouncegrid texture once per this many seconds, useful values are 0, 0.05, or 1000000 |
| `r_shadow_bouncegrid_dynamic_x` | - | - | - | `64` | - | maximum texture size of bouncegrid on X axis |
| `r_shadow_bouncegrid_dynamic_y` | - | - | - | `64` | - | maximum texture size of bouncegrid on Y axis |
| `r_shadow_bouncegrid_dynamic_z` | - | - | - | `32` | - | maximum texture size of bouncegrid on Z axis |
| `r_shadow_bouncegrid_floatcolors` | - | - | - | `1` | - | upload texture as RGBA16F (or RGBA32F when set to 2) rather than RGBA8 format - this gives more dynamic range and accuracy |
| `r_shadow_bouncegrid_includedirectlighting` | - | - | - | `0` | - | allows direct lighting to be recorded, not just indirect (gives an effect somewhat like r\_shadow\_realtime\_world\_lightmaps) |
| `r_shadow_bouncegrid_intensity` | - | - | - | `4` | - | overall brightness of bouncegrid texture |
| `r_shadow_bouncegrid_lightpathsize` | - | - | - | `64` | - | radius (in game units) of the light path for accumulation of light in the bouncegrid texture |
| `r_shadow_bouncegrid_normalizevectors` | - | - | - | `1` | - | normalize random vectors (otherwise their length can vary, which dims the lighting further from the light) |
| `r_shadow_bouncegrid_particlebounceintensity` | - | - | - | `4` | - | amount of energy carried over after each bounce, this is a multiplier of texture color and the result is clamped to 1 or less, |
| `r_shadow_bouncegrid_particleintensity` | - | - | - | `1` | - | brightness of particles contributing to bouncegrid texture |
| `r_shadow_bouncegrid_rng_seed` | - | - | - | `0` | - | 0+ = use this number as RNG seed, -1 = use time instead for disco-like craziness in dynamic mode |
| `r_shadow_bouncegrid_rng_type` | - | - | - | `0` | - | 0 = Lehmer 128bit RNG (slow but high quality), 1 = lhcheeserand 32bit RNG (quick) |
| `r_shadow_bouncegrid_static` | - | - | - | `1` | - | use static radiosity solution (high quality) rather than dynamic (splotchy) |
| `r_shadow_bouncegrid_static_bounceminimumintensity` | - | - | - | `0.01` | - | stop bouncing once intensity drops below this fraction of the original particle color |
| `r_shadow_bouncegrid_static_directionalshading` | - | - | - | `1` | - | whether to use directionalshading when in static mode |
| `r_shadow_bouncegrid_static_lightradiusscale` | - | - | - | `5` | - | particles stop at this fraction of light radius (can be more than 1) when in static mode |
| `r_shadow_bouncegrid_static_maxbounce` | - | - | - | `5` | - | maximum number of bounces for a particle (minimum is 0) in static mode |
| `r_shadow_bouncegrid_static_maxphotons` | - | - | - | `250000` | - | upper bound on photons in static mode |
| `r_shadow_bouncegrid_static_quality` | - | - | - | `16` | - | amount of photons that should be fired (this is multiplied by spacing ^ 2 to make it adaptive with spacing changes) |
| `r_shadow_bouncegrid_static_spacing` | - | - | - | `64` | - | unit size of bouncegrid pixel when in static mode |
| `r_shadow_bouncegrid_subsamples` | - | - | - | `1` | - | when generating the texture, sample this many points along each dimension (multisampling uses more compute but not more memory |
| `r_shadow_bouncegrid_threaded` | - | - | - | `1` | - | enables use of taskqueue\_maxthreads to perform the traces and slice rendering of bouncegrid |
| `r_shadow_bumpscale_basetexture` | `0` | - | - | `0` | - | bumpyness scaler for generation of fallback normalmap textures from models |
| `r_shadow_bumpscale_bumpmap` | `4` | - | - | `4` | - | bumpyness scaler for \_bump textures |
| `r_shadow_culllights_pvs` | - | - | - | `1` | - | check if light overlaps any visible bsp leafs when determining if the light is visible |
| `r_shadow_culllights_trace` | - | - | - | `1` | - | use raytraces from the eye to random places within light bounds to determine if the light is visible |
| `r_shadow_culllights_trace_delay` | - | - | - | `1` | - | light will be considered visible for this many seconds after any trace connects |
| `r_shadow_culllights_trace_enlarge` | - | - | - | `0` | - | make light bounds bigger by \*(1.0+enlarge) |
| `r_shadow_culllights_trace_expand` | - | - | - | `8` | - | make light bounds bigger by this many units |
| `r_shadow_culllights_trace_eyejitter` | - | - | - | `16` | - | offset eye location randomly by this much |
| `r_shadow_culllights_trace_pad` | - | - | - | `8` | - | accept traces that hit within this many units of the light bounds |
| `r_shadow_culllights_trace_samples` | - | - | - | `16` | - | use this many traces to random positions (in addition to center trace) |
| `r_shadow_culllights_trace_tempsamples` | - | - | - | `16` | - | use this many traces if the light was created by csqc (no inter-frame caching), -1 disables the check (to avoid flicker entirely) |
| `r_shadow_debuglight` | - | - | - | `-1` | - | renders only one light, for level design purposes or debugging |
| `r_shadow_deferred` | - | - | - | `0` | - | uses image-based lighting instead of geometry-based lighting, the method used renders a depth image and a normalmap image, |
| `r_shadow_frontsidecasting` | - | - | - | `1` | - | whether to cast shadows from illuminated triangles (front side of model) or unlit triangles (back side of model) |
| `r_shadow_gloss` | - | - | - | `1` | - | 0 disables gloss (specularity) rendering, 1 uses gloss if textures are found, 2 forces a flat metallic specular effect on |
| `r_shadow_gloss2exponent` | - | - | - | `32` | - | same as r\_shadow\_glossexponent but for forced gloss (gloss 2) surfaces |
| `r_shadow_gloss2intensity` | - | - | - | `0.125` | - | how bright the forced flat gloss should look if r\_shadow\_gloss is 2 |
| `r_shadow_glossexact` | - | - | - | `0` | - | use exact reflection math for gloss (slightly slower, but should look a tad better) |
| `r_shadow_glossexponent` | - | - | - | `32` | - | how 'sharp' the gloss should appear (specular power) |
| `r_shadow_glossintensity` | - | - | - | `1` | - | how bright textured glossmaps should look if r\_shadow\_gloss is 1 or 2 |
| `r_shadow_heightscale_basetexture` | `0` | - | - | - | - | scaler for generation of height maps from legacy paletted content |
| `r_shadow_heightscale_bumpmap` | `1` | - | - | - | - | height scaler for 8bit \_bump textures |
| `r_shadow_lightattenuationdividebias` | - | - | - | `1` | - | changes attenuation texture generation |
| `r_shadow_lightattenuationlinearscale` | - | - | - | `2` | - | changes attenuation texture generation |
| `r_shadow_lightintensityscale` | - | - | - | `1` | - | renders all world lights brighter or darker |
| `r_shadow_lightradiusscale` | - | - | - | `1` | - | renders all world lights larger or smaller |
| `r_shadow_playershadows` | `1` | - | - | - | - | Controls the presence of shadows on the local player |
| `r_shadow_projectdistance` | - | - | - | `0` | - | how far to cast shadows |
| `r_shadow_raytrace` | `0` | - | - | - | - | Enables use of hardware raytracing for shadows |
| `r_shadow_realtime_dlight` | `1` | - | - | `1` | - | Enables the use of dynamic realtime lights, allowing explosions to use bumpmaps etc properly |
| `r_shadow_realtime_dlight_ambient` | `0` | - | - | - | - |  |
| `r_shadow_realtime_dlight_diffuse` | `1` | - | - | - | - |  |
| `r_shadow_realtime_dlight_portalculling` | - | - | - | `0` | - | enables portal optimization on dynamic lights (slow!) |
| `r_shadow_realtime_dlight_shadows` | `1` | - | - | `1` | - | Allows dynamic realtime lights to cast shadows as they move |
| `r_shadow_realtime_dlight_specular` | `4` | - | - | - | - |  |
| `r_shadow_realtime_dlight_svbspculling` | - | - | - | `0` | - | enables svbsp optimization on dynamic lights (very slow!) |
| `r_shadow_realtime_nonworld_lightmaps` | `1` | - | - | - | - | Scaler for lightmaps used when not using realtime world lighting |
| `r_shadow_realtime_world` | `0` | - | - | `0` | - | Enables the use of static/world realtime lights |
| `r_shadow_realtime_world_compile` | - | - | - | `1` | - | enables compilation of world lights for higher performance rendering |
| `r_shadow_realtime_world_compileportalculling` | - | - | - | `1` | - | enables portal-based culling optimization during compilation (overrides compilesvbsp) |
| `r_shadow_realtime_world_compileshadow` | - | - | - | `1` | - | enables compilation of shadows from world lights for higher performance rendering |
| `r_shadow_realtime_world_compilesvbsp` | - | - | - | `1` | - | enables svbsp optimization during compilation (slower than compileportalculling but more exact) |
| `r_shadow_realtime_world_importlightentitiesfrommap` | `0` | - | - | `1` | - | Controls default loading of map-based realtime lights |
| `r_shadow_realtime_world_lightmaps` | `0` | - | - | `0` | - | Specifies how much of the map's normal lightmap to retain when using world realtime lights |
| `r_shadow_realtime_world_shadows` | `1` | - | - | `1` | - | enables rendering of shadows from world lights |
| `r_shadow_scissor` | `1` | - | - | `1` | - | constrains stencil shadows to the onscreen box that contains the maxmium extents of the light |
| `r_shadow_shadowmapping` | `1` | - | - | `1` | - | Enables soft shadows instead of stencil shadows |
| `r_shadow_shadowmapping_bias` | `0.03` | - | - | `0.03` | - | shadowmap bias parameter (this is multiplied by nearclip \* 1024 / lodsize) |
| `r_shadow_shadowmapping_bordersize` | - | - | - | `5` | - | shadowmap size bias for filtering |
| `r_shadow_shadowmapping_depthbits` | `16` | - | - | `24` | - | Shadowmap depth bits |
| `r_shadow_shadowmapping_filterquality` | - | - | - | `-1` | - | shadowmap filter modes |
| `r_shadow_shadowmapping_maxsize` | - | - | - | `512` | - | limit of shadowmap side size - can not be more than 1/8th of atlassize because lights store 6 sides (2x3 grid) and sometimes |
| `r_shadow_shadowmapping_minsize` | - | - | - | `32` | - | limit of shadowmap side size - must be at least r\_shadow\_shadowmapping\_bordersize+2 |
| `r_shadow_shadowmapping_nearclip` | `1` | - | - | `1` | - | shadowmap nearclip in world units |
| `r_shadow_shadowmapping_polygonfactor` | - | - | - | `2` | - | slope-dependent shadowmapping bias |
| `r_shadow_shadowmapping_polygonoffset` | - | - | - | `0` | - | constant shadowmapping bias |
| `r_shadow_shadowmapping_precision` | `1` | - | - | `1` | - | Scales the shadowmap detail level up or down |
| `r_shadow_shadowmapping_texturesize` | - | - | - | `8192` | - | size of shadowmap atlas texture - all shadowmaps are packed into this texture at frame start |
| `r_shadow_shadowmapping_useshadowsampler` | - | - | - | `1` | - | whether to use sampler2DShadow if available |
| `r_shadow_shadowmapping_vsdct` | - | - | - | `1` | - | enables use of virtual shadow depth cube texture |
| `r_shadow_sortsurfaces` | - | - | - | `1` | - | improve performance by sorting illuminated surfaces by texture |
| `r_shadow_usebihculling` | - | - | - | `1` | - | use BIH (Bounding Interval Hierarchy) for culling lit surfaces instead of BSP (Binary Space Partitioning) |
| `r_shadow_usenormalmap` | - | - | - | `1` | - | enables use of directional shading on lights |
| `r_shadows` | `0` | `0` | - | `0` | `0` | Draw basic blob shadows underneath entities without using realtime lighting |
| `r_shadows_castfrombmodels` | - | - | - | `0` | - | do cast shadows from bmodels |
| `r_shadows_darken` | - | - | - | `0.5` | - | how much shadowed areas will be darkened |
| `r_shadows_drawafterrtlighting` | - | - | - | `0` | - | draw fake shadows AFTER realtime lightning is drawn |
| `r_shadows_fakedistance` | `1024` | - | - | - | - | The radius to use for fake shadows |
| `r_shadows_focus` | `0 0 0` | - | - | `0 0 0` | - | Offset for the center of the fake-shadows volume |
| `r_shadows_shadowmapbias` | - | - | - | `-1` | - | sets shadowmap bias for fake shadows |
| `r_shadows_shadowmapscale` | - | - | - | `0.25` | - | higher values increase shadowmap quality at a cost of area covered (multiply global shadowmap precision) for fake shadows |
| `r_shadows_throwdirection` | `0 0 -1` | - | - | `0 0 -1` | - | The direction to throw the fake shadows in |
| `r_shadows_throwdistance` | - | - | - | `500` | - | how far to cast shadows from models |
| `r_sun_colour` | `0 0 0` | - | - | - | - | Specifies the colour of sunlight that appears in the form of crepuscular rays |
| `r_sun_dir` | `0.2 0.5 0.8` | - | - | - | - | Specifies the direction that crepusular rays appear along |

## Water, sky and fog

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `gl_fogblue` | - | - | - | `0.3` | - | nehahra fog color blue value (for Nehahra compatibility only) |
| `gl_fogdensity` | - | - | - | `0.25` | - | nehahra fog density (recommend values below 0.1) (for Nehahra compatibility only) |
| `gl_fogenable` | - | - | - | `0` | - | nehahra fog enable (for Nehahra compatibility only) |
| `gl_fogend` | - | - | - | `0` | - | nehahra fog end distance (for Nehahra compatibility only) |
| `gl_foggreen` | - | - | - | `0.3` | - | nehahra fog color green value (for Nehahra compatibility only) |
| `gl_fogred` | - | - | - | `0.3` | - | nehahra fog color red value (for Nehahra compatibility only) |
| `gl_fogstart` | - | - | - | `0` | - | nehahra fog start distance (for Nehahra compatibility only) |
| `gl_skyboxdist` | `0` | - | - | - | - | The distance of the skybox |
| `gl_skyclip` | - | - | - | `4608` | - | nehahra farclip distance - the real fog end (for Nehahra compatibility only) |
| `r_brokenturbbias` | - | `1` | - | - | - | Ignore the texture offsets of water, as QuakeSpasm does |
| `r_fastsky` | `0` | `0` | `0` | - | `0` | A plain sky |
| `r_flow_quake` | - | - | - | - | `0` | Clouds and liquids move as in Quake's own renderer |
| `r_fastskycolour` | `0` | - | - | - | - |  |
| `r_fastturb` | `0` | - | - | - | - |  |
| `r_fastturbcolour` | `0.1 0.2 0.3` | - | - | - | - | The colour to use for water surfaces draw with r\_waterstyle 0 |
| `r_fog_clear` | - | - | - | `1` | - | clears renderbuffer with fog color before render starts |
| `r_fog_cullentities` | `1` | - | - | - | - | 0: Never cull entities by fog |
| `r_fog_exp2` | `1` | - | - | `0` | - | Expresses how fog fades with distance |
| `r_fog_linear` | `0` | - | - | - | - | 0: Use Exp/Exp2 fog |
| `r_fog_permutation` | `1` | - | - | - | - | Renders fog using a material permutation |
| `r_lavaalpha` | "" | `0` | `0` | - | `0` | How solid lava is |
| `r_lavastyle` | `1` | - | - | - | - | See r\_waterstyle, but affects only lava |
| `r_nolightdir` | `0` | - | - | - | - |  |
| `r_novis` | `0` | `0` | `0` | `0` | `0` | Draw what isn't visible from here too |
| `r_oldskyleaf` | - | `0` | `0` | - | - | Count the sky as visible, as old engines did |
| `r_sky` | - | - | - | `1` | - | enables sky rendering (black otherwise) |
| `r_sky_quality` | - | `12` | - | - | - | How finely the sky is cut |
| `r_sky_scissor` | - | - | - | `1` | - | limit rendering of sky to approximately the area of the sky surfaces |
| `r_skyalpha` | - | `1` | `1` | - | - | How solid the front layer of the sky is |
| `r_skybox` | "" | - | - | - | - |  |
| `r_skycloudalpha` | `1` | - | - | - | - | Controls how opaque the front layer of legacy scrolling skies should be |
| `r_skyfog` | `0.5` | `0.5` | `0.5` | - | `0.5` | This controls an alpha-blend value for fog on skyboxes, cumulative with regular fog alpha |
| `r_skyscroll1` | - | - | - | `1` | - | speed at which upper clouds layer scrolls in quake sky |
| `r_skyscroll2` | - | - | - | `2` | - | speed at which lower clouds layer scrolls in quake sky |
| `r_skywind` | - | - | `1` | - | - | How strongly a skybox moves |
| `r_slimealpha` | "" | `0` | `0` | - | `0` | How solid slime is |
| `r_slimestyle` | "" | - | - | - | - | See r\_waterstyle, but affects only slime |
| `r_telealpha` | "" | `0` | `0` | - | `0` | How solid teleporters are |
| `r_telestyle` | `1` | - | - | - | - | See r\_waterstyle, but affects only teleporters |
| `r_water` | - | - | - | `0` | - | whether to use reflections and refraction on water surfaces (note |
| `r_water_cameraentitiesonly` | - | - | - | `0` | - | whether to only show QC-defined reflections/refractions (typically used for camera- or portal-like effects) |
| `r_water_clippingplanebias` | - | - | - | `1` | - | a rather technical setting which avoids black pixels around water edges |
| `r_water_hideplayer` | - | - | - | `0` | - | if set to 1 then player will be hidden in refraction views, if set to 2 then player will also be hidden in reflection views, |
| `r_water_lowquality` | - | - | - | `0` | - | special option to accelerate water rendering |
| `r_water_reflectdistort` | - | - | - | `0.01` | - | how much water reflections shimmer |
| `r_water_refractdistort` | - | - | - | `0.01` | - | how much water refractions shimmer |
| `r_water_resolutionmultiplier` | - | - | - | `0.5` | - | multiplier for screen resolution when rendering refracted/reflected scenes, 1 is full quality, lower values are faster |
| `r_water_scissormode` | - | - | - | `3` | - | scissor (1) or cull (2) or both (3) water renders |
| `r_wateralpha` | `1` | `1` | `1` | `1` | `1` | How solid water is |
| `r_waterscroll` | - | - | - | `1` | - | makes water scroll around, value controls how much |
| `r_waterstyle` | `1` | - | - | - | - | Changes how water, and teleporters are drawn |
| `r_waterwarp` | `1` | `1` | `1` | `1` | `1` | Enables fullscreen warp, preferably via glsl |

## Models and maps

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `cl_nolerp` | `0` | `0` | `0` | `0` | - | Disables interpolation |
| `cl_nolerp_netquake` | `0` | - | - | - | - | Disables interpolation when connected to an NQ server |
| `external_ents` | - | `1` | `1` | - | - | Read a level's `.ent` file |
| `external_vis` | - | `1` | `1` | - | `1` | Read a level's `.vis` file |
| `gl_smoothmodels` | - | `1` | - | - | - | Shade models smoothly |
| `map_autoopenportals` | `0` | - | - | - | - | When set to 1, force-opens all area portals |
| `map_checks` | - | - | `0` | - | - | Warnings for those who make levels |
| `map_noareas` | `0` | - | - | - | - |  |
| `map_noCurves` | `0` | - | - | - | - |  |
| `mod_alias_force_animated` | - | - | - | "" | - | if set to an non-empty string, overrides the is-animated flag of any alias models (for benchmarking) |
| `mod_alias_supporttagscale` | - | - | - | `1` | - | support scaling factors in bone/tag attachment matrices as supported by MD3 |
| `mod_bsp_portalize` | - | - | - | `0` | - | enables portal generation from BSP tree (takes a minute or more and GBs of memory when loading a complex map), used by |
| `mod_external_vis` | `1` | - | - | - | - | Attempt to load .vis patches for quake maps, allowing transparent water to work properly |
| `mod_generatelightmaps_borderpixels` | - | - | - | `2` | - | extra space around polygons to prevent sampling artifacts |
| `mod_generatelightmaps_gridradius` | - | - | - | `64` | - | sampling area around each lightgrid cell center |
| `mod_generatelightmaps_gridsamples` | - | - | - | `64` | - | number of shadow tests done per lightgrid cell |
| `mod_generatelightmaps_lightmapradius` | - | - | - | `16` | - | sampling area around each lightmap pixel |
| `mod_generatelightmaps_lightmapsamples` | - | - | - | `16` | - | number of shadow tests done per lightmap pixel |
| `mod_generatelightmaps_texturesize` | - | - | - | `1024` | - | size of lightmap textures |
| `mod_generatelightmaps_unitspersample` | - | - | - | `8` | - | lightmap resolution |
| `mod_generatelightmaps_vertexradius` | - | - | - | `16` | - | sampling area around each vertex |
| `mod_generatelightmaps_vertexsamples` | - | - | - | `16` | - | number of shadow tests done per vertex |
| `mod_h2holey_bugged` | `0` | - | - | - | - | Hexen2's holey-model flag uses index 0 as transparent (and additionally 255 in gl, due to a bug) |
| `mod_halftexel` | `1` | - | - | - | - | Offset texture coords by a half-texel, for compatibility with glquake and the majority of engine forks |
| `mod_ignorelmscale` | - | `0` | - | - | - | Ignore the lightmap scale that a level asks for |
| `mod_loadmappackages` | `1` | - | - | - | - | Load additional content embedded within bsp files |
| `mod_map_lights` | `0` | - | - | - | - | Calculates lighting on brushes/patches |
| `mod_map_texscale` | `1` | - | - | - | - | Defines the scale of texture texels |
| `mod_md3flags` | `1` | - | - | - | - | The flags field of md3s was never officially defined |
| `mod_md5_singleanimation` | `1` | - | - | - | - | When loading an md5mesh file, also attempt to load an .md5anim file, and unpack it into individual poses |
| `mod_menu` | `Mod Menu` | - | - | - | - |  |
| `mod_nomipmap` | `0` | - | - | - | - | Disables the use of mipmaps on quake1 mdls, consistent with its original software renderer |
| `mod_noshader_default_offsetmapping` | - | - | - | `1` | - | use offsetmapping by default on all surfaces that are not using q3 shader files |
| `mod_obj_orientation` | `1` | - | - | `1` | - | Controls how the model's axis are interpreted |
| `mod_precache` | `1` | - | - | - | - | Controls when models are loaded |
| `mod_q1bsp_polygoncollisions` | - | - | - | `0` | - | disables use of precomputed cliphulls and instead collides with polygons (uses Bounding Interval Hierarchy optimizations) |
| `mod_q1bsp_traceoutofsolid` | - | - | - | `1` | - | enables tracebox to move an entity that's stuck in solid brushwork out to empty space, 1 matches FTEQW and QSS and is required |
| `mod_q1bsp_zero_hullsize_cutoff` | - | - | - | `3` | - | bboxes with an X dimension smaller than this will use the smallest cliphull (0x0x0) instead of being rounded up to the player |
| `mod_q2bsp_littransparentsurfaces` | - | - | - | `0` | - | allows lighting on rain in 3v3gloom3 and other cases of transparent surfaces that have lightmaps that were ignored by quake2 |
| `mod_q3bsp_curves_collisions` | - | - | - | `1` | - | enables collisions with curves (SLOW) |
| `mod_q3bsp_curves_subdivisions_maxtess` | - | - | - | `1024` | - | maximum number of subdivisions for collision purposes (prevents curves beyond a certain detail level, limits smoothing) |
| `mod_q3bsp_curves_subdivisions_maxvertices` | - | - | - | `4225` | - | maximum vertices allowed per subdivided curve for collision purposes |
| `mod_q3bsp_curves_subdivisions_mintess` | - | - | - | `0` | - | minimum number of subdivisions for collision purposes (values above 0 will smooth curves that don't need it) |
| `mod_q3bsp_curves_subdivisions_tolerance` | - | - | - | `15` | - | maximum error tolerance on curve subdivision for collision purposes (usually a larger error tolerance than for rendering) |
| `mod_q3bsp_lightgrid_bsp_surfaces` | - | - | - | `0` | - | apply lightgrid lighting to bsp models other than the world rather than using their lightmaps (experimental/debug tool) |
| `mod_q3bsp_lightgrid_texture` | - | - | - | `1` | - | directly apply the lightgrid as a global texture rather than only reading it at the entity origin |
| `mod_q3bsp_lightgrid_world_surfaces` | - | - | - | `0` | - | apply lightgrid lighting to the world bsp geometry rather than using lightmaps (experimental/debug tool) |
| `mod_q3bsp_lightmapmergepower` | - | - | - | `4` | - | merges the quake3 128x128 lightmap textures into larger lightmap group textures to speed up rendering, 1 = 256x256, 2 = |
| `mod_q3bsp_nolightmaps` | - | - | - | `0` | - | do not load lightmaps in Q3BSP maps (to save video RAM, but be warned |
| `mod_q3bsp_optimizedtraceline` | - | - | - | `1` | - | whether to use optimized traceline code for line traces (as opposed to tracebox code) |
| `mod_q3bsp_sRGBlightmaps` | - | - | - | `0` | - | treat lightmaps from Q3 maps as sRGB when vid\_sRGB is active |
| `mod_q3bsp_tracelineofsight_brushes` | - | - | - | `0` | - | enables culling of entities behind detail brushes, curves, etc |
| `mod_q3shader_default_offsetmapping` | - | - | - | `1` | - | use offsetmapping by default on all surfaces that are using q3 shader files |
| `mod_q3shader_default_offsetmapping_bias` | - | - | - | `0` | - | default bias used for offsetmapping |
| `mod_q3shader_default_offsetmapping_scale` | - | - | - | `1` | - | default scale used for offsetmapping |
| `mod_q3shader_default_polygonfactor` | - | - | - | `0` | - | biases depth values of 'polygonoffset' shaders to prevent z-fighting artifacts |
| `mod_q3shader_default_polygonoffset` | - | - | - | `-2` | - | biases depth values of 'polygonoffset' shaders to prevent z-fighting artifacts |
| `mod_q3shader_default_refractive_index` | - | - | - | `1.33` | - | angle of refraction specified as n to apply when a photon is refracted, example values are |
| `mod_q3shader_force_addalpha` | - | - | - | `0` | - | treat GL\_ONE GL\_ONE (or add) blendfunc as GL\_SRC\_ALPHA GL\_ONE for compatibility with older DarkPlaces releases |
| `mod_q3shader_force_terrain_alphaflag` | - | - | - | `0` | - | for multilayered terrain shaders force TEXF\_ALPHA flag on both layers |
| `mod_recalculatenodeboxes` | - | - | - | `1` | - | enables use of generated node bounding boxes based on BSP tree portal reconstruction, rather than the node boxes supplied by |
| `mod_terrain_ambient` | `0.5` | - | - | - | - | Proportion of ambient light |
| `mod_terrain_defaulttexture` | "" | - | - | - | - | Newly created terrain tiles will use this texture |
| `mod_terrain_networked` | `0` | - | - | - | - | Terrain edits are networked |
| `mod_terrain_savever` | "" | - | - | - | - | Which terrain section version to write if terrain was edited |
| `mod_terrain_shadow_dist` | `2048` | - | - | - | - | How far rays should be cast in order to look for occlusing geometry |
| `mod_terrain_shadows` | `0` | - | - | - | - | Cast rays to determine whether parts of the terrain should be in shadow |
| `mod_terrain_sundir` | `0.4 0.7 2` | - | - | - | - | The direction of the sun (vector will be normalised) |
| `mod_warnmodels` | `1` | - | - | - | - | Warn if any models failed to load |
| `physics_ode` | - | - | - | `0` | - | run ODE physics (VERY experimental and potentially buggy) |
| `physics_ode_allowconvex` | - | - | - | `0` | - | allow usage of Convex Hull primitive type on trimeshes that have custom 'collisionconvex' mesh |
| `physics_ode_autodisable` | - | - | - | `1` | - | automatic disabling of objects which dont move for long period of time, makes object stacking a lot faster |
| `physics_ode_autodisable_steps` | - | - | - | `10` | - | how many steps object should be dormant to be autodisabled |
| `physics_ode_autodisable_threshold_angular` | - | - | - | `6` | - | body will be disabled if it's angular move below this value |
| `physics_ode_autodisable_threshold_linear` | - | - | - | `0.6` | - | body will be disabled if it's linear move below this value |
| `physics_ode_autodisable_threshold_samples` | - | - | - | `5` | - | average threshold with this number of samples |
| `physics_ode_autodisable_time` | - | - | - | `0` | - | how many seconds object should be dormant to be autodisabled |
| `physics_ode_constantstep` | - | - | - | `0` | - | use constant step instead of variable step which tends to increase stability, if set to 1 uses sys\_ticrate, instead uses it's |
| `physics_ode_contact_cfm` | - | - | - | `0` | - | contact solver cfm parameter - Constraint Force Mixing (see ODE User Guide) |
| `physics_ode_contact_erp` | - | - | - | `0.96` | - | contact solver erp parameter - Error Restitution Percent (see ODE User Guide) |
| `physics_ode_contact_maxpoints` | - | - | - | `16` | - | maximal number of contact points between 2 objects, higher = stable (and slower), can be up to 32 |
| `physics_ode_contact_mu` | - | - | - | `1` | - | contact solver mu parameter - friction pyramid approximation 1 (see ODE User Guide) |
| `physics_ode_contactsurfacelayer` | - | - | - | `1` | - | allows objects to overlap this many units to reduce jitter |
| `physics_ode_iterationsperframe` | - | - | - | `1` | - | divisor for time step, runs multiple physics steps per frame |
| `physics_ode_movelimit` | - | - | - | `0.5` | - | clamp velocity if a single move would exceed this percentage of object thickness, to prevent flying through walls, be aware |
| `physics_ode_printstats` | - | - | - | `0` | - | print ODE stats each frame |
| `physics_ode_quadtree_depth` | - | - | - | `5` | - | desired subdivision level of quadtree culling space |
| `physics_ode_spinlimit` | - | - | - | `10000` | - | reset spin velocity if it gets too large |
| `physics_ode_trick_fixnan` | - | - | - | `1` | - | engine trick that checks and fixes NaN velocity/origin/angles on objects, a value of 2 makes console prints on each fix |
| `physics_ode_world_cfm` | - | - | - | `-1` | - | world solver cfm parameter - Constraint Force Mixing (see ODE User Guide); not touched when -1 |
| `physics_ode_world_damping` | - | - | - | `1` | - | enabled damping scale (see ODE User Guide), this scales all damping values, be aware that behavior depends of step type |
| `physics_ode_world_damping_angular` | - | - | - | `0.05` | - | world angular damping scale (see ODE User Guide); use defaults when set to -1 |
| `physics_ode_world_damping_angular_threshold` | - | - | - | `0.1` | - | world angular damping threshold (see ODE User Guide); use defaults when set to -1 |
| `physics_ode_world_damping_linear` | - | - | - | `0.01` | - | world linear damping scale (see ODE User Guide); use defaults when set to -1 |
| `physics_ode_world_damping_linear_threshold` | - | - | - | `0.1` | - | world linear damping threshold (see ODE User Guide); use defaults when set to -1 |
| `physics_ode_world_erp` | - | - | - | `-1` | - | world solver erp parameter - Error Restitution Percent (see ODE User Guide); use defaults when set to -1 |
| `physics_ode_world_gravitymod` | - | - | - | `1` | - | multiplies gravity got from sv\_gravity, this may be needed to tweak if strong damping is used |
| `physics_ode_worldstep_iterations` | - | - | - | `20` | - | parameter to dWorldQuickStep |
| `r_enhancedmodels` | - | - | `1` | - | `1` | Use MD5 models where there are any |
| `r_enhancedmodels_priority` | - | - | `md3,md5` | - | - | Which kind of replacement model comes first |
| `r_lerpimages` | - | - | - | `1` | - | bilinear filters images when scaling them up to power of 2 size (mode 1), looks better than glquake (mode 0) |
| `r_lerplightstyles` | - | - | `1` | `0` | - | Lights change smoothly: 1 without sudden ones, 2 all |
| `r_lerpmodels` | - | `1` | `1` | `1` | `1` | Smooth steps between a model's frames |
| `r_lerpmove` | - | `1` | `1` | - | `1` | Smooth steps between places |
| `r_lerpmuzzlehack` | `1` | - | - | - | - |  |
| `r_lerpsprites` | - | - | - | `0` | - | enables animation smoothing on sprites |
| `r_max_gpu_bones` | "" | - | - | - | - | Specifies the maximum number of bones that can be handled on the GPU |
| `r_meshpitch` | `1` | - | - | - | - | Specifies the direction of the pitch angle on mesh models formats, also affects gamecode, so do not change from its default |
| `r_noaliasshadows` | `0` | - | - | - | - |  |
| `r_nolerp` | `0` | - | - | - | - |  |
| `r_nolerp_list` | "" | `progs/flame.mdl,progs/flame2.md...` | `progs/flame.mdl,progs/flame2.md...` | `progs/v_nail.mdl,progs/v_nail2....` | `progs/flame.mdl,progs/flame2.md...` | Models in this list will not interpolate |
| `r_replacemodels` | `md3 md2 md5mesh` | "" | - | - | - | A list of filename extensions to attempt to use instead of mdl |
| `sv_mapcheck` | `1` | - | - | - | - |  |

## The window and the renderer

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `2dz` | `256` | - | - | - | - |  |
| `_vid_renderer_opts` | "" | - | - | - | - | The possible video renderer apis, in "value" "description" pairs, for gamecode to read |
| `apple_mouse_noaccel` | - | - | - | `1` | - | disables mouse acceleration while DarkPlaces is active |
| `brightness` | `0.0` | - | - | - | - | Brightness is how much 'white' to add to each and every pixel on the screen |
| `capturecodec` | set by the build | - | - | - | - | `"the compression/encoding codec to use |
| `capturedemoheight` | `0` | - | - | - | - | When using capturedemo, this specifies the height of the FBO image used |
| `capturedemowidth` | `0` | - | - | - | - | When using capturedemo, this specifies the width of the FBO image used |
| `capturedriver` | "" | - | - | - | - | The driver to use to capture the demo |
| `capturemessage` | "" | - | - | - | - |  |
| `capturerate` | `30` | - | - | - | - | The framerate of the video to capture |
| `capturesound` | `1` | - | - | - | - | Enables the capturing of game voice |
| `capturesoundbits` | `16` | - | - | - | - |  |
| `capturesoundchannels` | `2` | - | - | - | - |  |
| `capturethrottlesize` | `0` | - | - | - | - | If set, capturing will slow down significantly if there is less disk space available than this cvar (in mb) |
| `cl_capturevideo` | - | - | - | `0` | - | enables saving of video to a .avi file using uncompressed I420 colorspace and PCM audio, note that scr\_screenshot\_gammaboost |
| `cl_capturevideo_demo_stop` | - | - | - | `1` | - | automatically stops video recording when demo ends |
| `cl_capturevideo_fps` | - | - | - | `30` | - | how many frames per second to save (29.97 for NTSC, 30 for typical PC video, 15 can be useful) |
| `cl_capturevideo_framestep` | - | - | - | `1` | - | when set to n >= 1, render n frames to capture one (useful for motion blur like effects) |
| `cl_capturevideo_height` | - | - | - | `0` | - | scales all frames to this resolution before saving the video |
| `cl_capturevideo_nameformat` | - | - | - | `dpvideo` | - | prefix for saved videos (the date is encoded using strftime escapes) |
| `cl_capturevideo_number` | - | - | - | `1` | - | number to append to video filename, incremented each time a capture begins |
| `cl_capturevideo_ogg` | - | - | - | `1` | - | save captured video data as Ogg/Vorbis/Theora streams |
| `cl_capturevideo_ogg_theora_bitrate` | - | - | - | `-1` | - | video bitrate (45 to 2000 kbps), or -1 to use quality only; higher is better; setting both to -1 achieves unlimited quality |
| `cl_capturevideo_ogg_theora_keyframe_auto_threshold` | - | - | - | `80` | - | threshold for key frame decision (0 to 100) |
| `cl_capturevideo_ogg_theora_keyframe_bitrate_multiplier` | - | - | - | `1.5` | - | how much more bit rate to use for keyframes, specified as a factor of at least 1 |
| `cl_capturevideo_ogg_theora_keyframe_maxinterval` | - | - | - | `64` | - | maximum keyframe interval (1 to 1000) |
| `cl_capturevideo_ogg_theora_keyframe_mininterval` | - | - | - | `8` | - | minimum keyframe interval (1 to 1000) |
| `cl_capturevideo_ogg_theora_noise_sensitivity` | - | - | - | `1` | - | video noise sensitivity (0 to 6); lower is better |
| `cl_capturevideo_ogg_theora_quality` | - | - | - | `48` | - | video quality factor (0 to 63), or -1 to use bitrate only; higher is better; setting both to -1 achieves unlimited quality |
| `cl_capturevideo_ogg_theora_sharpness` | - | - | - | `0` | - | sharpness (0 to 2); lower is sharper |
| `cl_capturevideo_ogg_theora_vp3compat` | - | - | - | `1` | - | make VP3 compatible theora streams |
| `cl_capturevideo_ogg_vorbis_quality` | - | - | - | `3` | - | audio quality (-1 to 10); higher is better |
| `cl_capturevideo_printfps` | - | - | - | `1` | - | prints the frames per second captured in capturevideo (is only written to stdout and any log file, not to the console as that |
| `cl_capturevideo_realtime` | - | - | - | `0` | - | causes video saving to operate in realtime (mostly useful while playing, not while capturing demos), this can produce a much |
| `cl_capturevideo_width` | - | - | - | `0` | - | scales all frames to this resolution before saving the video |
| `cl_idlefps` | `60` | - | - | - | - | This is the maximum framerate to attain while idle/paused/unfocused |
| `cl_inactive` | - | - | - | - | `0` | Frames a second while another window is in front |
| `cl_maxfps` | `250` | `72` as `host_maxfps` | `250` as `host_maxfps` | `0` | `0` | The most frames in a second |
| `cl_maxfps_alwayssleep` | - | - | - | `0` | - | gives up some processing time to other applications each frame, value in milliseconds, disabled if a timedemo is running |
| `cl_maxfps_slop` | `3` | - | - | - | - | If a frame is delayed (eg because of poor system timer precision), this is how much sooner to pretend the frame happened (in |
| `cl_maxidlefps` | - | - | - | `20` | - | maximum fps cap when the game is not the active window (makes cpu time available to other programs |
| `cl_minfps` | - | - | - | `40` | - | minimum fps target - while the rendering performance is below this, it will drift toward lower quality |
| `cl_minfps_fade` | - | - | - | `1` | - | how fast the quality adapts to varying framerate |
| `cl_minfps_force` | - | - | - | `0` | - | also apply quality reductions in timedemo/capturevideo |
| `cl_minfps_qualityhysteresis` | - | - | - | `0.05` | - | reduce all quality increments by this to reduce flickering |
| `cl_minfps_qualitymax` | - | - | - | `1` | - | highest allowed drawdistance multiplier |
| `cl_minfps_qualitymin` | - | - | - | `0.25` | - | lowest allowed drawdistance multiplier |
| `cl_minfps_qualitymultiply` | - | - | - | `0.2` | - | multiplier for quality changes in quality change per second render time (1 assumes linearity of quality and render time) |
| `cl_minfps_qualitystepmax` | - | - | - | `0.1` | - | maximum quality change in a single frame |
| `cl_showtex` | - | - | - | `0` | - | shows the name of the texture on the crosshair (for map debugging) |
| `cl_video_brightness` | - | - | - | `1` | - | brightness of video, 1 = fullbright, 0.75 - 3/4 etc |
| `cl_video_fadein` | - | - | - | `0` | - | fading-from-black effect once video is started, in seconds |
| `cl_video_fadeout` | - | - | - | `0` | - | fading-to-black effect once video is ended, in seconds |
| `cl_video_keepaspectratio` | - | - | - | `0` | - | keeps aspect ratio of fullscreen videos, leaving black color on unfilled areas, a value of 2 let video to be stretched |
| `cl_video_libavw_minheight` | - | - | - | `0` | - | if videos height is lesser than minimal, thay will be upscaled |
| `cl_video_libavw_minwidth` | - | - | - | `0` | - | if videos width is lesser than minimal, thay will be upscaled |
| `cl_video_libavw_scaler` | - | - | - | `1` | - | selects a scaler for libavcode played videos |
| `cl_video_scale` | - | - | - | `1` | - | scale of video, 1 = fullscreen, 0.75 - 3/4 of screen etc |
| `cl_video_scale_vpos` | - | - | - | `0` | - | vertical align of scaled video, -1 is top, 1 is bottom |
| `cl_video_stipple` | - | - | - | `0` | - | draw interlacing-like effect on videos, similar to scr\_stipple but static and used only with video playing |
| `cl_video_subtitles` | - | - | - | `0` | - | show subtitles for videos (if they are present) |
| `cl_video_subtitles_lines` | - | - | - | `4` | - | how many lines to occupy for subtitles |
| `cl_video_subtitles_textsize` | - | - | - | `16` | - | textsize for subtitles |
| `cl_yieldcpu` | `1` | - | - | - | - | Attempt to yield between frames |
| `contrast` | `1.0` | `1` | `1` | - | `1.3` | Scales colour values linearly to make your screen easier to see |
| `d3d_hlsl` | `1` | - | - | - | - |  |
| `gamma` | `1.0` | `1` | `1` | - | `0.7` | Controls how bright the screen is |
| `gl_affinemodels` | `0` | `0` | - | - | - | Use affine texture sampling for models |
| `gl_ati_truform_type` | `1` | - | - | - | - |  |
| `gl_blacklist_debug_glsl` | `0` | - | - | - | - |  |
| `gl_blacklist_generatemipmap` | `1` | - | - | - | - | Self-generate mipmaps, instead of letting the graphics driver do it |
| `gl_blacklist_invariant` | `0` | - | - | - | - |  |
| `gl_blacklist_mesa_glsl` | `1` | - | - | - | - |  |
| `gl_blacklist_mesa_invariant` | `1` | - | - | - | - |  |
| `gl_blacklist_texture_compression` | `0` | - | - | - | - | When enabled, blocks recognition of all compressed-texture formats |
| `gl_blend2d` | `1` | - | - | - | - |  |
| `gl_blendsprites` | `0` | - | - | - | - | Specifies how sprites are blended |
| `gl_compress` | `0` | - | - | - | - | Enable automatic texture compression even for textures which are not pre-compressed |
| `gl_compress_textures` | - | - | `0` | - | - | Compress textures on the card |
| `gl_cull` | - | `1` | - | - | - | Skip the backs of polygons |
| `gl_debug` | - | - | - | `0` | - | enables OpenGL 4.3 debug output, 0 = off, 1 = HIGH severity only, 2 = also MEDIUM severity, 3 = also LOW severity messages |
| `gl_deferred_light_targets` | `2 3` | - | - | - | - | Deferred Rendering |
| `gl_deferred_pre_depth` | `0` | - | - | - | - | Deferred Rendering |
| `gl_deferred_pre_targets` | `1` | - | - | - | - | Deferred Rendering |
| `gl_dither` | `1` | - | - | - | - |  |
| `gl_driver` | "" | - | - | - | - | Specifies the graphics driver name to load |
| `gl_finish` | `0` | `0` | `0` | `0` | - | Wait for the card after each frame |
| `gl_font` | "" | - | - | - | - | Specifies the font file to use |
| `gl_immutable_buffers` | `1` | - | - | - | - | Controls whether to use immutable GPU memory allocations for static OpenGL vertex buffers |
| `gl_immutable_textures` | `1` | - | - | - | - | Controls whether to use immutable GPU memory allocations for OpenGL textures |
| `gl_info_driver` | - | - | - | "" | - | name of driver library (opengl32.dll, libGL.so.1, or whatever) |
| `gl_info_extensions` | - | - | - | "" | - | indicates extension list found by engine, space separated |
| `gl_info_renderer` | - | - | - | "" | - | indicates graphics chip model and other information |
| `gl_info_vendor` | - | - | - | "" | - | indicates brand of graphics chip |
| `gl_info_version` | - | - | - | "" | - | indicates version of current renderer |
| `gl_lateswap` | `0` | - | - | - | - |  |
| `gl_lerpimages` | `1` | - | - | - | - | Enables smoother resampling for images which are not power-of-two, when the drivers do not support non-power-of-two textures |
| `gl_lightmap_average` | `0` | - | - | - | - | Determine lightmap values based upon the center of the polygon |
| `gl_lightmap_nearest` | `0` | - | - | - | - | Use nearest sampling for lightmaps |
| `gl_lightmaps` | - | - | - | `0` | - | draws only lightmaps, no texture (for level designers), a value of 2 keeps normalmap shading |
| `gl_load24bit` | `1` | `1` | - | - | - | Load textures in full colour |
| `gl_lodbias` | - | - | `auto` | - | - | Sharper or softer textures far away |
| `gl_max_lightmapsize` | - | - | - | `512` | - | maximum allowed texture size for lightmap textures, use larger values to improve rendering speed, as long as there is enough |
| `gl_max_size` | `8192` | `0` | `0` | `2048` | - | Specifies the maximum texture size that the engine may use |
| `gl_maxdist` | `0` | `16384` as `gl_farclip` | `65536` as `gl_farclip` | - | `65536` as `gl_farclip`, for mods to read | How far you can see |
| `gl_menutint_shader` | `1` | - | - | - | - | Controls the use of GLSL to desaturate the background when drawing the menu, like quake's dos software renderer used to do |
| `gl_mindist` | `1` | - | - | - | - | Distance to the near clip plane |
| `gl_motionblur` | `0` | - | - | - | - |  |
| `gl_motionblurscale` | `1` | - | - | - | - |  |
| `gl_nocolors` | `0` | `0` | `0` | - | - | Ignores player colours and skins, reducing texture memory usage at the cost of not knowing whether you're killing your team mates |
| `gl_nohwblend` | `1` | - | - | - | - | If 1, don't use hardware gamma ramps for transient effects that change each frame (does not affect long-term effects like |
| `gl_outline` | `0` | - | - | - | - | Draw some stylised outlines |
| `gl_outline_width` | `2` | - | - | - | - | The width of those outlines |
| `gl_paranoid` | - | - | - | `0` | - | enables OpenGL error checking and other tests |
| `gl_pbolightmaps` | `1` | - | - | - | - | Controls whether to use PBOs for streaming lightmap updates |
| `gl_picmip` | `0` | `0` | `0` | `0` | `0` | Reduce world/model texture sizes by some exponential factor |
| `gl_picmip2d` | `0` | - | - | - | - | Reduce hud/menu texture sizes by some exponential factor |
| `gl_picmip_other` | `0` | - | - | `0` | - | Effectively added to gl\_picmip for the purposes of model textures |
| `gl_picmip_sprites` | `0` | - | - | `0` | - | Effectively added to gl\_picmip for the purposes of sprite textures |
| `gl_picmip_world` | `0` | - | - | `0` | - | Effectively added to gl\_picmip for the purposes of world textures |
| `gl_playermip` | - | `0` | `0` | - | - | Make players' skins coarser |
| `gl_printcheckerror` | - | - | - | `0` | - | prints all OpenGL error checks, useful to identify location of driver crashes |
| `gl_screenangle` | `0` | - | - | - | - |  |
| `gl_shadeq1_name` | `*` | - | - | - | - | Rename all surfaces from quake1 bsps using this pattern for the purposes of shader names |
| `gl_shaftlight` | `0.8` | - | - | - | - |  |
| `gl_simpleitems` | `0` | - | - | - | - | Replace models with simpler sprites |
| `gl_smoothcrosshair` | `1` | - | - | - | - |  |
| `gl_specular` | `0.3` | - | - | - | - | Multiplier for specular effects |
| `gl_specular_fallback` | `0.05` | - | - | - | - |  |
| `gl_specular_fallbackexp` | `1` | - | - | - | - |  |
| `gl_specular_power` | `32` | - | - | - | - |  |
| `gl_subdivide_size` | - | `128` | - | - | - | The size of the pieces that water is cut into |
| `gl_texture_anisotropy` | `4` | `1` | `8` | `1` | `1` | Allows for higher quality textures on surfaces that slope away from the camera (like the floor) |
| `gl_texturecompression` | - | - | - | `0` | - | whether to compress textures, a value of 0 disables compression (even if the individual cvars are 1), 1 enables fast (low |
| `gl_texturecompression_2d` | - | - | - | `0` | - | whether to compress 2d (hud/menu) textures other than the font |
| `gl_texturecompression_color` | - | - | - | `1` | - | whether to compress colormap (diffuse) textures |
| `gl_texturecompression_gloss` | - | - | - | `1` | - | whether to compress glossmap (specular) textures |
| `gl_texturecompression_glow` | - | - | - | `1` | - | whether to compress glowmap (luma) textures |
| `gl_texturecompression_lightcubemaps` | - | - | - | `1` | - | whether to compress light cubemaps (spotlights and other light projection images) |
| `gl_texturecompression_normal` | - | - | - | `0` | - | whether to compress normalmap (normalmap) textures |
| `gl_texturecompression_q3bspdeluxemaps` | - | - | - | `0` | - | whether to compress deluxemaps in q3bsp format levels (only levels compiled with q3map2 -deluxe have these) |
| `gl_texturecompression_q3bsplightmaps` | - | - | - | `0` | - | whether to compress lightmaps in q3bsp format levels |
| `gl_texturecompression_reflectmask` | - | - | - | `1` | - | whether to compress reflection cubemap masks (mask of which areas of the texture should reflect the generic shiny cubemap) |
| `gl_texturecompression_sky` | - | - | - | `0` | - | whether to compress sky textures |
| `gl_texturecompression_sprites` | - | - | - | `1` | - | whether to compress sprites |
| `gl_texturemode` | `GL_LINEAR_MIPMAP_LINEAR` | "" | "" | - | `nn` | `"Specifies how world/model textures appear |
| `gl_texturemode2d` | `GL_LINEAR` | - | - | - | - | Specifies how 2d images are sampled |
| `gl_workaround_ati_shadersource` | `1` | - | - | - | - | Work around ATI driver bugs in the glShaderSource function |
| `gl_zfix` | - | `0` | `1` | - | - | Stop doors and walls in one place from flickering |
| `r_alphasort` | - | - | `1` | - | - | Draw transparent things from far to near |
| `r_batch_debugdynamicvertexpath` | - | - | - | `0` | - | force the dynamic batching code path for debugging purposes |
| `r_batch_dynamicbuffer` | - | - | - | `0` | - | use vertex/index buffers for drawing dynamic and copytriangles batches |
| `r_batch_multidraw` | - | - | - | `1` | - | issue multiple glDrawElements calls when rendering a batch of surfaces with the same texture (otherwise the index data is |
| `r_batch_multidraw_mintriangles` | - | - | - | `0` | - | minimum number of triangles to activate multidraw path (copying small groups of triangles may be faster) |
| `r_bloom` | `0` | - | - | `0` | `1` | Enables bloom (light bleeding from bright objects) |
| `r_bloom_blur` | - | - | - | `4` | - | how large the glow is |
| `r_bloom_brighten` | - | - | - | `1` | - | how bright the glow is, after subtract/power |
| `r_bloom_colorexponent` | - | - | - | `1` | - | how exaggerated the glow is |
| `r_bloom_colorscale` | - | - | - | `1` | - | how bright the glow is |
| `r_bloom_colorsubtract` | - | - | - | `0.1` | - | reduces bloom colors by a certain amount |
| `r_bloom_downsize` | `0` | - | - | - | - | Technically more correct with a value of 1, but you probably won't notice |
| `r_bloom_filter` | `0.7 0.7 0.7` | - | - | - | - | Controls how bright the image must get before it will bloom (3 separate values, in RGB order) |
| `r_bloom_initialscale` | `1` | - | - | - | - | Initial scaling factor for bloom |
| `r_bloom_resolution` | - | - | - | `320` | - | what resolution to perform the bloom effect at (independent of screen resolution) |
| `r_bloom_retain` | `1` | - | - | - | - | How much of the regular scene to retain when bloom is active |
| `r_bloom_scenebrightness` | - | - | - | `1` | - | global rendering brightness when bloom is enabled |
| `r_bloom_size` | `4` | - | - | - | - | Target bloom kernel size (assuming a video width of 320) |
| `r_bluelight_colour` | `0.5 0.5 3.0 200` | - | - | - | - | The red, green, blue, radius values for EF\_BLUE effects (typically used for quad-damage in quakeworld) |
| `r_bouncysparks` | `1` | `1` | - | - | - | Enables particle interaction with world surfaces, allowing for bouncy particles, stains, and decals |
| `r_brightlight_colour` | `2.0 1.0 0.5 400` | - | - | - | - | The red, green, blue, radius values for EF\_BRIGHTLIGHT effects (unused in vanilla quake) |
| `r_buffermegs_index16` | - | - | - | `1` | - | index buffer size for one frame (16bit indices) |
| `r_buffermegs_index32` | - | - | - | `1` | - | index buffer size for one frame (32bit indices) |
| `r_buffermegs_uniform` | - | - | - | `0.25` | - | uniform buffer size for one frame |
| `r_buffermegs_vertex` | - | - | - | `4` | - | vertex buffer size for one frame |
| `r_celoutlines` | - | - | - | `0` | - | cartoon-style outlines (requires r\_shadow\_deferred) |
| `r_celshading` | - | - | - | `0` | - | cartoon-style light shading (OpenGL 2.x only) |
| `r_clear` | `0` | `1` as `gl_clear` | `1` as `gl_clear` | - | - | Clear the picture before each frame |
| `r_clearcolour` | `0.12 0.12 0.12` | `2` as `r_clearcolor` | `2` as `r_clearcolor` | - | - | The colour of the empty background |
| `r_clutter_density` | `0` | - | - | - | - | Scaler for clutter counts |
| `r_clutter_distance` | `1024` | - | - | - | - | Distance at which clutter will become invisible |
| `r_colorfringe` | - | - | - | `0` | - | Chromatic aberration |
| `r_colormap_palette` | - | - | - | `gfx/colormap_palette.lmp` | - | name of a palette lmp file to override the shirt/pants colors of player models |
| `r_cullentities_trace` | - | - | - | `1` | - | probabistically cull invisible entities |
| `r_cullentities_trace_delay` | - | - | - | `1` | - | number of seconds until the entity gets actually culled |
| `r_cullentities_trace_enlarge` | - | - | - | `0` | - | box enlargement for entity culling |
| `r_cullentities_trace_entityocclusion` | - | - | - | `1` | - | check for occluding entities such as doors, not just world hull |
| `r_cullentities_trace_expand` | - | - | - | `0` | - | box expanded by this many units for entity culling |
| `r_cullentities_trace_eyejitter` | - | - | - | `16` | - | randomly offset rays from the eye by this much to reduce the odds of flickering |
| `r_cullentities_trace_pad` | - | - | - | `8` | - | accept traces that hit within this many units of the box |
| `r_cullentities_trace_samples` | - | - | - | `2` | - | number of samples to test for entity culling (in addition to center sample) |
| `r_cullentities_trace_tempentitysamples` | - | - | - | `-1` | - | number of samples to test for entity culling of temp entities (including all CSQC entities), -1 disables trace culling on |
| `r_damageblur` | - | - | - | `0` | - | screen motionblur based on damage - value represents intensity, somewhere around 0.5 recommended - NOTE |
| `r_deformvertexes` | - | - | - | `1` | - | allows use of deformvertexes in shader files (can be turned off to check performance impact) |
| `r_depthfirst` | - | - | - | `0` | - | renders a depth-only version of the scene before normal rendering begins to eliminate overdraw, values |
| `r_dimlight_colour` | `2.0 1.0 0.5 200` | - | - | - | - | The red, green, blue, radius values for EF\_DIMLIGHT effects (used for quad+pent in vanilla quake) |
| `r_dither` | - | - | `1.0` | - | - | Hide steps between shades with a little noise |
| `r_dodgymiptex` | `1` | - | - | - | - | When enabled, this will force regeneration of mipmaps, discarding mips1-4 like glquake did |
| `r_dodgypcxfiles` | `0` | - | - | - | - | When enabled, this will ignore the palette stored within pcx files, for compatibility with quake2 |
| `r_dodgytgafiles` | `0` | - | - | - | - | Many old glquake engines had a buggy tga loader that ignored bottom-up flags |
| `r_draw2d` | - | - | - | `1` | - | draw 2D stuff (dangerous to turn off) |
| `r_drawdecals` | - | - | - | `1` | - | enables drawing of decals |
| `r_drawdecals_drawdistance` | - | - | - | `500` | - | decals further than drawdistance\*size will not be drawn |
| `r_draweffects` | - | - | - | `1` | - | renders temporary sprite effects |
| `r_drawentities` | `1` | `1` | `1` | `1` | `1` | Controls whether to draw entities or not |
| `r_drawexteriormodel` | - | - | - | `1` | - | draw your player model (e.g |
| `r_drawflame` | `1` | - | - | - | - | Set to -1 to disable ALL static entities |
| `r_drawflat` | `0` | `0` | - | - | - | Flat colours for textures |
| `r_drawfog` | - | - | - | `1` | - | allows one to disable fog rendering |
| `r_drawparticles` | - | - | - | `1` | - | enables drawing of particles |
| `r_drawparticles_drawdistance` | - | - | - | `2000` | - | particles further than drawdistance\*size will not be drawn |
| `r_drawparticles_nearclip_max` | - | - | - | `4` | - | particles closer than drawnearclip\_min will be faded |
| `r_drawparticles_nearclip_min` | - | - | - | `4` | - | particles closer than drawnearclip\_min will not be drawn |
| `r_drawportals` | - | - | - | `0` | - | shows portals (separating polygons) in world interior in quake1 maps |
| `r_drawworld` | - | `1` | `1` | `1` | `1` | Show the level itself |
| `r_farclip_base` | - | - | - | `65536` | - | farclip (furthest visible distance) for rendering when r\_useinfinitefarclip is 0 |
| `r_farclip_world` | - | - | - | `2` | - | adds map size to farclip multiplied by this value |
| `r_fb_bmodels` | `1` | - | - | - | - | Enables loading lumas on the map, as well as any external bsp models |
| `r_fb_models` | `1` | - | - | - | - | Enables the use of lumas on models |
| `r_fixtrans_auto` | - | - | - | `0` | - | automatically fixtrans textures (when set to 2, it also saves the fixed versions to a fixtrans directory) |
| `r_floorcolour` | `64 64 128` | - | - | - | - |  |
| `r_font_always_reload` | - | - | - | `0` | - | reload a font even given the same loadfont command |
| `r_font_antialias` | - | - | - | `1` | - | 0 = monochrome, 1 = grey |
| `r_font_compress` | - | - | - | `0` | - | use texture compression on font textures to save video memory |
| `r_font_disable_freetype` | - | - | - | `0` | - | disable freetype support for fonts entirely |
| `r_font_disable_incmaps` | - | - | - | `0` | - | always to load a full glyph map for individual unmapped character, even when it will mean extreme resources waste |
| `r_font_diskcache` | - | - | - | `0` | - | [deprecated, not effective] save font textures to disk for future loading rather than generating them every time |
| `r_font_hinting` | - | - | - | `3` | - | 0 = no hinting, 1 = light autohinting, 2 = full autohinting, 3 = full hinting |
| `r_font_kerning` | - | - | - | `1` | - | Use kerning if available |
| `r_font_linear` | `1` | - | - | - | - |  |
| `r_font_nonpoweroftwo` | - | - | - | `1` | - | use nonpoweroftwo textures for font (saves memory, potentially slower) |
| `r_font_postprocess_blur` | - | - | - | `0` | - | font blur amount |
| `r_font_postprocess_mono` | `0` | - | - | - | - | Disables anti-aliasing on fonts |
| `r_font_postprocess_outline` | `0` | - | - | `0` | - | Controls the number of pixels of dark borders to use around fonts |
| `r_font_postprocess_shadow_x` | - | - | - | `0` | - | font shadow X shift amount, applied during outlining |
| `r_font_postprocess_shadow_y` | - | - | - | `0` | - | font shadow Y shift amount, applied during outlining |
| `r_font_postprocess_shadow_z` | - | - | - | `0` | - | font shadow Z shift amount, applied during blurring |
| `r_font_size_snapping` | - | - | - | `1` | - | stick to good looking font sizes whenever possible - bad when the mod doesn't support it! |
| `r_forceprogramify` | `0` | - | - | - | - | Reduce the shader to a single texture, and then make stuff up about its mother |
| `r_framedatasize` | - | - | - | `0.5` | - | size of renderer data cache used during one frame (for skeletal animation caching, light processing, etc) |
| `r_fxaa` | `0` | - | - | `0` | - | Runs a post-procesing pass to strip the jaggies |
| `r_globalskin_count` | `10` | - | - | - | - | Specifies how many globalskins there are |
| `r_globalskin_first` | `100` | - | - | - | - | Specifies the first .skin value that is a global skin |
| `r_graphics` | `1` | - | - | - | - | Turning this off will result in ascii-style rendering |
| `r_greenlight_colour` | `0.5 3.0 0.5 200` | - | - | - | - | The red, green, blue, radius values for EF\_GREEN effects (rarely used) |
| `r_halfrate` | `0` | - | - | - | - | Use half-rate shading (where supported by gpu) |
| `r_ignoreentpvs` | `1` | - | - | - | - | Disables pvs culling of entities that have been submitted to the renderer |
| `r_ignoremapprefixes` | `0` | - | - | - | - | Ignores when textures were loaded from map-specific paths |
| `r_image_downloadsizelimit` | `131072` | - | - | - | - | The maximum allowed file size of images loaded from a web-based url |
| `r_imageextensions` | "" | - | - | - | - | The list of image file extensions which might exist on disk (note that this does not list all supported formats, only the |
| `r_keepimages` | `0` | - | - | - | - | Retain unused images in memory for slightly faster map loading |
| `r_labelsprites_roundtopixels` | - | - | - | `1` | - | try to make label sprites sharper by rounding their size to 0.5x or 1x and by rounding their position to whole pixels if possible |
| `r_labelsprites_scale` | - | - | - | `1` | - | global scale to apply to label sprites before conversion to HUD coordinates |
| `r_letterbox` | - | - | - | `0` | - | reduces vertical height of view to simulate a letterboxed movie effect (can be used by mods for cutscenes) |
| `r_litwater` | - | - | `1` | - | - | Light on water, where the level has it |
| `r_loadlit` | `1` | - | - | - | - | Whether to load lit files |
| `r_loadsurfenvmaps` | `1` | - | - | - | - | Load local reflection environment-maps, where available |
| `r_lockpvs` | - | - | - | `0` | - | disables pvs switching, allows you to walk around and inspect what is visible from a given location in the map (anything not |
| `r_lockvisibility` | - | - | - | `0` | - | disables visibility updates, allows you to walk around and inspect what is visible from a given viewpoint in the map (anything |
| `r_lodbias` | `0` | - | - | - | - | Biases the level-of-detail on models (for those that have lod) |
| `r_lodscale` | `5` | - | - | - | - | Scales the level-of-detail reduction on models (for those that have lod) |
| `r_menutint` | `0.68 0.4 0.13` | - | - | - | - |  |
| `r_meshroll` | `1` | - | - | - | - | Specifies the direction of the roll angle on mesh models formats, also affects gamecode, so do not change from its default |
| `r_mipnormalmaps` | - | - | - | `1` | - | mipmaps normalmaps (turning it off looks sharper but may have aliasing) |
| `r_mipskins` | - | - | - | `0` | - | mipmaps model skins so they render faster in the distance and do not display noise artifacts, can cause discoloration of skins |
| `r_mipsprites` | - | - | - | `1` | - | mipmaps sprites so they render faster in the distance and do not display noise artifacts |
| `r_mirroralpha` | `1` | - | - | - | - | Specifies how the default shader is generated for the 'window02\_1' texture |
| `r_motionblur` | - | - | - | `0` | - | screen motionblur - value represents intensity, somewhere around 0.5 recommended - NOTE |
| `r_motionblur_averaging` | - | - | - | `0.1` | - | sliding average reaction time for velocity (higher = slower adaption to change) |
| `r_motionblur_maxblur` | - | - | - | `0.9` | - | maxmimum amount of blur |
| `r_motionblur_minblur` | - | - | - | `0.5` | - | factor of blur to apply at all times (always have this amount of blur no matter what the other factors are) |
| `r_motionblur_mousefactor` | - | - | - | `2` | - | factoring in of mouse acceleration to the blur equation - the faster the player turns their mouse, the more blur they get |
| `r_motionblur_mousefactor_maxspeed` | - | - | - | `50` | - | upper value of mouse acceleration when it reaches the peak factor into blur equation |
| `r_motionblur_mousefactor_minspeed` | - | - | - | `0` | - | lower value of mouse acceleration when it starts to factor into blur equation |
| `r_motionblur_randomize` | - | - | - | `0.1` | - | randomizing coefficient to workaround ghosting |
| `r_motionblur_velocityfactor` | - | - | - | `1` | - | factoring in of player velocity to the blur equation - the faster the player moves around the map, the more blur they get |
| `r_motionblur_velocityfactor_maxspeed` | - | - | - | `800` | - | upper value of velocity when it reaches the peak factor into blur equation |
| `r_motionblur_velocityfactor_minspeed` | - | - | - | `400` | - | lower value of velocity when it starts to factor into blur equation |
| `r_nearclip` | - | - | - | `1` | - | distance from camera of nearclip plane |
| `r_nearest_2d` | - | - | - | `0` | - | use nearest filtering on all 2d textures (including conchars) |
| `r_nearest_conchars` | - | - | - | `0` | - | use nearest filtering on conchars texture |
| `r_netgraph` | `0` | - | - | - | - | Displays a graph of packet latency |
| `r_noframegrouplerp` | `0` | - | - | - | - |  |
| `r_norefresh` | `0` | `0` | `0` | - | - | Don't draw the level |
| `r_nosurftextures` | - | - | - | `0` | - | pretends there was no texture lump found in the q1bsp/hlbsp loading (useful for debugging this rare case) |
| `r_oit` | - | - | `1` | - | - | Blend transparent things right in any order |
| `r_overheadsprites_perspective` | - | - | - | `5` | - | fake perspective effect for SPR\_OVERHEAD sprites |
| `r_overheadsprites_pushback` | - | - | - | `15` | - | how far to pull the SPR\_OVERHEAD sprites toward the eye (used to avoid intersections with 3D models) |
| `r_overheadsprites_scalex` | - | - | - | `1` | - | additional scale for overhead sprites for x axis |
| `r_overheadsprites_scaley` | - | - | - | `1` | - | additional scale for overhead sprites for y axis |
| `r_picmipsprites` | - | - | - | `1` | - | make gl\_picmip affect sprites too (saves some graphics memory in sprite heavy games) (setting this to 0 is a shorthand for |
| `r_picmipworld` | - | - | - | `1` | - | whether gl\_picmip shall apply to world textures too (setting this to 0 is a shorthand for gl\_picmip\_world -9999999) |
| `r_polygonoffset_decals_factor` | - | - | - | `0` | - | biases depth values of decals to prevent z-fighting artifacts |
| `r_polygonoffset_decals_offset` | - | - | - | `-14` | - | biases depth values of decals to prevent z-fighting artifacts |
| `r_polygonoffset_shadowmap_factor` | `0.05` | - | - | - | - |  |
| `r_polygonoffset_shadowmap_offset` | `0` | - | - | - | - |  |
| `r_polygonoffset_stencil_factor` | `0.01` | - | - | - | - |  |
| `r_polygonoffset_stencil_offset` | `1` | - | - | - | - |  |
| `r_polygonoffset_submodel_factor` | `0` | - | - | `0` | - | z-fighting avoidance |
| `r_polygonoffset_submodel_map` | `e?m? r?m? hip?m?` | - | - | - | - | List of maps on which z-fighting reduction should be used |
| `r_polygonoffset_submodel_offset` | `0` | - | - | `14` | - | z-fighting avoidance |
| `r_portaldrawplanes` | `0` | - | - | - | - | Draw front and back planes in portals |
| `r_portalonly` | `0` | - | - | - | - | Don't draw things which are not portals |
| `r_portalrecursion` | `1` | - | - | - | - | The number of portals the camera is allowed to recurse through |
| `r_pos` | - | `0` | `0` | - | - | Print where you are |
| `r_postprocshader` | "" | - | - | - | - | Specifies a custom shader to use as a post-processing shader |
| `r_projection` | `0` | - | - | - | - | 0: regular perspective |
| `r_q1bsp_lightmap_updates_combine` | - | - | - | `2` | - | combine lightmap texture updates to make fewer glTexSubImage2D calls, modes |
| `r_q1bsp_lightmap_updates_enabled` | - | - | - | `1` | - | allow lightmaps to be updated on Q1BSP maps (don't turn this off except for debugging) |
| `r_q1bsp_lightmap_updates_hidden_surfaces` | - | - | - | `0` | - | update lightmaps on surfaces that are not visible, so that updates only occur on frames where lightstyles changed value |
| `r_q1bsp_skymasking` | - | - | - | `1` | - | allows sky polygons in quake1 maps to obscure other geometry |
| `r_q3bsp_renderskydepth` | - | - | - | `0` | - | draws sky depth masking in q3 maps (as in q1 maps), this means for example that sky polygons can hide other things |
| `r_redlight_colour` | `3.0 0.5 0.5 200` | - | - | - | - | The red, green, blue, radius values for EF\_RED effects (typically used for pentagram in quakeworld) |
| `r_refract_fbo` | `1` | - | - | - | - | Use an fbo for refraction |
| `r_refractreflect_scale` | `0.5` | - | - | - | - | Use a different scale for refraction and reflection texturemaps |
| `r_render` | - | - | - | `1` | - | enables rendering 3D views (you want this on!) |
| `r_renderscale` | `1` | - | - | - | `1` | Provides a way to enable subsampling or super-sampling |
| `r_rendertarget_debug` | - | - | - | `-1` | - | replaces the view with the contents of the specified render target (by number - note that these can fluctuate depending on scene) |
| `r_renderview` | - | - | - | `1` | - | enables rendering 3D views (you want this on!) |
| `r_scale` | - | `1` | `1` | - | - | Draw fewer pixels: 2 is half as many each way |
| `r_shaderblobs` | `0` | - | - | - | - | If enabled, can massively accelerate vid restarts / loading (especially with the d3d renderer) |
| `r_showbboxes` | `0` | `0` | `0` | `0` | `0` | Debugging. Shows bounding boxes |
| `r_showbboxes_client` | - | - | - | `0` | - | shows bounding boxes of clientside qc entities, value controls opacity scaling (1 = 10%, 10 = 100%) |
| `r_showbboxes_health` | - | - | `0` | - | - | Show boxes only of things with health (1) or without (-1) |
| `r_showbboxes_links` | - | - | `3` | - | - | Lines to what a thing is linked with: 1 to its targets, 2 to what targets it, 3 both |
| `r_showbboxes_targets` | - | - | `1` | - | - | Show boxes of a thing's targets |
| `r_showbboxes_think` | - | - | `0` | - | - | Show boxes only of things that will think (1) or never will (-1) |
| `r_showcollisionbrushes` | - | - | - | `0` | - | draws collision brushes in quake3 maps (mode 1), mode 2 disables rendering of world (trippy!) |
| `r_showcollisionbrushes_polygonfactor` | - | - | - | `-1` | - | expands outward the brush polygons a little bit, used to make collision brushes appear infront of walls |
| `r_showcollisionbrushes_polygonoffset` | - | - | - | `0` | - | nudges brush polygon depth in hardware depth units, used to make collision brushes appear infront of walls |
| `r_showdisabledepthtest` | - | - | - | `0` | - | disables depth testing on r\_show\* cvars, allowing you to see what hidden geometry the graphics card is processing |
| `r_showfields` | `0` | - | `0` | - | - | Debugging. Shows entity fields boxes (entity closest to crosshair) |
| `r_showfields_align` | - | - | `1` | - | - | Where the fields of the thing in view are shown: 0 at it, 1 in the corner |
| `r_showlighting` | - | - | - | `0` | - | shows areas lit by lights, useful for finding out why some areas of a map render slowly (bright orange = lots of passes = |
| `r_shownormals` | - | - | - | `0` | - | shows per-vertex surface normals and tangent vectors for bumpmapped lighting |
| `r_showoverdraw` | - | - | - | `0` | - | shows overlapping geometry |
| `r_showparticleedges` | - | - | - | `0` | - | renders a debug outline to show the polygon shape of each particle, for debugging rendering bugs with specific view types |
| `r_showshaders` | `0` | - | - | - | - | Debugging. Shows the name of the (worldmodel) shader being pointed to |
| `r_showskel` | - | - | `0` | - | - | Show the bones of models |
| `r_showspriteedges` | - | - | - | `0` | - | renders a debug outline to show the polygon shape of each sprite frame rendered (may be 2 or more in case of interpolated |
| `r_showsurfaces` | - | - | - | `0` | - | 1 shows surfaces as different colors, or a value of 3 shows an approximation to vertex or object color (for a very approximate |
| `r_showtris` | `0` | `0` | `0` | `0` | `0` | Developer feature where everything is drawn with wireframe over the top |
| `r_simd` | - | - | `1` | - | - | Use the processor's vector instructions |
| `r_skeletal_debugbone` | - | - | - | `-1` | - | development cvar for testing skeletal model code |
| `r_skeletal_debugbonecomponent` | - | - | - | `3` | - | development cvar for testing skeletal model code |
| `r_skeletal_debugbonevalue` | - | - | - | `100` | - | development cvar for testing skeletal model code |
| `r_skeletal_debugtranslatex` | - | - | - | `1` | - | development cvar for testing skeletal model code |
| `r_skeletal_debugtranslatey` | - | - | - | `1` | - | development cvar for testing skeletal model code |
| `r_skeletal_debugtranslatez` | - | - | - | `1` | - | development cvar for testing skeletal model code |
| `r_skeletal_use_sse` | - | - | - | `1` | - | use SSE for skeletal model animation |
| `r_smoothnormals_areaweighting` | - | - | - | `1` | - | uses significantly faster (and supposedly higher quality) area-weighted vertex normals and tangent vectors rather than summing |
| `r_softemu` | - | - | `0` | - | - | Look as Quake's software renderer did |
| `r_softemu_dither_screen` | - | - | `1.0` | - | - | How strongly the picture is dithered |
| `r_softemu_dither_texture` | - | - | `1.0` | - | - | How strongly textures are dithered |
| `r_softemu_lightmap_banding` | - | - | `-1` | - | - | Light in steps, as in software |
| `r_softemu_mdl_warp` | - | - | `-1` | - | - | Textures of models bend, as in software |
| `r_softemu_metric` | - | - | `-1` | - | - | How it picks the nearest colour of the palette |
| `r_softwarebanding` | `0` | - | - | - | - | Utilise the Quake colormap in order to emulate 8bit software rendering |
| `r_sortentities` | - | - | - | `0` | - | sort entities before drawing (might be faster) |
| `r_speeds` | `0` | `0` | `0` | `0` | `0` | Show what the renderer does |
| `r_speeds_graph` | - | - | - | `0` | - | display a graph of renderer statistics |
| `r_speeds_graph_filter_b` | - | - | - | `batch_triangles` | - | Blue - display the specified renderer statistic |
| `r_speeds_graph_filter_c` | - | - | - | `copytriangles_triangles` | - | Cyan - display the specified renderer statistic |
| `r_speeds_graph_filter_g` | - | - | - | `batch_batches` | - | Green - display the specified renderer statistic |
| `r_speeds_graph_filter_m` | - | - | - | `dynamic_triangles` | - | Magenta - display the specified renderer statistic |
| `r_speeds_graph_filter_o` | - | - | - | `animcache_shape_vertices` | - | Orange - display the specified renderer statistic |
| `r_speeds_graph_filter_r` | - | - | - | `timedelta` | - | Red - display the specified renderer statistic |
| `r_speeds_graph_filter_w` | - | - | - | `animcache_shade_vertices` | - | White - display the specified renderer statistic |
| `r_speeds_graph_filter_y` | - | - | - | `fast_triangles` | - | Yellow - display the specified renderer statistic |
| `r_speeds_graph_height` | - | - | - | `128` | - | size of graph |
| `r_speeds_graph_length` | - | - | - | `1024` | - | number of frames in statistics graph, can be from 4 to 8192 |
| `r_speeds_graph_maxdefault` | - | - | - | `100` | - | if the minimum and maximum observed values are closer than this, use this value as the graph range (keeps small numbers from |
| `r_speeds_graph_maxtimedelta` | - | - | - | `16667` | - | maximum timedelta to display in the graph (this value will be the top line) |
| `r_speeds_graph_seconds` | - | - | - | `2` | - | number of seconds in graph, can be from 0.1 to 120 |
| `r_speeds_graph_width` | - | - | - | `256` | - | size of graph |
| `r_speeds_graph_x` | - | - | - | `0` | - | position of graph |
| `r_speeds_graph_y` | - | - | - | `0` | - | position of graph |
| `r_sprite_backfacing` | `0` | - | - | - | - | Make oriented sprites face backwards relative to their orientation, for compat with q1 |
| `r_stereo` | - | `0` | - | - | - | Red and blue glasses: how far apart the eyes are |
| `r_stereo_angle` | - | - | - | `0` | - | separation angle of eyes (makes the views look different directions, as an example, 90 gives a 90 degree separation where the |
| `r_stereo_convergence` | `0` | - | - | - | - | Nudges the angle of each eye inwards when using stereoscopic rendering |
| `r_stereo_horizontal` | - | - | - | `0` | - | aspect skewed side by side view for special decoder/display hardware |
| `r_stereo_method` | `0` | - | - | - | - | Value 0 = Off. Value 1 = Attempt hardware acceleration |
| `r_stereo_redblue` | - | - | - | `0` | - | red/blue anaglyph stereo glasses (note |
| `r_stereo_redcyan` | - | - | - | `0` | - | red/cyan anaglyph stereo glasses, the kind given away at drive-in movies like Creature From The Black Lagoon In 3D |
| `r_stereo_redgreen` | - | - | - | `0` | - | red/green anaglyph stereo glasses (for those who don't mind yellow) |
| `r_stereo_separation` | `4` | - | - | `4` | - | How far apart your eyes are, in quake units |
| `r_stereo_sidebyside` | - | - | - | `0` | - | side by side views for those who can't afford glasses but can afford eye strain (note |
| `r_stereo_vertical` | - | - | - | `0` | - | aspect skewed top and bottom view for special decoder/display hardware |
| `r_stereodepth` | - | `128` | - | - | - | Red and blue glasses: where the eyes meet |
| `r_subdivisions` | `2` | - | - | - | - |  |
| `r_subdivisions_maxtess` | - | - | - | `1024` | - | maximum number of subdivisions (prevents curves beyond a certain detail level, limits smoothing) |
| `r_subdivisions_maxvertices` | - | - | - | `65536` | - | maximum vertices allowed per subdivided curve |
| `r_subdivisions_mintess` | - | - | - | `0` | - | minimum number of subdivisions (values above 0 will smooth curves that don't need it) |
| `r_subdivisions_tolerance` | - | - | - | `4` | - | maximum error tolerance on curve subdivision for rendering purposes (in other words, the curves will be given as many polygons |
| `r_tessellation` | `0` | - | - | - | - | Enables+controls the use of blinn tessellation on the fallback shader for meshes, equivelent to a shader with 'program |
| `r_tessellation_level` | `5` | - | - | - | - |  |
| `r_test` | - | - | - | `0` | - | internal development use only, leave it alone (usually does nothing anyway) |
| `r_textbrightness` | - | - | - | `0.25` | - | additional brightness for text color codes (0 keeps colors as is, 1 makes them all white) |
| `r_textcontrast` | - | - | - | `1.25` | - | additional contrast for text color codes (1 keeps colors as is, 0 makes them all black) |
| `r_textshadow` | - | - | - | `0` | - | draws a shadow on all text to improve readability (note |
| `r_texture_dds_load` | - | - | - | `0` | - | load compressed dds/filename.dds texture instead of filename.tga, if the file exists (requires driver support) |
| `r_texture_dds_load_alphamode` | - | - | - | `1` | - | 0: trust DDPF\_ALPHAPIXELS flag, 1 |
| `r_texture_dds_load_logfailure` | - | - | - | `0` | - | log missing DDS textures to ddstexturefailures.log, 0 |
| `r_texture_dds_save` | - | - | - | `0` | - | save compressed dds/filename.dds texture when filename.tga is loaded, so that it can be loaded instead next time |
| `r_texture_dds_swdecode` | - | - | - | `0` | - | 0: don't software decode DDS, 1 |
| `r_texture_jpeg_fastpicmip` | - | - | - | `1` | - | perform gl\_picmip during decompression for JPEG files (faster) |
| `r_torch` | `0` | - | - | - | - | Generate a dynamic light at the player's position |
| `r_track_sprites` | - | - | - | `1` | - | track SPR\_LABEL\* sprites by putting them as indicator at the screen border to rotate to |
| `r_track_sprites_flags` | - | - | - | `1` | - | 1: Rotate sprites accordingly, 2 |
| `r_track_sprites_scaleh` | - | - | - | `1` | - | height scaling of tracked sprites |
| `r_track_sprites_scalew` | - | - | - | `1` | - | width scaling of tracked sprites |
| `r_tracker_fadetime` | `1` | - | - | - | - | how long it takes for r\_tracker messages to fully fade once they start fading |
| `r_tracker_frags` | `0` | - | - | - | - | 0: like vanilla quake 1 |
| `r_tracker_lines` | `8` | - | - | - | - | number of r\_tracker messages to display |
| `r_tracker_time` | `4` | - | - | - | - | how long it takes for r\_tracker messages to start fading |
| `r_tracker_w` | `0.5` | - | - | - | - | width of the r\_tracker messages, as a fraction of the screen's width, eg 0.5 |
| `r_tracker_x` | `0.5` | - | - | - | - | left position of the r\_tracker messages, as a fraction of the screen's width, eg 0.5 |
| `r_tracker_y` | `0.333` | - | - | - | - | top position of the r\_tracker messages, as a fraction of the screen's height, eg 0.333 |
| `r_transparent` | - | - | - | `1` | - | allows use of transparent surfaces (can be turned off to check performance impact) |
| `r_transparent_alphatocoverage` | - | - | - | `1` | - | enables GL\_ALPHA\_TO\_COVERAGE antialiasing technique on alphablend and alphatest surfaces when using vid\_samples 2 or higher |
| `r_transparent_sortarraysize` | - | - | - | `4096` | - | number of distance-sorting layers |
| `r_transparent_sortmaxdist` | - | - | - | `32768` | - | upper distance limit for transparent sorting |
| `r_transparent_sortmindist` | - | - | - | `0` | - | lower distance limit for transparent sorting |
| `r_transparent_sortsurfacesbynearest` | - | - | - | `1` | - | sort entity and world surfaces by nearest point on bounding box instead of using the center of the bounding box, usually |
| `r_transparent_useplanardistance` | - | - | - | `0` | - | sort transparent meshes by distance from view plane rather than spherical distance to the chosen point |
| `r_transparentdepthmasking` | - | - | - | `0` | - | enables depth writes on transparent meshes whose materially is normally opaque, this prevents seeing the inside of a |
| `r_trippy` | - | - | - | `0` | - | easter egg |
| `r_usedepthtextures` | - | - | - | `1` | - | use depth texture instead of depth renderbuffer where possible, uses less video memory but may render slower (or faster) |
| `r_useinfinitefarclip` | - | - | - | `1` | - | enables use of a special kind of projection matrix that has an extremely large farclip |
| `r_useportalculling` | - | - | - | `1` | - | improve framerate with r\_novis 1 by using portal culling - still not as good as compiled visibility data in the map, but it |
| `r_usesurfaceculling` | - | - | - | `1` | - | skip off-screen surfaces (1 = cull surfaces if the map is likely to benefit, 2 = always cull surfaces) |
| `r_vertexdlights` | `0` | - | - | - | - | Determine model lighting with respect to nearby dlights |
| `r_vertexlight` | `0` | - | - | - | - | Hack loaded shaders to remove detail pass and lightmap sampling for faster rendering |
| `r_viewfbo` | - | - | - | `0` | - | enables use of an 8bit (1) or 16bit (2) or 32bit (3) per component float framebuffer render, which may be at a different |
| `r_viewpreselgun` | `0` | - | - | - | - | HACK: Display the preselected weaponmodel, instead of the current weaponmodel |
| `r_viewscale` | - | - | - | `1` | - | scaling factor for resolution of the fbo rendering method, must be > 0, can be above 1 for a costly antialiasing behavior, |
| `r_viewscale_fpsscaling` | - | - | - | `0` | - | change resolution based on framerate |
| `r_viewscale_fpsscaling_min` | - | - | - | `0.0625` | - | worst acceptable quality |
| `r_viewscale_fpsscaling_multiply` | - | - | - | `5` | - | adjust quality up or down by the frametime difference from 1.0/target, multiplied by this factor |
| `r_viewscale_fpsscaling_stepmax` | - | - | - | `1.00` | - | largest adjustment to hit the target framerate (this value prevents wild overshooting of the estimate) |
| `r_viewscale_fpsscaling_stepsize` | - | - | - | `0.01` | - | smallest adjustment to hit the target framerate (this value prevents minute oscillations) |
| `r_viewscale_fpsscaling_target` | - | - | - | `70` | - | desired framerate |
| `r_vis_trace` | - | - | - | `0` | - | test if each portal or leaf is visible using tracelines |
| `r_vis_trace_delay` | - | - | - | `1` | - | keep a portal visible for this many seconds |
| `r_vis_trace_enlarge` | - | - | - | `0` | - | make portal bounds bigger for tests by (1+this)\*size |
| `r_vis_trace_expand` | - | - | - | `0` | - | make portal bounds bigger for tests by this many units |
| `r_vis_trace_eyejitter` | - | - | - | `8` | - | use a random offset of this much on the start of each traceline |
| `r_vis_trace_pad` | - | - | - | `8` | - | accept traces that hit within this many units of the portal |
| `r_vis_trace_samples` | - | - | - | `1` | - | use this many randomly positioned tracelines each frame to refresh the visible timer |
| `r_vis_trace_surfaces` | - | - | - | `0` | - | also use tracelines to cull surfaces |
| `r_wallcolour` | `128 128 128` | - | - | - | - |  |
| `r_wireframe_smooth` | `0` | - | - | - | - |  |
| `showbrand` | - | - | - | `0` | - | shows gfx/brand.tga in a corner of the screen (different values select different positions, including centered) |
| `showram` | - | - | - | `1` | - | show ram icon if low on surface cache memory (not used) |
| `sw_fthreads` | `0` | - | - | - | - |  |
| `sw_interlace` | `0` | - | - | - | - |  |
| `sw_vthread` | `0` | - | - | - | - |  |
| `temp_useplaneclip` | `1` | - | - | - | - |  |
| `timedemo_screenshotframelist` | - | - | - | "" | - | when performing a timedemo, take screenshots of each frame in this space-separated list - example |
| `vid_baseheight` | "" | - | - | - | - | Specifies a mod's target height and used only when the 2d scale is not otherwise forced |
| `vid_bitsperpixel` | - | - | - | `32` | - | how many bits per pixel to render at (this is not currently configurable) |
| `vid_borderless` | - | `0` | `0` | `0` | - | A window without a frame |
| `vid_bpp` | `0` | `16` | - | - | - | The number of colour bits to request from the renedering context |
| `vid_depthbits` | `0` | - | - | - | - | The number of depth bits to request from the renedering context |
| `vid_desktopfullscreen` | - | `0` | `0` | `1` | - | Full screen at the desktop's size |
| `vid_desktopgamma` | `0` | - | - | - | - | Apply gamma ramps upon the desktop rather than the window |
| `vid_desktopsettings` | `0` | - | - | - | - | Ignore the values of vid\_width and vid\_height, and just use the same settings that are used for the desktop |
| `vid_devicename` | "" | - | - | - | - | Specifies which video device to try to use |
| `vid_display` | - | - | - | `0` | - | which monitor to render on, numbered from 0 (system default) |
| `vid_displayfrequency` | `0` | - | - | - | - |  |
| `vid_dpi_x` | `0` | - | - | - | - | For mods that need to determine the physical screen size (like with touchscreens) |
| `vid_dpi_y` | `0` | - | - | - | - | For mods that need to determine the physical screen size (like with touchscreens) |
| `vid_fsaamode` | - | - | `0` | - | - | 0 smooths edges, 1 all of the picture |
| `vid_fullscreen` | `0` | `0` | `0` | `1` | `0` | Fill the screen |
| `vid_gl_context_compatibility` | `1` | - | - | - | - | Requests an OpenGL context with fixed-function backwards compat |
| `vid_gl_context_debug` | `0` | - | - | - | - | Requests a debug opengl context |
| `vid_gl_context_es` | `0` | - | - | - | - | Requests an OpenGLES context |
| `vid_gl_context_forwardcompatible` | `0` | - | - | - | - | Requests an opengl context with no depricated features enabled |
| `vid_gl_context_noerror` | "" | - | - | - | - | Disables OpenGL's error checks for a small performance speedup |
| `vid_gl_context_robustness` | `1` | - | - | - | - | Attempt to enforce extra buffer protection in the gl driver, but can be slower with pre-gl3 hardware |
| `vid_gl_context_selfreset` | `1` | - | - | - | - | Upon hardware failure, have the engine create a new context instead of depending on the drivers to restore everything |
| `vid_gl_context_version` | "" | - | - | - | - | Specifies the version of OpenGL to try to create |
| `vid_grabkeyboard` | - | - | - | `0` | - | whether to grab the keyboard when mouse is active (prevents use of volume control keys, music player keys, etc on some keyboards) |
| `vid_hardwaregamma` | `1` | - | - | - | - | Use hardware gamma ramps |
| `vid_height` | `0` | `600` | `600` | `480` | `720` | The screen height to attempt to use, in physical pixels |
| `vid_ignore_taskbar` | - | - | - | `1` | - | in windowed mode, prevent the Windows taskbar and window borders from affecting the size and placement of the window |
| `vid_info_displaycount` | - | - | - | `1` | - | how many monitors are currently available, updated by hotplug events |
| `vid_minheight` | - | - | - | `0` | - | minimum vid\_height that is acceptable (to be set in default.cfg in mods) |
| `vid_minimize_on_focus_loss` | - | - | - | `0` | - | whether to minimize the fullscreen window if it loses focus (such as by alt+tab) |
| `vid_minsize` | `320 200` | - | - | - | - | Specifies a mod's minimum virtual size (to be set inside the mod's default.cfg file) |
| `vid_minwidth` | - | - | - | `0` | - | minimum vid\_width that is acceptable (to be set in default.cfg in mods) |
| `vid_mouse` | - | - | - | `1` | - | whether to use the mouse in windowed mode (fullscreen always does) |
| `vid_mouse_clickthrough` | - | - | - | `0` | - | mouse behavior in windowed mode |
| `vid_multisample` | `0` | `0` as `vid_fsaa` | `0` as `vid_fsaa` | - | `0` | Smooth edges, in samples |
| `vid_pixelheight` | - | - | - | `1` | - | adjusts vertical field of vision to account for non-square pixels (1280x1024 on a CRT monitor for example) |
| `vid_preservegamma` | `0` | - | - | - | - | Restore initial hardware gamma ramps when quitting |
| `vid_refreshrate` | - | `60` | `60` | `0` | - | The screen's rate |
| `vid_renderer` | "" | - | - | - | "" | Specifies which backend is used |
| `vid_resizable` | - | - | - | `1` | - | 0: window not resizable, 1 |
| `vid_samples` | - | - | - | `1` | - | how many anti-aliasing samples per pixel to request from the graphics driver (4 is recommended, 1 is faster) |
| `vid_saveresize` | - | - | `0` | - | - | Remember the size that a window was dragged to |
| `vid_srgb` | `0` | - | - | `0` | - | -1: Only the framebuffer should use sRGB colourspace, textures and colours will be assumed to be linear |
| `vid_sRGB_fallback` | - | - | - | `0` | - | do an approximate sRGB fallback if not properly supported by hardware (2 |
| `vid_stereobuffer` | - | - | - | `0` | - | enables 'quad-buffered' stereo rendering for stereo shutterglasses, HMD (head mounted display) devices, or polarized stereo |
| `vid_stick_mouse` | - | - | - | `0` | - | have the mouse stuck in the center of the screen |
| `vid_touchscreen` | - | - | - | `0` | - | Use touchscreen-style input (no mouse grab, track mouse motion only while button is down, screen areas for mimicing joystick |
| `vid_touchscreen_density` | - | - | - | `2.0` | - | Standard quantized screen density multiplier (see Android documentation for DisplayMetrics), similar values are given on iPhoneOS |
| `vid_touchscreen_outlinealpha` | - | - | - | `0` | - | opacity of touchscreen area outlines |
| `vid_touchscreen_overlayalpha` | - | - | - | `0.25` | - | opacity of touchscreen area icons |
| `vid_touchscreen_showkeyboard` | - | - | - | `0` | - | shows the platform's screen keyboard for text entry, can be set by csqc or menu qc if it wants to receive text input, does |
| `vid_touchscreen_supportshowkeyboard` | - | - | - | `0` | - | indicates if the platform supports a virtual keyboard |
| `vid_touchscreen_xdpi` | - | - | - | `300` | - | Horizontal DPI of the screen (only valid on Android currently) |
| `vid_touchscreen_ydpi` | - | - | - | `300` | - | Vertical DPI of the screen (only valid on Android currently) |
| `vid_triplebuffer` | `1` | `1` as `gl_triplebuffer` | `1` as `gl_triplebuffer` | - | - | Three buffers with vsync |
| `vid_vsync` | `1` | `0` | `0` | `0` | - | Wait for the screen |
| `vid_width` | `0` | `800` | `800` | `640` | `1152` | The screen width to attempt to use, in physical pixels |
| `vid_winthread` | "" | - | - | - | - | When enabled, window messages will be handled by a separate thread |
| `vid_wndalpha` | `1` | - | - | - | - | When running windowed, specifies the window's transparency level |
| `vidx_grabkeyboard` | `0` | - | - | - | - |  |
| `vk_amd_rasterization_order` | "" | - | - | - | - | Enables the use of relaxed rasterization ordering, for a small speedup at the minor risk of a little zfighting |
| `vk_busywait` | "" | - | - | - | - | Force busy waiting until the GPU finishes doing its thing |
| `vk_debug` | `0` | - | - | - | - | Register a debug handler to display driver/layer messages |
| `vk_dualqueue` | "" | - | - | - | - | Attempt to use a separate queue for presentation |
| `vk_ext_astc_decode_mode` | "" | - | - | - | - | Enables reducing texture cache sizes for LDR ASTC-compressed textures |
| `vk_khr_dedicated_allocation` | "" | - | - | - | - | Flag vulkan memory allocations as dedicated, where applicable |
| `vK_khr_fragment_shading_rate` | "" | - | - | - | - | Enables the use of variable shading rates |
| `vk_khr_get_memory_requirements2` | "" | - | - | - | - | Enable extended memory info querires |
| `vk_khr_push_descriptor` | "" | - | - | - | - | Enables better descriptor streaming |
| `vk_khr_ray_query` | "" | - | - | - | - | Required for the use of hardware raytraced shadows |
| `vk_stagingbuffers` | "" | - | - | - | - | Configures which dynamic buffers are copied into gpu memory for rendering, instead of reading from shared memory |
| `vk_submissionthread` | "" | - | - | - | - | Execute submits+presents on a thread dedicated to executing them |
| `vk_usememorypools` | "" | - | - | - | - | Allocates memory pools for sub allocations |
| `vk_waitfence` | "" | - | - | - | - | Waits on fences, instead of semaphores |
| `xr_enable` | `1` | - | - | - | - | WebXR configuration |
| `xr_metresize` | `26.24671916` | - | - | - | - | WebXR configuration |
| `xr_skipregularview` | `1` | - | - | - | - | WebXR configuration |

## Sound and music

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `bgm_extmusic` | - | `1` | `1` | - | - | Play music from files |
| `bgmtype` | - | - | - | - | `cd` | Hexen II: play recordings of its CD, or its MIDI music |
| `bgmvolume` | - | `1` | `1` | `1` | `0.3` | How loud the music is |
| `cdaudioinitialized` | - | - | - | `0` | - | indicates if CD Audio system is active |
| `cl_captions` | - | - | - | - | `0` | Say in words what sounds, and from where |
| `cl_sound_hknighthit` | - | - | - | `hknight/hit.wav` | - | sound to play during TE\_KNIGHTSPIKE (empty cvar disables sound) |
| `cl_sound_r_exp3` | - | - | - | `weapons/r_exp3.wav` | - | sound to play during TE\_EXPLOSION and related effects (empty cvar disables sound) |
| `cl_sound_ric1` | - | - | - | `weapons/ric1.wav` | - | sound to play with 5% chance during TE\_SPIKE/TE\_SUPERSPIKE (empty cvar disables sound) |
| `cl_sound_ric2` | - | - | - | `weapons/ric2.wav` | - | sound to play with 5% chance during TE\_SPIKE/TE\_SUPERSPIKE (empty cvar disables sound) |
| `cl_sound_ric3` | - | - | - | `weapons/ric3.wav` | - | sound to play with 10% chance during TE\_SPIKE/TE\_SUPERSPIKE (empty cvar disables sound) |
| `cl_sound_ric_gunshot` | - | - | - | `0` | - | specifies if and when the related cl\_sound\_ric and cl\_sound\_tink sounds apply to TE\_GUNSHOT/TE\_GUNSHOTQUAD, 0 = no sound, 1 = |
| `cl_sound_tink1` | - | - | - | `weapons/tink1.wav` | - | sound to play with 80% chance during TE\_SPIKE/TE\_SUPERSPIKE (empty cvar disables sound) |
| `cl_sound_wizardhit` | - | - | - | `wizard/hit.wav` | - | sound to play during TE\_WIZSPIKE (empty cvar disables sound) |
| `cl_staticsounds` | `1` | - | - | - | - |  |
| `cl_voip_autogain` | `0` | `0` | - | - | - | Attempts to normalize your voice levels to a standard level |
| `cl_voip_bitrate` | `3000` | `3000` | - | - | - | For codecs with non-specific bitrates, this specifies the target bitrate to use |
| `cl_voip_capturedevice` | "" | - | - | - | - |  |
| `cl_voip_capturingvol` | `0.5` | `0.5` | - | - | - | Volume multiplier applied while capturing, to avoid your audio from being heard by others |
| `cl_voip_codec` | "" | "" | - | - | - | 0: speex(@11khz) |
| `cl_voip_ducking` | `0.5` | `0.5` | - | - | - | Scales game audio by this much when someone is talking to you |
| `cl_voip_micamp` | `2` | `2` | - | - | - | Amplifies your microphone when using voip |
| `cl_voip_noisefilter` | `1` | `1` | - | - | - | Enable the use of the noise cancelation filter |
| `cl_voip_play` | `1` | `1` | - | - | - | Enables voip playback |
| `cl_voip_send` | `0` | `0` | - | - | - | Sends voice-over-ip data to the server whenever it is set |
| `cl_voip_showmeter` | `1` | `1` | - | - | - | Shows your speech volume above the standard hud |
| `cl_voip_test` | `0` | `0` | - | - | - | If 1, enables you to hear your own voice directly, bypassing the server and thus without networking latency, but is fine for |
| `cl_voip_vad_delay` | `0.3` | `0.3` | - | - | - | Keeps sending voice data for this many seconds after voice activation would normally stop |
| `cl_voip_vad_threshhold` | `15` | `15` | - | - | - | This is the threshhold for voice-activation-detection when sending voip data |
| `mastervolume` | `1` | - | - | `0.7` | - | Additional multiplier for all other sounds |
| `media_hijackwinamp` | `0` | - | - | - | - |  |
| `media_repeat` | `1` | - | - | - | - |  |
| `media_shuffle` | `1` | - | - | - | - |  |
| `music_fade` | `1` | - | - | - | - |  |
| `music_playlist_current0` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current1` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current2` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current3` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current4` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current5` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current6` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current7` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current8` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_current9` | - | - | - | `0` | - | current track index to play in list |
| `music_playlist_index` | `-1` | - | - | `-1` | - | selects which of the music\_playlist\_ variables is the active one, -1 disables playlists |
| `music_playlist_list0` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list1` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list2` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list3` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list4` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list5` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list6` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list7` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list8` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_list9` | - | - | - | "" | - | list of tracks to play |
| `music_playlist_random0` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random1` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random2` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random3` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random4` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random5` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random6` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random7` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random8` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_random9` | - | - | - | `0` | - | enables random play order if 1, 0 is sequential play |
| `music_playlist_sampleposition0` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition1` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition2` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition3` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition4` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition5` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition6` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition7` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition8` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `music_playlist_sampleposition9` | - | - | - | `-1` | - | resume position for track, -1 restarts every time |
| `musicvolume` | `0.3` | - | - | - | - | Volume level for background music |
| `nomusic` | - | - | - | - | `0` | Start without music |
| `nosound` | `0` | `0` | `0` | `0` | `0` | Start without sound |
| `s_al_debug` | `0` | - | - | - | - | Enables periodic checks for OpenAL errors |
| `s_al_disable` | `1` | - | - | - | - | 0: OpenAL works (generally as the highest priority) |
| `s_al_distancemodel` | `2` | - | - | - | - | Controls how sounds fade with distance |
| `s_al_dopplerfactor` | `1.0` | - | - | - | - | Multiplies the strength of doppler effects |
| `s_al_hrtf` | "" | - | - | - | - | Enables use of HRTF, and which HRTF table to use |
| `s_al_reference_distance` | `120` | - | - | - | - | This is the distance at which the sound is audiable with standard volume in the inverse distance models |
| `s_al_speedofsound` | `343.3` | - | - | - | - | Configures the speed of sound, in game units per second |
| `s_al_static_listener` | `0` | - | - | - | - |  |
| `s_al_use_reverb` | `1` | - | - | - | - | Controls whether reverb effects will be used |
| `s_al_velocityscale` | `1` | - | - | - | - | Rescales velocity values, before doppler can be calculated |
| `s_ambientfade` | `100` | `100` as `ambient_fade` | `100` as `ambient_fade` | `100` as `ambient_fade` | `100` as `ambient_fade` | How fast the sounds of water and wind come and go |
| `s_ambientlevel` | `0.3` | `0.3` as `ambient_level` | `0.3` as `ambient_level` | `0.3` as `ambient_level` | `0.3` as `ambient_level` | How loud the sounds of water and wind are |
| `s_bits` | `32` | - | - | - | - |  |
| `s_buffersize` | `0` | - | - | - | - |  |
| `s_device` | "" | - | - | - | - | This is the sound device(s) to use, in the form of driver:device |
| `s_doppler` | `0` | - | - | - | - | Enables doppler, with a multiplier for the scale |
| `s_doppler_max` | `2` | - | - | - | - | Highest allowed doppler scale, to avoid things getting too weird |
| `s_doppler_min` | `0.5` | - | - | - | - | Slowest allowed doppler scale |
| `s_eax` | `0` | - | - | - | - |  |
| `s_inactive` | `1` | - | - | - | `0` | Play sound while application is inactive (ie |
| `s_khz` | set by the build | - | - | - | - | Sound speed, in kilohertz |
| `s_linearresample` | `1` | - | - | - | `1` | 0 repeats the last value of a sound until the next, as Quake does |
| `s_linearresample_stream` | `0` | - | - | - | - |  |
| `s_loadas8bit` | `0` | `0` as `loadas8bit` | `0` as `loadas8bit` | - | - | Load sounds with 8 bits |
| `s_localvolume` | `1` | - | - | - | - | Sound level for sounds local or originating from the player such as firing and pain sounds |
| `s_mixahead` | `0.1` | `0.1` as `_snd_mixahead` | `0.1` as `_snd_mixahead` | `0.15` as `_snd_mixahead` | `0.05` | How many seconds of sound to mix ahead |
| `s_mixerthread` | `1` | - | - | - | - | When enabled sound mixing will be run on a separate thread |
| `s_noextraupdate` | `0` | `0` as `snd_noextraupdate` | `0` as `snd_noextraupdate` | - | - | Mix sound just once a frame |
| `s_nominaldistance` | `1000` | - | - | - | - | This cvar defines how far an attenuation=1 sound can be heard |
| `s_numspeakers` | `2` | - | - | - | - | `"Number of hardware audio channels to use |
| `s_precache` | `1` | `1` as `precache` | `1` as `precache` | - | - | Load all that a level needs at its start |
| `s_show` | `0` | `0` as `snd_show` | `0` as `snd_show` | `0` as `snd_show` | - | List the sounds that play |
| `s_swapstereo` | `0` | - | - | - | - |  |
| `snd_attenuation_decibel` | - | - | - | `0` | - | Decibel sound attenuation per sound radius distance |
| `snd_attenuation_exponent` | - | - | - | `1` | - | Exponent of (1-radius) in sound attenuation formula |
| `snd_bufferlength` | - | - | - | `20` | - | Desired length of the SDL2 audio buffer in milliseconds, smaller values reduce latency but can lead to underflow if the system |
| `snd_cdautopause` | - | - | - | `1` | - | pause the CD track while the game is paused |
| `snd_channel0volume` | - | - | - | `1` | - | volume multiplier of the auto-allocate entity channel |
| `snd_channel1volume` | - | - | - | `1` | - | volume multiplier of the 1st entity channel |
| `snd_channel2volume` | - | - | - | `1` | - | volume multiplier of the 2nd entity channel |
| `snd_channel3volume` | - | - | - | `1` | - | volume multiplier of the 3rd entity channel |
| `snd_channel4volume` | - | - | - | `1` | - | volume multiplier of the 4th entity channel |
| `snd_channel5volume` | - | - | - | `1` | - | volume multiplier of the 5th entity channel |
| `snd_channel6volume` | - | - | - | `1` | - | volume multiplier of the 6th entity channel |
| `snd_channel7volume` | - | - | - | `1` | - | volume multiplier of the 7th entity channel |
| `snd_channellayout` | - | - | - | `0` | - | channel layout. Can be 0 (auto - snd\_restart needed), 1 (standard layout), or 2 (ALSA layout) |
| `snd_channels` | - | - | - | `2` | - | number of channels for the sound output (2 for stereo; up to 8 supported for 3D sound) |
| `snd_csqcchannel0volume` | - | - | - | `1` | - | volume multiplier of the auto-allocate entity channel CSQC entities (DEPRECATED) |
| `snd_csqcchannel1volume` | - | - | - | `1` | - | volume multiplier of the 1st entity channel of CSQC entities (DEPRECATED) |
| `snd_csqcchannel2volume` | - | - | - | `1` | - | volume multiplier of the 2nd entity channel of CSQC entities (DEPRECATED) |
| `snd_csqcchannel3volume` | - | - | - | `1` | - | volume multiplier of the 3rd entity channel of CSQC entities (DEPRECATED) |
| `snd_csqcchannel4volume` | - | - | - | `1` | - | volume multiplier of the 4th entity channel of CSQC entities (DEPRECATED) |
| `snd_csqcchannel5volume` | - | - | - | `1` | - | volume multiplier of the 5th entity channel of CSQC entities (DEPRECATED) |
| `snd_csqcchannel6volume` | - | - | - | `1` | - | volume multiplier of the 6th entity channel of CSQC entities (DEPRECATED) |
| `snd_csqcchannel7volume` | - | - | - | `1` | - | volume multiplier of the 7th entity channel of CSQC entities (DEPRECATED) |
| `snd_entchannel0volume` | - | - | - | `1` | - | volume multiplier of the auto-allocate entity channel of regular entities (DEPRECATED) |
| `snd_entchannel1volume` | - | - | - | `1` | - | volume multiplier of the 1st entity channel of regular entities (DEPRECATED) |
| `snd_entchannel2volume` | - | - | - | `1` | - | volume multiplier of the 2nd entity channel of regular entities (DEPRECATED) |
| `snd_entchannel3volume` | - | - | - | `1` | - | volume multiplier of the 3rd entity channel of regular entities (DEPRECATED) |
| `snd_entchannel4volume` | - | - | - | `1` | - | volume multiplier of the 4th entity channel of regular entities (DEPRECATED) |
| `snd_entchannel5volume` | - | - | - | `1` | - | volume multiplier of the 5th entity channel of regular entities (DEPRECATED) |
| `snd_entchannel6volume` | - | - | - | `1` | - | volume multiplier of the 6th entity channel of regular entities (DEPRECATED) |
| `snd_entchannel7volume` | - | - | - | `1` | - | volume multiplier of the 7th entity channel of regular entities (DEPRECATED) |
| `snd_filterquality` | - | set by the build | `5` | - | - | How well sounds are resampled |
| `snd_identicalsoundrandomization_tics` | - | - | - | `0` | - | if nonzero, how many tics to limit sound randomization as defined by snd\_identicalsoundrandomization\_time |
| `snd_identicalsoundrandomization_time` | - | - | - | `0.1` | - | how much seconds to randomly skip (positive) or delay (negative) sounds when multiple identical sounds are started on the same |
| `snd_ignorecueloops` | `0` | - | - | - | - | Ignores cue commands in wav files, for q3 compat |
| `snd_ignoregamespeed` | `0` | - | - | - | - | When set, allows sounds to desynchronise with game time or demo speeds |
| `snd_initialized` | - | - | - | `0` | - | indicates the sound subsystem is active |
| `snd_loadasstereo` | `0` | - | - | - | - | Force mono sounds to load as if stereo ones, to waste memory |
| `snd_maxchannelvolume` | - | - | - | `10` | - | maximum volume of a single sound |
| `snd_mixspeed` | - | `44100` | `44100` | - | - | Samples a second that are mixed |
| `snd_mutewhenidle` | - | - | - | `1` | - | 1 disables sound output when game window is inactive, 2 disables it only when the window is minimised |
| `snd_playbackrate` | `1` | - | - | - | - | Debugging cvar that changes the playback rate of all new sounds |
| `snd_playerchannel0volume` | - | - | - | `1` | - | volume multiplier of the auto-allocate entity channel of player entities (DEPRECATED) |
| `snd_playerchannel1volume` | - | - | - | `1` | - | volume multiplier of the 1st entity channel of player entities (DEPRECATED) |
| `snd_playerchannel2volume` | - | - | - | `1` | - | volume multiplier of the 2nd entity channel of player entities (DEPRECATED) |
| `snd_playerchannel3volume` | - | - | - | `1` | - | volume multiplier of the 3rd entity channel of player entities (DEPRECATED) |
| `snd_playerchannel4volume` | - | - | - | `1` | - | volume multiplier of the 4th entity channel of player entities (DEPRECATED) |
| `snd_playerchannel5volume` | - | - | - | `1` | - | volume multiplier of the 5th entity channel of player entities (DEPRECATED) |
| `snd_playerchannel6volume` | - | - | - | `1` | - | volume multiplier of the 6th entity channel of player entities (DEPRECATED) |
| `snd_playerchannel7volume` | - | - | - | `1` | - | volume multiplier of the 7th entity channel of player entities (DEPRECATED) |
| `snd_precache` | - | - | - | `1` | - | loads sounds before they are used |
| `snd_softclip` | - | - | - | `0` | - | Use soft-clipping |
| `snd_soundradius` | - | - | - | `1200` | - | radius of weapon sounds and other standard sound effects (monster idle noises are half this radius and flickering light noises |
| `snd_spatialization_control` | - | - | - | `0` | - | enable spatialization control (headphone friendly mode) |
| `snd_spatialization_max` | - | - | - | `0.95` | - | maximum spatialization of sounds |
| `snd_spatialization_max_radius` | - | - | - | `100` | - | use maximum spatialization below this radius |
| `snd_spatialization_min` | - | - | - | `0.70` | - | minimum spatializazion of sounds |
| `snd_spatialization_min_radius` | - | - | - | `10000` | - | use minimum spatialization above to this radius |
| `snd_spatialization_occlusion` | - | - | - | `1` | - | enable occlusion testing on spatialized sounds, which simply quiets sounds that are blocked by the world; 1 enables PVS |
| `snd_spatialization_power` | - | - | - | `0` | - | exponent of the spatialization falloff curve (0 |
| `snd_spatialization_prologic` | - | - | - | `0` | - | use dolby prologic (I, II or IIx) encoding (snd\_channels must be 2) |
| `snd_spatialization_prologic_frontangle` | - | - | - | `30` | - | the angle between the front speakers and the center speaker |
| `snd_speed` | - | - | - | `48000` | - | sound output frequency, in hertz |
| `snd_startloopingsounds` | - | - | - | `1` | - | whether to start sounds that would loop (you want this to be 1); existing sounds are not affected |
| `snd_startnonloopingsounds` | - | - | - | `1` | - | whether to start sounds that would not loop (you want this to be 1); existing sounds are not affected |
| `snd_staticvolume` | - | - | - | `1` | - | volume of ambient sound effects (such as swampy sounds at the start of e1m2) |
| `snd_streaming` | - | - | - | `1` | - | enables keeping compressed ogg sound files compressed, decompressing them only as needed, otherwise they will be decompressed |
| `snd_streaming_length` | - | - | - | `1` | - | decompress sounds completely if they are less than this play time when snd\_streaming is 1 |
| `snd_swapstereo` | - | - | - | `0` | - | swaps left/right speakers for old ISA soundblaster cards |
| `snd_waterfx` | - | - | `1` | `1` | `1` | Muffle sounds under water |
| `snd_width` | - | - | - | `4` | - | sound output precision, in bytes - 1 = 8bit, 2 = 16bit, 4 = 32bit float |
| `snd_worldchannel0volume` | - | - | - | `1` | - | volume multiplier of the auto-allocate entity channel of the world entity (DEPRECATED) |
| `snd_worldchannel1volume` | - | - | - | `1` | - | volume multiplier of the 1st entity channel of the world entity (DEPRECATED) |
| `snd_worldchannel2volume` | - | - | - | `1` | - | volume multiplier of the 2nd entity channel of the world entity (DEPRECATED) |
| `snd_worldchannel3volume` | - | - | - | `1` | - | volume multiplier of the 3rd entity channel of the world entity (DEPRECATED) |
| `snd_worldchannel4volume` | - | - | - | `1` | - | volume multiplier of the 4th entity channel of the world entity (DEPRECATED) |
| `snd_worldchannel5volume` | - | - | - | `1` | - | volume multiplier of the 5th entity channel of the world entity (DEPRECATED) |
| `snd_worldchannel6volume` | - | - | - | `1` | - | volume multiplier of the 6th entity channel of the world entity (DEPRECATED) |
| `snd_worldchannel7volume` | - | - | - | `1` | - | volume multiplier of the 7th entity channel of the world entity (DEPRECATED) |
| `sndspeed` | - | `11025` | `11025` | - | - | Samples a second of loaded sounds |
| `sv_sound_land` | `demon/dland2.wav` | `demon/dland2.wav` | - | `demon/dland2.wav` | - | The sound of a monster that lands |
| `sv_sound_watersplash` | `misc/h2ohit1.wav` | `misc/h2ohit1.wav` | - | `misc/h2ohit1.wav` | - | The sound of a splash |
| `sv_voip` | `1` | `1` | - | - | - | Enable reception of voice packets |
| `sv_voip_echo` | `0` | `0` | - | - | - | Echo voice packets back to their sender, a debug/test setting |
| `sv_voip_record` | `0` | - | - | - | - | Record voicechat into mvds |
| `tts_mode` | `1` | - | - | - | - | Text to speech 0 |
| `volume` | `0.7` | `0.7` | `0.7` | `0.7` | `0.7` | Volume level for game sounds (does not affect music, voice, or cinematics) |
| `wasapi_buffersize` | `0.01` | - | - | - | - |  |
| `wasapi_exclusive` | `0` | - | - | - | - | When set, attempts to take exclusive control of the output device, to the detriment of other programs (causing errors or even |
| `wasapi_forcechannels` | `0` | - | - | - | - | Attempts to force snd\_numchannels instead of using the system's default channel count |
| `wasapi_forcerate` | `0` | - | - | - | - | Attempts to force snd\_khz instead of using the system's default channel count |

## Movement

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `cl_areagrid_link_SOLID_NOT` | - | - | - | `1` | - | set to 0 to prevent SOLID\_NOT entities from being linked to the area grid, and unlink any that are already linked (in the code |
| `cl_gameplayfix_nudgeoutofsolid_separation` | - | - | - | `0.03125` | - | keep objects this distance apart to prevent collision issues on seams |
| `cl_gameplayfix_soundsmovewithentities` | - | - | - | `1` | - | causes sounds made by lifts, players, projectiles, and any other entities, to move with the entity, so for example a rocket |
| `cl_lerp_driftbias` | `0` | - | - | - | - | Additional bias, can be set to a negative value to hold interpolation in the past |
| `cl_lerp_driftfrac` | `0` | - | - | - | - | Proportion of the latest time vs the older time to favour drifting towards |
| `cl_lerp_maxdistance` | `200` | - | - | - | - | Maximum distance that an entity may move between snapshots without being considered as having teleported |
| `cl_lerp_maxinterval` | `0.3` | - | - | - | - | Maximum interval between keyframes, in seconds |
| `cl_lerp_smooth` | `2` | - | - | - | - | If 2, will act as 1 when playing demos/singleplayer and otherwise act as if set to 0 (ie |
| `cl_lerpanim_maxdelta_framegroups` | - | - | - | `0.1` | - | maximum frame delta for smoothing between framegroups (when 0, one network frame) |
| `cl_lerpanim_maxdelta_server` | - | - | - | `0.1` | - | maximum frame delta for smoothing between server-controlled animation frames (when 0, one network frame) |
| `cl_lerpexcess` | - | - | - | `0` | - | maximum allowed lerp excess (hides, not fixes, some packet loss) |
| `cl_movement` | `1` | - | - | `0` | - | Specifies whether to send movement sequence info over DPP7 protocols (other protocols are unaffected) |
| `cl_movement_accelerate` | - | - | - | `10` | - | how fast you accelerate (should match sv\_accelerate) |
| `cl_movement_airaccel_qw` | - | - | - | `1` | - | ratio of QW-style air control as opposed to simple acceleration (reduces speed gain when zigzagging) (should match |
| `cl_movement_airaccel_sideways_friction` | - | - | - | `0` | - | anti-sideways movement stabilization (should match sv\_airaccel\_sideways\_friction); when &lt; 0, only so much friction is applied |
| `cl_movement_airaccelerate` | - | - | - | `-1` | - | how fast you accelerate while in the air (should match sv\_airaccelerate), if less than 0 the cl\_movement\_accelerate variable |
| `cl_movement_edgefriction` | - | - | - | `1` | - | how much to slow down when you may be about to fall off a ledge (should match edgefriction) |
| `cl_movement_friction` | - | - | - | `4` | - | how fast you slow down (should match sv\_friction) |
| `cl_movement_jumpvelocity` | - | - | - | `270` | - | how fast you move upward when you begin a jump (should match the quakec code) |
| `cl_movement_maxairspeed` | - | - | - | `30` | - | how fast you can move while in the air (should match sv\_maxairspeed) |
| `cl_movement_maxspeed` | - | - | - | `320` | - | how fast you can move (should match sv\_maxspeed) |
| `cl_movement_minping` | - | - | - | `0` | - | whether to use prediction when ping is lower than this value in milliseconds |
| `cl_movement_nettimeout` | - | - | - | `0.3` | - | stops predicting moves when server is lagging badly (avoids major performance problems), timeout in seconds |
| `cl_movement_replay` | - | - | - | `1` | - | use engine prediction |
| `cl_movement_stepheight` | - | - | - | `18` | - | how tall a step you can step in one instant (should match sv\_stepheight) |
| `cl_movement_stopspeed` | - | - | - | `100` | - | speed below which you will be slowed rapidly to a stop rather than sliding endlessly (should match sv\_stopspeed) |
| `cl_movement_track_canjump` | - | - | - | `1` | - | track if the player released the jump key between two jumps to decide if he is able to jump or not; when off, this causes some |
| `cl_movement_wallfriction` | - | - | - | `1` | - | how fast you slow down while sliding along a wall (should match sv\_wallfriction) |
| `cl_movement_wateraccelerate` | - | - | - | `-1` | - | how fast you accelerate while in water (should match sv\_wateraccelerate), if less than 0 the cl\_movement\_accelerate variable |
| `cl_movement_waterfriction` | - | - | - | `-1` | - | how fast you slow down (should match sv\_waterfriction), if less than 0 the cl\_movement\_friction variable is used instead |
| `cl_nopred` | `0` | `0` | - | `0` | `0` | Disables clientside movement prediction |
| `cl_predict_extrapolate` | "" | - | - | - | - | If 1, enables prediction based upon partial input frames which can change over time resulting in a swimmy feel but does not |
| `cl_predict_players` | `1` | - | - | - | - | Clear this cvar to see ents exactly how they are on the server |
| `cl_predict_players_frac` | `0.9` | - | - | - | - | How much of other players to predict |
| `cl_predict_weapons` | - | - | - | - | `1` | Your weapons [fire with the key](../playing/with-others.md#weapons-that-fire-at-once) in a game on another machine |
| `cl_predict_players_latency` | `1.0` | - | - | - | - | Push the player back according to your latency, to give a smooth consistent simulation of the server |
| `cl_predict_players_nudge` | `0.02` | - | - | - | - | An extra nudge of time, to cover video latency |
| `cl_predict_timenudge` | `0` | - | - | - | - | A debug feature |
| `cl_smoothviewheight` | - | - | - | `0` | - | time of the averaging to the viewheight value so that it creates a smooth transition |
| `collision_bih_fullrecursion` | - | - | - | `0` | - | debugging option to disable the bih recursion optimizations by iterating the entire tree |
| `collision_cache` | - | - | - | `1` | - | store results of collision traces for next frame to reuse if possible (optimization) |
| `collision_debug_tracelineasbox` | - | - | - | `0` | - | workaround for any bugs in Collision\_TraceLineBrushFloat by using Collision\_TraceBrushBrushFloat |
| `collision_extendmovelength` | - | - | - | `16` | - | internal bias on trace length to ensure detection of collisions within the collision\_impactnudge distance so that short moves |
| `collision_extendtraceboxlength` | - | - | - | `1` | - | internal bias for tracebox() qc builtin to account for collision\_impactnudge (this does not alter the final trace length) |
| `collision_extendtracelinelength` | - | - | - | `1` | - | internal bias for traceline() qc builtin to account for collision\_impactnudge (this does not alter the final trace length) |
| `collision_impactnudge` | - | - | - | `0.03125` | - | how much to back off from the impact |
| `collision_triangle_axialsides` | - | - | - | `1` | - | generate axially-aligned edge planes on triangles - otherwise use perpendicular edge planes |
| `collision_triangle_bevelsides` | - | - | - | `0` | - | generate sloped edge planes on triangles - if 0, see axialedgeplanes |
| `edgefriction` | - | `2` | `2` | `1` | `2` | More friction at a ledge |
| `pm_airstep` | "" | "" | - | - | - | Allows players to step up while jumping |
| `pm_autobunny` | "" | "" | - | - | - | Players will continue jumping without needing to release the jump button |
| `pm_bunnyfriction` | "" | `1` | - | - | - | Replicates NQ behaviour, ensuring that there's at least a frame of friction while jumping - friction is proportional to tick rate |
| `pm_bunnyspeedcap` | "" | "" | - | - | - | 0 or 1, ish. If the player is traveling faster than this speed while turning, their velocity will be gracefully reduced to |
| `pm_edgefriction` | "" | `2` | - | - | `2` as `edgefriction` | More friction at a ledge |
| `pm_flyfriction` | "" | "" | - | - | - | Amount of friction that applies in fly or 6dof mode |
| `pm_ktjump` | "" | "" | - | - | - | KTeams' way to jump, in prediction |
| `pm_noround` | `0` | - | - | - | - | Disables player prediction snapping, in a way that cannot be reliably predicted but may be needed to avoid map bugs |
| `pm_pground` | "" | "" | - | - | - | `"Use persisten onground state instead of recalculating every frame."CON\_WARNING"Do NOT use with nq mods, as most nq mods will |
| `pm_slidefix` | "" | `1` | - | - | - | Fixes an issue when walking down slopes (ie |
| `pm_slidyslopes` | "" | "" | - | - | - | Replicates NQ behaviour, where players will slowly slide down ramps |
| `pm_stepdown` | "" | "" | - | - | - | Causes physics to stick to the ground, instead of constantly losing traction while going down steps |
| `pm_stepheight` | "" | "" | - | - | - | `"If empty, the value "STRINGIFY(PM\_DEFAULTSTEPHEIGHT)" will be used instead |
| `pm_walljump` | "" | "" | - | - | - | Allows the player to bounce off walls while arborne |
| `pm_watersinkspeed` | "" | "" | - | - | - | This is the speed that players will sink at while inactive in water |
| `sv_accelerate` | `10` | `10` | `10` | `10` | `10` | How fast players speed up |
| `sv_aim` | `2` | `1` | `1` | `2` | `2` | The value should be cos(angle), where angle is the greatest allowed angle from which to deviate from the direction the shot |
| `sv_airaccel_qw` | - | - | - | `1` | - | ratio of QW-style air control as opposed to simple acceleration; when &lt; 0, the speed is clamped against the maximum allowed |
| `sv_airaccel_qw_stretchfactor` | - | - | - | `0` | - | when set, the maximum acceleration increase the player may get compared to forward-acceleration when strafejumping |
| `sv_airaccel_sideways_friction` | - | - | - | "" | - | anti-sideways movement stabilization (reduces speed gain when zigzagging); when &lt; 0, only so much friction is applied that |
| `sv_airaccelerate` | `0.7` | `0.7` | - | `-1` | - | How fast players speed up in the air |
| `sv_altnoclip` | - | `1` | `1` | - | - | `noclip` flies where you look |
| `sv_antilag` | "" | - | - | - | `1` | Attempt to backdate impacts to compensate for lag via the MOVE\_ANTILAG feature |
| `sv_antilag_frac` | "" | - | - | - | - |  |
| `sv_bigcoords` | `1` | - | - | - | - | Uses floats for coordinates instead of 16bit values |
| `sv_brokenmovetypes` | `0` | - | - | - | - | Emulate vanilla quakeworld by forcing MOVETYPE\_WALK on all players |
| `sv_cullplayers_trace` | "" | - | - | - | - | Attempt to cull player entities using tracelines as an anti-wallhack |
| `sv_friction` | `4` | `4` | `4` | `4` | `4` | How fast players slow down |
| `sv_gameplayfix_blowupfallenzombies` | `0` | - | - | `0` | - | Allow findradius to find non-solid entities |
| `sv_gameplayfix_bouncedownslopes` | - | `0` | - | - | - | Grenades bounce on slopes without their endless noise |
| `sv_gameplayfix_consistentplayerprethink` | - | - | - | `0` | - | improves fairness in multiplayer by running all PlayerPreThink functions (which fire weapons) before performing physics, then |
| `sv_gameplayfix_delayprojectiles` | - | - | - | `0` | - | causes entities to not move on the same frame they are spawned, meaning that projectiles wait until the next frame to perform |
| `sv_gameplayfix_downtracesupportsongroundflag` | - | - | - | `0` | - | prevents very short moves from clearing onground (which may make the player stick to the floor at high netfps), fixes |
| `sv_gameplayfix_droptofloorstartsolid` | `0` | - | - | `0` | - | When droptofloor fails, this causes a second attemp, but with traceline instead |
| `sv_gameplayfix_droptofloorstartsolid_nudgetocorrect` | - | - | - | `0` | - | tries to nudge stuck items and monsters out of walls before droptofloor is performed |
| `sv_gameplayfix_easierwaterjump` | - | - | - | `0` | - | changes water jumping to make it easier to get out of water (exactly like in QuakeWorld) |
| `sv_gameplayfix_elevators` | - | - | `2` | - | - | Players don't get stuck in lifts |
| `sv_gameplayfix_findradiusdistancetobox` | `0` | - | - | `0` | - | When 1, findradius checks to the nearest part of the entity instead of only its origin, making it find slightly more entities |
| `sv_gameplayfix_fixedcheckwatertransition` | - | - | - | `0` | - | fix two very stupid bugs in SV\_CheckWaterTransition when watertype is CONTENTS\_EMPTY (the bugs causes waterlevel to be 1 on |
| `sv_gameplayfix_gravityunaffectedbyticrate` | - | - | - | `0` | - | fix some ticrate issues in physics |
| `sv_gameplayfix_grenadebouncedownslopes` | `0` | - | - | `0` | `0` | MOVETYPE\_BOUNCE speeds are calculated relative to the impacted surface, instead of the vertical, reducing the chance of |
| `sv_gameplayfix_honest_tracelines` | `1` | - | - | - | - |  |
| `sv_gameplayfix_impactbeforeonground` | - | - | - | `0` | - | enables a bug from old DP versions in which entity .touch functions are called before FL\_ONGROUND is set when a collision is |
| `sv_gameplayfix_multiplethinks` | `1` | - | - | - | - | Enables multiple thinks per entity per frame so small nextthink times are accurate |
| `sv_gameplayfix_multiplethinksperframe` | - | - | - | `0` | - | allows entities to think more often than the server framerate, primarily useful for very high fire rate weapons |
| `sv_gameplayfix_noairborncorpse` | `0` | - | - | `0` | - | causes entities (corpses, items, etc) sitting ontop of moving entities (players) to fall when the moving entity (player) is no |
| `sv_gameplayfix_noairborncorpse_allowsuspendeditems` | - | - | - | `0` | - | causes entities sitting ontop of objects that are instantaneously remove to float in midair (special hack to allow a common |
| `sv_gameplayfix_nogravityonground` | - | - | - | `0` | - | turn off gravity when on ground (to get rid of sliding) |
| `sv_gameplayfix_nolinknonsolid` | `1` | - | - | - | - | When 0, setorigin et al will not link the entity into the collision nodes (which is faster, especially if you have a lot of |
| `sv_gameplayfix_nosquashentities` | - | - | - | `0` | - | Entity hitboxes will not be resized or disabled when they are crushed by movers, and will continue to be affected by movers |
| `sv_gameplayfix_nostepmoveonsteepslopes` | - | - | - | `0` | - | crude fix which prevents MOVETYPE\_STEP (not swimming or flying) to move on slopes whose angle is bigger than 45 degree |
| `sv_gameplayfix_nudgeoutofsolid` | - | - | - | `0` | - | attempts to fix physics errors where an object ended up in solid for some reason, smarter than sv\_gameplayfix\_unstick\* except |
| `sv_gameplayfix_nudgeoutofsolid_separation` | - | - | - | `0.03125` | - | keep objects this distance apart to prevent collision issues on seams |
| `sv_gameplayfix_q1bsptracelinereportstexture` | - | - | - | `0` | - | enables mods to get accurate trace\_texture results on q1bsp by using a surface-hitting traceline implementation rather than |
| `sv_gameplayfix_q2airaccelerate` | - | - | - | `0` | - | Quake2-style air acceleration |
| `sv_gameplayfix_random` | - | - | `1` | - | - | `random` never gives 0 or 1 |
| `sv_gameplayfix_setmodelrealbox` | `1` | `0` | - | `0` | - | Vanilla setmodel will setsize the entity to a hardcoded size for non-bsp models |
| `sv_gameplayfix_setmodelsize_qw` | `0` | - | - | - | - | The setmodel builtin will act as a setsize for QuakeWorld mods also |
| `sv_gameplayfix_slidemoveprojectiles` | - | - | - | `0` | - | allows MOVETYPE\_FLY/FLYMISSILE/TOSS/BOUNCE/BOUNCEMISSILE entities to finish their move in a frame even if they hit something, |
| `sv_gameplayfix_spawnbeforethinks` | `0` | `0` | - | - | - | Fixes an issue where player thinks (including Pre+Post) can be called before PutClientInServer |
| `sv_gameplayfix_stepdown` | `0` | - | - | `0` | - | Attempt to step down steps, instead of only up them |
| `sv_gameplayfix_stepmultipletimes` | - | - | - | `0` | - | applies step-up onto a ledge more than once in a single frame, when running quickly up stairs |
| `sv_gameplayfix_swiminbmodels` | - | - | - | `0` | - | causes pointcontents (used to determine if you are in a liquid) to check bmodel entities as well as the world model, so you |
| `sv_gameplayfix_trappedwithin` | `0` | - | - | - | - | Blocks further entity movement when an entity is already inside another entity |
| `sv_gameplayfix_unstickentities` | - | - | - | `0` | - | hack to check if entities are crossing world collision hull and try to move them to the right position |
| `sv_gameplayfix_unstickplayers` | - | - | - | `1` | - | big hack to try and fix the rare case of MOVETYPE\_WALK entities getting stuck in the world clipping hull |
| `sv_gameplayfix_upwardvelocityclearsongroundflag` | - | - | - | `0` | - | prevents monsters, items, and most other objects from being stuck to the floor when pushed around by damage, and other |
| `sv_gravity` | `800` | `800` | `800` | `800` | `800` | How fast things fall |
| `sv_jumpvelocity` | - | - | - | `270` | `270` | How high players jump, in prediction |
| `sv_maxaim` | - | - | - | - | `22` | How far aim help reaches, in degrees |
| `sv_maxairspeed` | - | - | - | `30` | `30` | The most speed that a player steers in the air |
| `sv_maxspeed` | `320` | `320` | `320` | `320` | `320` | The most speed of a player |
| `sv_maxtic` | `0.1` | - | - | - | - | The maximum interval between running physics frames |
| `sv_maxvelocity` | `10000` | `2000` | `2000` | `2000` | `2000` | The most speed of anything |
| `sv_mintic` | `0.013` | - | - | - | - | The minimum interval between running physics frames |
| `sv_nostep` | - | `0` | `0` | `0` | - | Players don't climb steps |
| `sv_nqplayerphysics` | `auto` | `1` | - | - | - | Disable player prediction and run NQ-style player physics instead |
| `sv_playerphysicsqc` | - | - | - | `1` | - | enables QuakeC function to override player physics |
| `sv_pushplayers` | `0` | - | - | - | - |  |
| `sv_spectatormaxspeed` | `500` | `500` | - | - | - | The most speed of a spectator |
| `sv_stepheight` | - | - | - | `18` | - | how high you can step up (TW\_SV\_STEPCONTROL extension) |
| `sv_stopspeed` | `100` | `100` | `100` | `100` | `100` | Below this speed, friction is at its strongest |
| `sv_wateraccelerate` | `10` | `10` | - | `-1` | - | How fast players speed up in water |
| `sv_waterfriction` | `4` | `4` | - | `-1` | - | How fast players slow down in water |

## The network and downloads

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `allow_download` | `1` | `1` | - | - | - | If 1, permits downloading |
| `allow_download_configs` | `0` | - | - | - | - | `"1 allows downloading of config files, either with the extension .cfg or in the subdir configs/ |
| `allow_download_copyrighted` | `0` | - | - | - | - | 0 blocks download of packages that are considered copyrighted |
| `allow_download_demos` | `1` | - | - | - | - | 0 blocks downloading of any file in the demos/ directory |
| `allow_download_locs` | `1` | - | - | - | - | 0 blocks downloading of any file in the locs/ directory |
| `allow_download_logs` | `0` | - | - | - | - | `"1 permits downloading files with the extension .log "CON\_ERROR"THIS IS DANGEROUS AS IT POTENTIALLY ALLOWS PEOPLE TO SEE |
| `allow_download_maps` | `1` | - | - | - | - | 0 blocks downloading of any file in the maps/ directory |
| `allow_download_models` | `1` | - | - | - | - | 0 blocks downloading of any file in the progs/ or models/ directory |
| `allow_download_other` | `0` | - | - | - | - | 0 blocks downloading of any file that was not covered by any of the directory download blocks |
| `allow_download_packages` | `1` | - | - | - | - | if 1, permits downloading files (from root directory or elsewhere) with known package extensions (eg |
| `allow_download_pakcontents` | `0` | - | - | - | - | 0: clients may not download non-map files within the server's packages |
| `allow_download_pakmaps` | `0` | - | - | - | - | 0: clients may not download map files within the server's packages |
| `allow_download_particles` | `1` | - | - | - | - | 0 blocks downloading of any file in the particles/ directory |
| `allow_download_refpackages` | `1` | - | - | - | - | If set to 1, packages that contain files needed during spawn functions will be become 'referenced' and automatically |
| `allow_download_root` | `0` | - | - | - | - | If set, enables downloading from the root of the gamedir (not the basedir) |
| `allow_download_skins` | `1` | - | - | - | - | 0 blocks downloading of any file in the skins/ directory |
| `allow_download_sounds` | `1` | - | - | - | - | 0 blocks downloading of any file in the sound/ directory |
| `allow_download_textures` | `1` | - | - | - | - | 0 blocks downloading of any file in the textures/ directory |
| `allow_download_wads` | `1` | - | - | - | - | 0 blocks downloading of any file in the wads/ directory, or is in the root directory with the extension .wad |
| `cl_c2sdupe` | `0` | - | - | - | - | Send duplicate copies of packets to the server |
| `cl_c2sImpulseBackup` | `3` | - | - | - | - | Prevents the cl\_c2spps setting from dropping redundant packets that contain impulses, in an attempt to keep impulses more |
| `cl_c2sMaxRedundancy` | `5` | - | - | - | - | This is the maximum number of input frames to send in each input packet |
| `cl_c2spps` | `0` | - | - | - | - | Reduces outgoing packet rates by dropping up to a third of outgoing packets |
| `cl_crypt_rcon` | `1` | - | - | - | - | Controls whether to send a hash instead of sending your rcon password as plain-text |
| `cl_defaultport` | `27500` | - | - | - | - | The default port used to connect to servers |
| `cl_delay_packets` | `0` | - | - | - | - | Extra latency, in milliseconds |
| `cl_dlemptyterminate` | `1` | - | - | - | - | Terminate downloads when reciving an empty download packet |
| `cl_download_csprogs` | `1` | - | - | - | `0` | Download updated client gamecode if available |
| `cl_download_mapsrc` | "" | - | - | - | - | Specifies an http location prefix for map downloads |
| `cl_download_packages` | `1` | - | - | - | - | 0=Do not download packages simply because the server is using them |
| `cl_download_redirection` | `2` | - | - | - | - | Follow download redirection to download packages instead of individual files |
| `cl_download_wait` | `1` | - | - | - | - | 0=join the game before downloads have even finished (might be laggy) |
| `cl_downloads` | `1` | - | - | - | `0` | Allows you to block all automatic downloads |
| `cl_downloads_mb` | - | - | - | - | `4096` | How much of the disk all files from servers may take |
| `cl_loopbackprotocol` | `qw` | - | - | - | - | Which protocol to use for single-player/the internal client |
| `cl_master` | - | - | - | - | "" | Where to ask for a list of servers |
| `cl_netfps` | `150` | - | - | `72` | - | Send up to this many packets to the server per second |
| `cl_netimmediatebuttons` | - | - | - | `1` | - | sends extra packets whenever your buttons change or an impulse is used (basically |
| `cl_netrepeatinput` | - | - | - | `1` | - | how many packets in a row can be lost without movement issues when using cl\_movement (technically how many input messages to |
| `cl_nettimesyncboundmode` | - | - | - | `6` | - | method of restricting client time to valid values, 0 = no correction, 1 = tight bounding (jerky with packet loss), 2 = loose |
| `cl_nettimesyncboundtolerance` | - | - | - | `0.25` | - | how much error is tolerated by bounding check, as a fraction of frametime, 0.25 = up to 25% margin of error tolerated, 1 = use |
| `cl_nettimesyncfactor` | - | - | - | `0` | - | rate at which client time adapts to match server time, 1 = instantly, 0.125 = slowly, 0 = not at all (only applied in bound |
| `cl_nodelta` | `0` | - | - | `0` | - | disables delta compression of non-player entities in QW network protocol |
| `cl_nopext` | `0` | `0` | - | - | - | Don't ask servers for protocol extensions |
| `cl_noplayershadow` | - | - | - | `0` | - | hide player shadow |
| `cl_pext_mask` | `0xffffffff` | - | - | - | - |  |
| `cl_port` | - | - | - | `0` | - | forces client to use chosen port number if not 0 |
| `cl_sendguid` | "" | - | - | - | - | Send a randomly generated 'globally unique' id to servers, which can be used by servers for score rankings and stuff |
| `cl_server` | - | - | - | - | "" | The server to join at the start |
| `cl_serveraddress` | `none` | - | - | - | - | The address of the last server you connected to |
| `cl_serverextension_download` | - | - | - | `0` | - | indicates whether the server supports the download command |
| `cl_servername` | "" | - | - | - | - | The hostname of the last server you connected to |
| `cl_shownet` | `0` | `0` | `0` | `0` | - | Debugging var. 0 shows nothing |
| `cl_timeout` | `60` | - | - | - | - |  |
| `cl_verify_urischeme` | `2` | - | - | - | - | 0: Do nothing. 1 |
| `com_protocolname` | "" | `FTE-Quake DarkPlaces-Quake` | - | - | - | The protocol game name used for dpmaster queries |
| `com_protocolversion` | `3` | - | - | - | - | The protocol version used for dpmaster queries |
| `crypto_aeslevel` | - | - | - | `1` | - | whether to support AES encryption in authenticated connections (0 = no, 1 = supported, 2 = requested, 3 = required) |
| `crypto_developer` | - | - | - | `0` | - | print extra info about crypto handshake |
| `crypto_servercpudebug` | - | - | - | `0` | - | print statistics about time usage by crypto |
| `crypto_servercpumaxtime` | - | - | - | `0.01` | - | maximum allowed crypto CPU time per frame (0 = no limit) |
| `crypto_servercpupercent` | - | - | - | `10` | - | allowed crypto CPU load in percent for server operation (0 = no limit, faster) |
| `curl_enabled` | - | - | - | `1` | - | whether libcurl may be used to GET files or POST data |
| `curl_maxdownloads` | - | - | - | `3` | - | maximum number of concurrent HTTP/FTP downloads |
| `curl_maxspeed` | - | - | - | `0` | - | maximum download speed (KiB/s) |
| `curl_useragent` | - | - | - | `1` | - | send the User-Agent string (note |
| `curl_useragent_append` | - | - | - | "" | - | a string to append to the User-Agent string (useful for name and version number of your mod) |
| `ircclientaddr` | `127.0.0.1` (not built) | - | - | - | - |  |
| `ircnick` | "" (not built) | - | - | - | - |  |
| `ircnick2` | `YIBBLE` (not built) | - | - | - | - |  |
| `ircsomething` | `moo` (not built) | - | - | - | - |  |
| `ircuser` | `none` (not built) | - | - | - | - |  |
| `net_address` | - | - | - | "" | - | network address to open ipv4 ports on (if empty, use default interfaces) |
| `net_address_ipv6` | - | - | - | "" | - | network address to open ipv6 ports on (if empty, use default interfaces) |
| `net_burstreserve` | - | - | - | `0.3` | - | how much of the burst time to reserve for packet size spikes |
| `net_challengefloodblockingtimeout` | - | - | - | `0.5` | - | when a challenge packet is received, it will block all future challenge packets from that IP address for this many seconds |
| `net_compress` | `0` | - | - | - | - | Enables huffman compression of network packets |
| `net_connect_entnum_ofs` | - | - | - | `0` | - | entity number offset of human clients (for developer testing only) |
| `net_connectfloodblockingtimeout` | - | - | - | `5` | - | when a connection packet is received, it will block all future connect packets from that IP address for this many seconds |
| `net_connecttimeout` | - | `10` | - | `15` | - | Seconds before joining gives up |
| `net_dns_ipv4` | `1` | - | - | - | - | If 0, disables dns resolution of names to ipv4 addresses (removing any associated error messages) |
| `net_dns_ipv6` | `1` | - | - | - | - | If 0, disables dns resolution of names to ipv6 addresses (removing any associated error messages) |
| `net_enable_dtls` | "" | - | - | - | - | Controls serverside dtls support |
| `net_enable_http` | `1` | - | - | - | - | If enabled, tcp ports will accept inbound http clients, potentially serving large files which could distrupt gameplay (This |
| `net_enable_qizmo` | `1` | - | - | - | - | Enables serverside support for 'connect tcp://foo' or 'connect tls://foo' (with net\_enable\_tls), as well as qizmo's tcp |
| `net_enable_qtv` | `2` | - | - | - | - | Controls whether inbound qtv requests will be honoured (both proxies and clients using qtvplay) |
| `net_enable_rtcbroker` | `1` | - | - | - | - | If 1, tcp ports will accept websocket connections from clients trying to broker direct webrtc connections |
| `net_enable_tls` | `1` | - | - | - | - | If enabled, binary data sent to a non-tls tcp port will be interpretted as a tls handshake (enabling https or wss over the |
| `net_enable_websockets` | `0` | - | - | - | - | If enabled, tcp ports will accept websocket game clients |
| `net_enabled` | `1` | - | - | - | - | If 0, disables all network access, including name resolution and socket creation |
| `net_fakelag` | - | - | - | `0` | - | lags local loopback connection by this much ping time (useful to play more fairly on your own server with people with higher |
| `net_fakeloss` | `0` | - | - | - | - | Simulates packetloss in both receiving and sending, on a scale from 0 to 1 |
| `net_fakeloss_receive` | - | - | - | `0` | - | drops this percentage of incoming packets, useful for testing network protocol robustness (jerky movement, effects failing to |
| `net_fakeloss_send` | - | - | - | `0` | - | drops this percentage of outgoing packets, useful for testing network protocol robustness (jerky movement, prediction errors, etc) |
| `net_fakemtu` | `0` | - | - | - | - | Cripples packet reception sizes |
| `net_getstatusfloodblockingtimeout` | - | - | - | `1` | - | when a getstatus packet is received, it will block all future getstatus packets from that IP address for this many seconds |
| `net_graph` | - | - | - | `0` | - | shows a graph of packet sizes and other information, 0 = off, 1 = show client netgraph, 2 = show client and server netgraphs |
| `net_hybriddualstack` | `1` | - | - | - | - | Uses hybrid ipv4+ipv6 sockets where possible |
| `net_ice_allowmdns` | `1` | - | - | - | - | Boolean. When set to 0, prevents the use of multicast-dns to obtain candidates using random numbers instead of revealing |
| `net_ice_allowstun` | `1` | - | - | - | - | Boolean. When set to 0, prevents the use of stun to determine our public address (does not prevent connecting to our peer's |
| `net_ice_allowturn` | `1` | - | - | - | - | Boolean. When set to 0, prevents registration of turn connections (does not prevent connecting to our peer's relay candidates) |
| `net_ice_broker` | `tls://master.frag-net.com:27950` | - | - | - | - | This is the default broker we attempt to connect through when using 'sv\_public /foo' or 'connect /foo' |
| `net_ice_debug` | `0` | - | - | - | - | 0: Hide messy details |
| `net_ice_exchangeprivateips` | `0` | - | - | - | - | Boolean. When set to 0, hides private IP addresses from your peers - only addresses determined from the other side of your |
| `net_ice_relayonly` | `0` | - | - | - | - | Boolean. When set to 1, blocks reporting non-relay local candidates, does not attempt to connect to remote candidates other |
| `net_ice_servers` | "" | - | - | - | - | A space-separated list of ICE servers, eg stun:host.example:3478 or turn:host.example:3478?user=foo?auth=blah |
| `net_ice_usewebrtc` | "" | - | - | - | - | Use webrtc's extra overheads rather than simple ICE |
| `net_master1` | "" | - | - | - | - |  |
| `net_master2` | "" | - | - | - | - |  |
| `net_master3` | "" | - | - | - | - |  |
| `net_master4` | "" | - | - | - | - |  |
| `net_master5` | "" | - | - | - | - |  |
| `net_master6` | "" | - | - | - | - |  |
| `net_master7` | "" | - | - | - | - |  |
| `net_master8` | "" | - | - | - | - |  |
| `net_masterextra1` | `master.frag-net.com:27950` | - | - | - | - |  |
| `net_masterextra2` | `dpmaster.deathmask.net:27950` | - | - | - | - |  |
| `net_masterextra3` | `dpmaster.tchr.no:27950` | - | - | - | - |  |
| `net_masterextra4` | "" | - | - | - | - |  |
| `net_masterextra5` | "" | - | - | - | - |  |
| `net_masterextra6` | "" | - | - | - | - |  |
| `net_masterextra7` | "" | - | - | - | - |  |
| `net_masterextra8` | "" | - | - | - | - |  |
| `net_messagetimeout` | - | `300` | `300` | `300` | - | Seconds of silence before the connection ends |
| `net_mtu` | `1384` | - | - | - | - | Specifies a maximum udp payload size, above which packets will be fragmented |
| `net_q2master1` | "" | - | - | - | - |  |
| `net_q2master2` | "" | - | - | - | - |  |
| `net_q2master3` | "" | - | - | - | - |  |
| `net_q2master4` | "" | - | - | - | - |  |
| `net_q2masterextra1` | `netdome.biz:27900` | - | - | - | - |  |
| `net_q2masterextra2` | `master.quakeservers.net:27900` | - | - | - | - |  |
| `net_q2masterextra3` | `master.q2servers.com:27900` | - | - | - | - |  |
| `net_q3master1` | "" | - | - | - | - |  |
| `net_q3master2` | "" | - | - | - | - |  |
| `net_q3master3` | "" | - | - | - | - |  |
| `net_q3master4` | "" | - | - | - | - |  |
| `net_q3masterextra1` | `master.quake3arena.com:27950` | - | - | - | - |  |
| `net_q3masterextra2` | `master0.excessiveplus.net:27950` | - | - | - | - |  |
| `net_q3masterextra3` | `master.ioquake3.org:27950` | - | - | - | - |  |
| `net_q3masterextra4` | `master.huxxer.de:27950` | - | - | - | - |  |
| `net_q3masterextra5` | `master.maverickservers.com:27950` | - | - | - | - |  |
| `net_q3masterextra8` | `master3.idsoftware.com:27950` | - | - | - | - |  |
| `net_qwmaster1` | "" | - | - | - | - |  |
| `net_qwmaster2` | "" | - | - | - | - |  |
| `net_qwmaster3` | "" | - | - | - | - |  |
| `net_qwmaster4` | "" | - | - | - | - |  |
| `net_qwmaster5` | "" | - | - | - | - |  |
| `net_qwmaster6` | "" | - | - | - | - |  |
| `net_qwmaster7` | "" | - | - | - | - |  |
| `net_qwmaster8` | "" | - | - | - | - |  |
| `net_qwmasterextra1` | "" | - | - | - | - |  |
| `net_qwmasterextra2` | "" | - | - | - | - |  |
| `net_qwmasterextra4` | `master.quakeservers.net:27000` | - | - | - | - |  |
| `net_qwmasterextra5` | `qwmaster.fodquake.net:27000` | - | - | - | - |  |
| `net_slist_debug` | - | - | - | `0` | - | enables verbose messages for master server queries |
| `net_slist_favorites` | - | - | - | "" | - | contains a list of IP addresses and ports to always query explicitly |
| `net_slist_interval` | - | - | - | `1` | - | minimum number of seconds to wait between getstatus queries to the same DP server, must be >= server's |
| `net_slist_maxping` | - | - | - | `420` | - | server query responses are ignored if their ping in milliseconds is higher than this |
| `net_slist_maxtries` | - | - | - | `3` | - | how many times to ask the same server for information (more times gives better ping reports but takes longer) |
| `net_slist_pause` | - | - | - | `0` | - | when set to 1, the server list sorting in the menu won't update until it is set back to 0 |
| `net_slist_queriesperframe` | - | - | - | `2` | - | maximum number of server information requests to send each rendered frame (guards against low framerates causing problems) |
| `net_slist_queriespersecond` | - | - | - | `128` | - | how many server information requests to send per second |
| `net_slist_timeout` | - | - | - | `4` | - | minimum number of seconds to wait between status queries to the same QW server, determines which response belongs to which |
| `net_sourceaddresscheck` | - | - | - | `1` | - | compare the source IP address for replies (more secure, may break some bad multihoming setups |
| `net_test` | - | - | - | `0` | - | internal development use only, leave it alone (usually does nothing anyway) |
| `net_tos_dscp` | - | - | - | `32` | - | DiffServ Codepoint for network sockets (may need game restart to apply) |
| `net_usesizelimit` | - | - | - | `2` | - | use packet size limiting (0 |
| `pkg_autoupdate` | `1` | - | - | - | - | Controls autoupdates, can only be changed via the downloads menu |
| `port` | - | - | - | `26000` | - | server port for players to connect to |
| `qtv_maxstreams` | `0` | - | - | - | - | This is the maximum number of QTV clients/proxies that may be directly connected to the server |
| `qtv_password` | "" | - | - | - | - |  |
| `qtv_streamport` | "" | - | - | - | - | Legacy cvar. Use sv\_port\_tcp instead |
| `qtvcl_eztvextensions` | `1` | - | - | - | - |  |
| `qtvcl_forceversion1` | `0` | - | - | - | - |  |
| `rcon_address` | "" | - | - | "" | - | server address to send rcon commands to (when not connected to a server) |
| `rcon_level` | `20` | - | - | - | - |  |
| `rcon_password` | "" | "" | - | "" | - | The password for commands from afar |
| `rcon_restricted_commands` | - | - | - | "" | - | allowed commands for rcon when the restricted mode password was used |
| `rcon_restricted_password` | - | - | - | "" | - | password to authenticate rcon commands in restricted mode; may be set to a string of the form user1:pass1 user2:pass2 |
| `rcon_secure` | - | - | - | `0` | - | force secure rcon authentication (1 = time based, 2 = challenge based); NOTE |
| `rcon_secure_challengetimeout` | - | - | - | `5` | - | challenge-based secure rcon |
| `rcon_secure_maxdiff` | - | - | - | `5` | - | maximum time difference between rcon request and server system clock (to protect against replay attack) |
| `slist_cacheinfo` | `0` | - | - | - | - |  |
| `slist_writeservers` | `1` | - | - | - | - |  |
| `sv_crypt_rcon` | "" | - | - | - | - | Controls whether the rcon password must be hashed or not |
| `sv_dlURL` | "" | - | - | - | - | Provides clients with an external url from which they can obtain pk3s/packages from an external http server instead of having |
| `sv_downloads` | - | - | - | - | `0` | Send files to players who lack them |
| `sv_heartbeat_checks` | `1` | - | - | - | - | Report when sv\_public 1 fails due to PROBABLE router/NAT issues |
| `sv_heartbeat_interval` | `110` | `110` | - | - | - | Interval between heartbeats |
| `sv_heartbeatperiod` | - | - | - | `120` | - | how often to send heartbeat in seconds (only used if sv\_public is 1) |
| `sv_heartbeattimeout` | `300` (not built) | - | - | - | - | How many seconds a server should remain listed after its latest heartbeat |
| `sv_listen_dp` | `0` | - | - | - | - | Allows the server to respond with the DP-specific handshake protocol |
| `sv_listen_nq` | `0` | - | - | - | - | Allow new (net)quake clients to connect to the server |
| `sv_listen_q3` | `0` | - | - | - | - |  |
| `sv_listen_qw` | `1` | - | - | - | - | Specifies whether normal clients are allowed to connect |
| `sv_master` | `0` (not built) | - | - | - | - |  |
| `sv_masterport` | set by the build (not built) | - | - | - | - |  |
| `sv_masterport_tcp` | `27950` (not built) | - | - | - | - |  |
| `sv_port` | `27500` | - | - | - | - | Port number to list on for inbound udp-based connections (including dtls variants) |
| `sv_port_ipv6` | "" | - | - | - | - | Port to use for incoming ipv6 udp connections |
| `sv_port_ipx` | "" | - | - | - | - | If you need this cvar then you're doing something weird/ancient |
| `sv_port_natpmp` | set by the build | - | - | - | - | If set (typically to 5351), automatically configures your router's port forwarding |
| `sv_port_rtc` | `/` | - | - | - | - | This specifies the broker url to use to obtain clients from |
| `sv_port_tcp` | "" | - | - | - | - | Port number to list on for inbound tcp-based connections (including tls variants) |
| `sv_port_tcp6` | "" | - | - | - | - | Equivelent to sv\_port\_tcp, but port numbers are assumed to be ipv6 only |
| `sv_public` | `0` | "" | - | `0` | - | -1: Fully blocks all inbound connections |
| `sv_public_rejectreason` | - | - | - | `The server is closing.` | - | Rejection reason for connects when sv\_public is -2 |
| `sv_reconnectlimit` | `0` | - | - | - | - | Blocks dupe connection within the specified length of time |
| `sv_use_dns` | "" | - | - | - | - | Performs a reverse-dns lookup in order to report more info about where clients are connecting from |
| `timeout` | `65` | - | - | - | - | Connections will time out if no packets are received for this duration of time |
| `tls_ignorecertificateerrors` | `0` | - | - | - | - | This should NEVER be set to 1! |
| `tls_provider` | "" | - | - | - | - | Controls which TLS provider to use |
| `zombietime` | `2` | - | - | - | - | Client slots will not be reused for this number of seconds |

## Demos and recordings

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `cl_autodemo` | - | - | - | `0` | - | records every game played, using the date/time and map name to name the demo file |
| `cl_autodemo_delete` | - | - | - | `0` | - | 3: automatically delete every newly recorded demo unless this cvar is set to 2 during a game, in case something interesting |
| `cl_autodemo_nameformat` | - | - | - | `autodemos/%Y-%m-%d_%H-%M` | - | The format of the cl\_autodemo filename, followed by the map name (the date is encoded using strftime escapes) |
| `cl_demo_mousegrab` | - | - | - | `0` | - | Allows reading the mouse input while playing demos |
| `cl_demoreel` | `0` | `1` | - | - | - | When enabled, the engine will begin playing a demo loop on startup |
| `cl_demospeed` | `1` | - | - | - | - |  |
| `cl_recordingdemo` | - | "" | - | - | - | The recording under way. Read only |
| `cl_rewind` | - | - | - | - | `1` | Remember the level, to go back in time |
| `cl_startdemos` | - | - | `1` | `1` | `1` | Play the demos of the title screen |
| `record_flush` | `0` | - | - | - | - | If set, explicitly flushes demo data to disk while recording |
| `sv_demo_write_csqc` | "" | - | - | - | - | Writes a copy of the csprogs into recorded demos |
| `sv_demoAutoCompress` | "" | - | - | - | - | Specifies whether to compress demos as they're recorded |
| `sv_demoAutoPrefix` | `auto_` | - | - | - | - |  |
| `sv_demoAutoRecord` | `0` | - | - | - | - | If set, automatically record demos |
| `sv_demoCacheSize` | `0x80000` | - | - | - | - |  |
| `sv_demoClearOld` | `0` | - | - | - | - | Automatically delete demos to keep the demos count reasonable |
| `sv_demoDir` | `demos` | - | - | - | - |  |
| `sv_demoDirAlt` | "" | - | - | - | - | Provides a fallback directory name for demo downloads, for when sv\_demoDir doesn't contain the requested demo |
| `sv_demoExtensions` | `1` | - | - | - | - | Enables protocol extensions within MVDs |
| `sv_demoExtraNames` | "" | - | - | - | - |  |
| `sv_demofps` | `30` | - | - | - | - |  |
| `sv_demoMaxDirAge` | `0` | - | - | - | - | Maximum allowed age for demos, any older demos will be deleted when sv\_demoClearOld is set (this doesn't prevent recording new |
| `sv_demoMaxDirCount` | `500` | - | - | - | - | Maximum allowed serverside mvds to record |
| `sv_demoMaxDirSize` | `100mb` | - | - | - | - | Maximum allowed serverside storage space for mvds |
| `sv_demoMaxSize` | "" | - | - | - | - | Demos will be truncated to be no larger than this size |
| `sv_demoPings` | `10` | - | - | - | - | Interval between ping updates in mvds |
| `sv_demoPrefix` | "" | - | - | - | - |  |
| `sv_demoSuffix` | "" | - | - | - | - |  |
| `sv_demotxt` | `1` | - | - | - | - |  |
| `sv_demoUseCache` | "" | - | - | - | - | If set, demo data will be flushed only periodically |

## QuakeC and mods

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `campaign` | - | `0` | `0` | - | `0` | From the 2021 rerelease; its QuakeC reads it |
| `cl_csqc_generatemousemoveevents` | - | - | - | `1` | - | enables calls to CSQC\_InputEvent with type 2, for compliance with EXT\_CSQC spec |
| `cl_csqc_nodeprecate` | `0` | - | - | - | - | When set, disables deprecation warnings |
| `cl_csqcdebug` | `0` | - | - | - | - |  |
| `cl_nocsqc` | `0` | `0` | `0` | - | `0` | Don't run a mod's CSQC |
| `csqc_lowres` | - | - | - | `0` | - | make EXT\_CSQC functions CSQC\_UpdateView(), setproperty(), getproperty() use the virtual 2D resolution (FTEQW/QSS behaviour) |
| `csqc_polygons_defaultmaterial_nocullface` | - | - | - | `0` | - | use 'cull none' behavior in the default shader for rendering R\_PolygonBegin - warning |
| `csqc_progcrc` | - | - | - | `-1` | - | CRC of csprogs.dat file to load (-1 is none), only used during level changes and then reset to -1 |
| `csqc_progname` | - | - | - | `csprogs.dat` | - | name of csprogs.dat file to load |
| `csqc_progsize` | - | - | - | `-1` | - | file size of csprogs.dat file to load (-1 is none), only used during level changes and then reset to -1 |
| `csqc_usedemoprogs` | - | - | - | `1` | - | use csprogs stored in demos |
| `dpcompat_console` | `0` | - | - | - | - | Enables hacks to emulate DP's console |
| `dpcompat_csqcinputeventtypes` | `999999` | - | - | - | - | Specifies the first csqc input event that the mod does not recognise |
| `dpcompat_findradiusarealinks` | `0` | - | - | - | - | Use the world collision info to accelerate findradius instead of looping through every single entity |
| `dpcompat_nofloodfill` | `0` | - | - | - | - | Disables the q1mdl floodfill |
| `dpcompat_nopremulpics` | `0` | - | - | - | - | By default FTE uses premultiplied alpha for hud/2d images, while DP does not (which results in halos with low-res content) |
| `dpcompat_nopreparse` | `0` | - | - | - | - | Xonotic uses svc\_tempentity with unknowable lengths mixed with other data that needs to be translated |
| `dpcompat_precachesoundhack` | `0` | - | - | - | - | Changes the behaviour of only the ssqc's precache\_sound to return a precache index |
| `dpcompat_psa_ungroup` | `0` | - | - | - | - |  |
| `dpcompat_set` | `0` | - | - | - | - |  |
| `dpcompat_skinfiles` | `0` | - | - | - | - | When set, uses a nodraw shader for any unmentioned surfaces |
| `dpcompat_smallerfonts` | `0` | - | - | - | - | Mimics DP's behaviour of using a smaller font size than was actually requested |
| `dpcompat_stats` | `0` | - | - | - | - |  |
| `dpcompat_strcat_limit` | "" | - | - | - | - | When set, cripples strcat (and related function) string lengths to the value specified |
| `gamecfg` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `horde` | - | `0` | `0` | - | `0` | From the 2021 rerelease; its QuakeC reads it |
| `nextmap` | "" | - | - | - | - |  |
| `noexit` | `0` | `0` | `0` | `0` | `0` | What an exit does in deathmatch |
| `nomonsters` | `0` | `0` | `0` | `0` | `0` | Levels without monsters |
| `pr_allowbutton1` | `1` | - | - | - | - | The button1 field is believed to have been intended to work with the +use command, but it was never hooked up |
| `pr_autocreatecvars` | `1` | - | - | - | - | Implicitly create any cvars that don't exist when read |
| `pr_brokenfloatconvert` | `0` | - | - | - | - |  |
| `pr_checkextension` | - | `1` | `1` | `1` | `1` | Let QuakeC find and use extensions |
| `pr_compatabilitytest` | `0` | - | - | - | - | Only enables builtins if the extension they are part of was queried |
| `pr_coreonerror` | `1` | - | - | - | - |  |
| `pr_csqc_coreonerror` | `1` | - | - | - | - |  |
| `pr_csqc_formenus` | `1` (not built) | - | - | - | - |  |
| `pr_csqc_maxedicts` | `65536` | - | - | - | - |  |
| `pr_csqc_memsize` | `-1` | - | - | - | - |  |
| `pr_debugger` | set by the build | - | - | - | - | When enabled, QC errors and debug events will enable step-by-step tracing |
| `pr_droptofloorunits` | `256` | - | - | - | - | Distance that droptofloor is allowed to drop to be considered successul |
| `pr_enable_profiling` | `0` | - | - | - | - | Enables profiling support |
| `pr_enable_uriget` | `1` | - | - | - | - | Allows gamecode to make direct http requests |
| `pr_engine` | set by the build | set by the build | - | - | - | This cvar exists so that the menuqc is able to determine which engine-specific settings/values to list/suggest |
| `pr_ext_dp_qc_getsurface` | "" | - | - | - | - | Set to 0 to block detection of the extension |
| `pr_fixbrokenqccarrays` | `0` | - | - | - | - | As part of its nq/qw/h2/csqc support, FTE remaps QC fields to match an internal order |
| `pr_gc_threaded` | `1` | - | - | - | - | Says whether to use a separate thread for tempstring garbage collections |
| `pr_imitatemvdsv` | `0` | - | - | - | - | Enables mvdsv-specific builtins, and fakes identifiers so that mods made for mvdsv can run properly and with the full feature set |
| `pr_maxedicts` | `131072` | `15000` as `max_edicts` | `16384` as `max_edicts` | - | - | The most entities on a level |
| `pr_menu_coreonerror` | `1` | - | - | - | - |  |
| `pr_menu_memsize` | `64m` | - | - | - | - |  |
| `pr_no_parsecommand` | `0` | - | - | - | - | Provides a way around invalid mod usage of SV\_ParseClientCommand, eg xonotic |
| `pr_no_playerphysics` | `1` | - | - | - | - | Prevents support of the 'SV\_PlayerPhysics' QC function |
| `pr_nonetaccess` | `0` | - | - | - | - | Block all direct access to network buffers (the writebyte builtin and friends will ignore the call) |
| `pr_overridebuiltins` | `1` | - | - | - | - |  |
| `pr_precachepic_slow` | `0` | - | - | - | - | Legacy setting. Should be set to 0 where supported |
| `pr_sourcedir` | `src` | - | - | - | - | Subdirectory where your qc source is located |
| `pr_ssqc_memsize` | `-1` | - | - | - | - | The ammount of memory available to the QC vm |
| `pr_tempstringcount` | "" | - | - | - | - | Obsolete. Set to 16 if you want to recycle+reuse the same 16 tempstring references and break lots of mods |
| `pr_tempstringsize` | `4096` | - | - | - | - | Obsolete |
| `prvm_backtraceforwarnings` | - | - | - | `0` | - | print a backtrace for warnings too |
| `prvm_breakpointdump` | - | - | - | `0` | - | write a savegame on breakpoint to breakpoint-server.dmp |
| `prvm_coverage` | - | - | - | `0` | - | report and count coverage events (1 |
| `prvm_errordump` | - | - | - | `0` | - | write a savegame on crash to crash-server.dmp |
| `prvm_gameplayfix_div0is0` | - | - | - | `0` | - | When set to 1, floating point division by 0 will return zero instead of returning the IEEE standardized result (likely nan or |
| `prvm_garbagecollection_enable` | - | - | - | `1` | - | automatically scan for and free resources that are not referenced by the code being executed in the VM |
| `prvm_garbagecollection_notify` | - | - | - | `0` | - | print out a notification for each resource freed by garbage collection (set developer >= 1 to see these) |
| `prvm_garbagecollection_scan_limit` | - | - | - | `50000` | - | scan this many fields or resources per second to free up unreferenced resources |
| `prvm_garbagecollection_strings` | - | - | - | `1` | - | automatically call strunzone() on strings that are not referenced |
| `prvm_language` | - | - | - | "" | - | when set, loads PROGSFILE.LANGUAGENAME.po and common.LANGUAGENAME.po for string translations; when set to dump, PROGSFILE.pot |
| `prvm_leaktest` | - | - | - | `0` | - | try to detect memory leaks in strings or entities |
| `prvm_leaktest_follow_targetname` | - | - | - | `0` | - | if set, target/targetname links are considered when leak testing; this should normally not be required, as entities created |
| `prvm_leaktest_ignore_classnames` | - | - | - | "" | - | classnames of entities to NOT leak check because they are found by find(world, classname, ...) but are actually spawned by QC |
| `prvm_reuseedicts_neverinsameframe` | - | - | - | `1` | - | never allows re-use of freed entity slots during same frame |
| `prvm_reuseedicts_startuptime` | - | - | - | `2` | - | allows immediate re-use of freed entity slots during start of new level (value in seconds) |
| `prvm_statementprofiling` | - | - | - | `0` | - | counts how many times each QuakeC statement has been executed, these counts are displayed in prvm\_printfunction output (if |
| `prvm_stringdebug` | - | - | - | `0` | - | Print debug and warning messages related to strings |
| `prvm_timeprofiling` | - | - | - | `0` | - | counts how long each function has been executed, these counts are displayed in prvm\_profile output (if enabled) |
| `prvm_traceqc` | - | - | - | `0` | - | prints every QuakeC statement as it is executed (only for really thorough debugging!) |
| `registered` | `0` | `1` | `1` | `0` | `1` | Set if quake's pak1.pak is available |
| `samelevel` | "" | `0` | `0` | `0` | `0` | Stay on the level when it ends |
| `saved1` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `saved2` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `saved3` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `saved4` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `savedgamecfg` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `scratch1` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `scratch2` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `scratch3` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `scratch4` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |
| `sv_csqc_progname` | `csprogs.dat` | - | - | - | - |  |
| `sv_csqcdebug` | `0` | - | - | - | - | Inject packet size information for data directed to csqc |
| `sv_progs` | "" | - | - | `progs.dat` | - | Specifies the filename of the gamecode to use serverside |
| `temp1` | `0` | `0` | `0` | `0` | `0` | Free for a mod's QuakeC |

## The server and its rules

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `allow_f_cmdline` | `0` | - | - | - | - |  |
| `allow_f_fakeshaft` | `1` | - | - | - | - |  |
| `allow_f_modified` | `1` | - | - | - | - |  |
| `allow_f_ruleset` | `1` | - | - | - | - |  |
| `allow_f_scripts` | `1` | - | - | - | - |  |
| `allow_f_server` | `1` | - | - | - | - |  |
| `allow_f_skins` | `1` | - | - | - | - |  |
| `allow_f_system` | `0` | - | - | - | - |  |
| `allow_f_version` | `1` | - | - | - | - |  |
| `allow_skybox` | "" | - | - | - | - | This setting says whether clients should skip writing skybox depth when rendering skyboxes/skydomes |
| `allow_splitscreen` | "" | - | - | - | - | Specifies whether clients can use splitscreen extensions to dynamically add additional clients |
| `coop` | "" | `0` | `0` | `0` | `0` | Play together. The next level takes it |
| `cutscene` | - | - | - | `1` | - | enables cutscenes in nehahra, can be used by other mods |
| `deathmatch` | `1` | `0` | `0` | `0` | `0` | Play against each other. The next level takes it |
| `fbskins` | "" | - | - | - | - |  |
| `filterban` | `1` | - | - | - | - | If 0, players will be kicked by default unless there is a rule that allows them |
| `fraglimit` | "" | `0` | `0` | `0` | `0` | The level ends at so many frags |
| `fraglog_public` | `1` | - | - | - | - | Enables support for connectionless fraglog requests |
| `g_gametype` | "" | - | - | - | - |  |
| `halflifebsp` | - | - | - | `0` | - | indicates the current map is hlbsp format (useful to know because of different bounding box sizes) |
| `hostname` | `unnamed` | `UNNAMED` | `UNNAMED` | `UNNAMED` | "" | The server's name in lists |
| `maxclients` | `8` | - | - | - | - | Specify the maximum number of players allowed on the server at once |
| `maxclientsperip` | - | - | - | - | `0` | The most players from one address |
| `maxpitch` | "" | - | - | - | - | Assumed to be 80 |
| `maxspectators` | `8` | - | - | - | `8` | Specify the maximum number of spectators allowed on the server at once |
| `minpitch` | "" | - | - | - | - | Assumed to be -70 |
| `nehx00` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx01` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx02` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx03` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx04` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx05` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx06` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx07` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx08` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx09` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx10` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx11` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx12` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx13` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx14` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx15` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx16` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx17` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx18` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nehx19` | - | - | - | `0` | - | nehahra data storage cvar (used in singleplayer) |
| `nextserver` | "" | - | - | - | - |  |
| `oem` | - | - | - | - | `0` | Hexen II: whether this is the edition that came with graphics cards |
| `password` | "" | "" | - | - | - | The password to join |
| `pausable` | "" | `1` | `1` | `1` | "" | Players can pause |
| `pext_ezquake_nochunks` | `0` | - | - | - | - | Prevents ezquake clients from being able to use the chunked download extension |
| `pext_ezquake_verfortrans` | `7088` | - | - | - | - | ezQuake does not implement PEXT\_TRANS properly |
| `qws_builddate` | set by the build | - | - | - | - |  |
| `qws_buildnum` | set by the build | - | - | - | - |  |
| `qws_fullname` | set by the build | - | - | - | - |  |
| `qws_homepage` | set by the build | - | - | - | - |  |
| `qws_name` | set by the build | - | - | - | - |  |
| `qws_platform` | set by the build | - | - | - | - |  |
| `qws_version` | set by the build | - | - | - | - |  |
| `randomclass` | `0` | - | - | - | `0` | Hexen II: gives players a class at random |
| `rank_autoadd` | `1` | - | - | - | - | Automatically register players into the ranking system |
| `rank_filename` | "" | - | - | - | - | Specifies which file to use as a rankings database |
| `rank_needlogin` | `0` | - | - | - | - | If set to 1, prohibits players from joining if they're not yet registered |
| `rank_parms_first` | `0` | - | - | - | - | Mod setting: first parm saved |
| `rank_parms_last` | `31` | - | - | - | - | Mod setting: the index of the last parm to be saved |
| `route_shownodes` | `0` | - | - | - | - |  |
| `secure` | "" | - | - | - | - |  |
| `serverdemo` | "" | - | - | - | - |  |
| `serverprofile` | - | `0` | `0` | - | - | Print how long the server takes |
| `skill` | "" | `1` | `1` | `1` | `1` | How hard, 0 to 3. The next level takes it |
| `spawn` | "" | - | - | - | - |  |
| `spectator` | "" | - | - | - | `0` | Join to watch |
| `spectator_delay` | - | - | - | - | `0` | How many seconds later those who watch see a deathmatch |
| `spectator_password` | "" | - | - | - | - |  |
| `sv_adminnick` | - | - | - | "" | - | nick name to use for admin messages instead of host name |
| `sv_aircontrol` | - | - | - | `0` | - | CPMA-style air control |
| `sv_aircontrol_penalty` | - | - | - | `0` | - | deceleration while using CPMA-style air control |
| `sv_aircontrol_power` | - | - | - | `2` | - | CPMA-style air control exponent |
| `sv_airspeedlimit_nonqw` | - | - | - | `0` | - | when set, this is a soft speed limit while in air when using airaccel\_qw not equal to 1 |
| `sv_airstopaccelerate` | - | - | - | `0` | - | when set, replacement for sv\_airaccelerate when moving backwards |
| `sv_airstrafeaccel_qw` | - | - | - | `0` | - | when set, replacement for sv\_airaccel\_qw when just strafing |
| `sv_airstrafeaccelerate` | - | - | - | `0` | - | when set, replacement for sv\_airaccelerate when just strafing |
| `sv_allowdownloads` | - | - | - | `1` | - | whether to allow clients to download files from the server (does not affect http downloads) |
| `sv_allowdownloads_archive` | - | - | - | `0` | - | whether to allow downloads of archives (pak/pk3) |
| `sv_allowdownloads_config` | - | - | - | `0` | - | whether to allow downloads of config files (cfg) |
| `sv_allowdownloads_dlcache` | - | - | - | `0` | - | whether to allow downloads of dlcache files (dlcache/) |
| `sv_allowdownloads_inarchive` | - | - | - | `0` | - | whether to allow downloads from archives (pak/pk3) |
| `sv_areadebug` | - | - | - | `0` | - | disables physics culling for debugging purposes (only for development) |
| `sv_areagrid_link_SOLID_NOT` | - | - | - | `1` | - | set to 0 to prevent SOLID\_NOT entities from being linked to the area grid, and unlink any that are already linked (in the code |
| `sv_areagrid_mingridsize` | - | - | - | `128` | - | minimum areagrid cell size, smaller values work better for lots of small objects, higher values for large objects |
| `sv_autodemo_perclient` | - | - | - | `0` | - | set to 1 to enable autorecorded per-client demos (they'll start to record at the beginning of a match); set it to 2 to also |
| `sv_autodemo_perclient_discardable` | - | - | - | `0` | - | Allow game code to decide whether a demo should be kept or discarded |
| `sv_autodemo_perclient_nameformat` | - | - | - | `sv_autodemos/%Y-%m-%d_%H-%M` | - | The format of the sv\_autodemo\_perclient filename, followed by the map name, the client number and the IP address + port |
| `sv_autoload` | - | - | `2` | - | `1` | Load the last save after death |
| `sv_autooffload` | `0` | - | - | - | - | Automatically start the server in a separate process, so that sporadic or persistent gamecode slowdowns do not affect visual |
| `sv_autosave` | `5` | - | `1` | - | `1` | Interval for autosaves, in minutes |
| `sv_autosave_interval` | - | - | `30` | - | `30` | Seconds between saves by itself |
| `sv_banproxies` | `0` | - | - | - | - | If enabled, anyone connecting via known proxy software will be refused entry |
| `sv_calcphs` | `2` | - | - | - | - | Enables culling of sound effects |
| `sv_chatfilter` | `0` | - | - | - | - |  |
| `sv_cheatpc` | `125` | - | - | - | - | If the client tried to claim more than this percentage of time within any speed-cheat period, the client will be deemed to |
| `sv_cheats` | `0` | `0` | `0` | `0` | `0` | From the 2021 rerelease; its QuakeC reads it |
| `sv_cheatspeedchecktime` | `30` | - | - | - | - | The interval between each speed-cheat check |
| `sv_checkforpacketsduringsleep` | - | - | - | `0` | - | uses select() function to wait between frames which can be interrupted by packets being received, instead of |
| `sv_clmovement_enable` | - | - | - | `1` | - | whether to allow clients to use cl\_movement prediction, which can cause choppy movement on the server which may annoy other |
| `sv_clmovement_inputtimeout` | - | - | - | `0.1` | - | when a client does not send input for this many seconds (max 0.1), force them to move anyway (unlike QuakeWorld) |
| `sv_clmovement_minping` | - | - | - | `0` | - | if client ping is below this time in milliseconds, then their ability to use cl\_movement prediction is disabled for a while |
| `sv_clmovement_minping_disabletime` | - | - | - | `1000` | - | when client falls below minping, disable their prediction for this many milliseconds (should be at least 1000 or else their |
| `sv_cmdlikercon` | `0` | - | - | - | - |  |
| `sv_compatiblehulls` | `1` | - | - | - | - |  |
| `sv_cullentities_nevercullbmodels` | - | - | - | `0` | - | if enabled the clients are always notified of moving doors and lifts and other submodels of world (warning |
| `sv_cullentities_pvs` | - | - | - | `1` | - | fast but loose culling of hidden entities |
| `sv_cullentities_stats` | - | - | - | `0` | - | displays stats on network entities culled by various methods for each client |
| `sv_cullentities_trace` | "" | - | - | `0` | - | Attempt to cull non-player entities using tracelines as an extreeme anti-wallhack |
| `sv_cullentities_trace_delay` | - | - | - | `1` | - | number of seconds until the entity gets actually culled (also applies to portal camera eyes even if sv\_cullentities\_trace is 0) |
| `sv_cullentities_trace_delay_players` | - | - | - | `0.2` | - | number of seconds until the entity gets actually culled if it is a player entity |
| `sv_cullentities_trace_enlarge` | - | - | - | `0` | - | box enlargement for entity culling (also applies to portal camera eyes even if sv\_cullentities\_trace is 0) |
| `sv_cullentities_trace_entityocclusion` | - | - | - | `0` | - | also check if doors and other bsp models are in the way |
| `sv_cullentities_trace_expand` | - | - | - | `0` | - | box is expanded by this many units for entity culling (also applies to portal camera eyes even if sv\_cullentities\_trace is 0) |
| `sv_cullentities_trace_eyejitter` | - | - | - | `16` | - | jitter the eye by this much for each trace (also applies to portal camera eyes even if sv\_cullentities\_trace is 0) |
| `sv_cullentities_trace_prediction` | - | - | - | `1` | - | also trace from the predicted player position |
| `sv_cullentities_trace_prediction_time` | - | - | - | `0.2` | - | maximum ping time to predict in seconds |
| `sv_cullentities_trace_samples` | - | - | - | `2` | - | number of samples to test for entity culling |
| `sv_cullentities_trace_samples_extra` | - | - | - | `2` | - | number of samples to test for entity culling when the entity affects its surroundings by e.g |
| `sv_cullentities_trace_samples_players` | - | - | - | `8` | - | number of samples to test for entity culling when the entity is a player entity |
| `sv_cullentities_trace_spectators` | - | - | - | `0` | - | enables trace entity culling for clients that are spectating |
| `sv_curl_defaulturl` | - | - | - | "" | - | default autodownload source URL |
| `sv_curl_maxspeed` | - | - | - | `0` | - | maximum download speed for clients downloading from sv\_curl\_defaulturl (KiB/s) |
| `sv_curl_serverpackages` | - | - | - | "" | - | list of required files for the clients, separated by spaces |
| `sv_debugmove` | - | - | - | `0` | - | disables collision detection optimizations for debugging purposes |
| `sv_dedicated` | - | - | - | `0` | - | for scripts and SVQC to detect when they're running on a dedicated server |
| `sv_disablenotify` | - | - | - | `0` | - | suppress broadcast prints when certain cvars are changed (CF\_NOTIFY flag in engine code) |
| `sv_dpmasterslave1` | "" (not built) | - | - | - | - | Specifies a different (dpmaster-protocol) master from which to steal server listings |
| `sv_dpmasterslave2` | "" (not built) | - | - | - | - | Specifies a different (dpmaster-protocol) master from which to steal server listings |
| `sv_dpmasterslave3` | "" (not built) | - | - | - | - | Specifies a different (dpmaster-protocol) master from which to steal server listings |
| `sv_echobprint` | - | - | - | `1` | - | prints gamecode bprint() calls to server console |
| `sv_entfields_noescapes` | - | - | - | `wad` | - | Space-separated list of fields in which backslashes won't be parsed as escapes when loading entities from .bsp or .ent files |
| `sv_entpatch` | - | - | - | `1` | - | enables loading of .ent files to override entities in the bsp (for example Threewave CTF server pack contains .ent patch files |
| `sv_floodprotect` | `1` | - | - | - | - |  |
| `sv_floodprotect_interval` | `4` | - | - | - | - |  |
| `sv_floodprotect_messages` | `4` | - | - | - | - |  |
| `sv_floodprotect_sendmessage` | "" | - | - | - | - |  |
| `sv_floodprotect_silencetime` | `10` | - | - | - | - |  |
| `sv_floodprotect_suicide` | `1` | - | - | - | - |  |
| `sv_freezenonclients` | - | `0` | `0` | `0` | - | Freeze all but players |
| `sv_ftp` | `0` | - | - | - | - |  |
| `sv_ftp_port` | `21` | - | - | - | - |  |
| `sv_ftp_port_range` | `0` | - | - | - | - | Specifies the port range for the server to create listening sockets for 'active' ftp connections, to work around NAT/firewall |
| `sv_fulllevel` | `51` | - | - | - | - | User accounts with an access level greater than this may write anywhere, including the gamedir |
| `sv_fullredirect` | "" | - | - | - | - | This is the ip:port to redirect players to when the server is full |
| `sv_gamespeed` | `1` | `0` as `host_timescale` | `0` as `host_timescale` | `1.0` as `host_timescale` | `1` | How fast the game goes |
| `sv_getrealip` | `0` | - | - | - | - | Attempt to obtain a more reliable IP for clients, rather than just their proxy |
| `sv_guidkey` | "" | - | - | - | - | If set, clients will calculate their GUID values against this string instead of the server's IP address |
| `sv_hideinactivegames` | `1` (not built) | - | - | - | - | Don't show known games that currently have no servers in html listings |
| `sv_highchars` | `1` | - | - | - | - |  |
| `sv_http` | `0` | - | - | - | - |  |
| `sv_http_port` | `80` | - | - | - | - |  |
| `sv_idealpitchscale` | - | `0.8` | `0.8` | `0.8` | `0.8` | How far the view tilts on stairs, without a mouse |
| `sv_init_frame_count` | - | - | - | `2` | - | number of frames to run to allow everything to settle before letting clients connect |
| `sv_jumpstep` | - | - | - | `0` | - | whether you can step up while jumping |
| `sv_lagreporting_always` | - | - | - | `0` | - | report lag even in singleplayer, listen, an empty dedicated server, or during intermission |
| `sv_lagreporting_strict` | - | - | - | `0` | - | log any extra frames run to catch up after a holdup (only applies when sv\_maxphysicsframesperserverframe > 1) |
| `sv_legacy_bbox_expand` | - | - | - | `1` | - | before linking an entity to the area grid, decrease its mins and increase its maxs by '1 1 1', or '15 15 1' if it has flag |
| `sv_limittics` | `3` | - | - | - | - | The maximum number of ticks that may be run within a frame, to allow the server to catch up if it stalled or if sv\_maxtic is |
| `sv_loadentfiles` | `1` | - | - | - | - |  |
| `sv_loadentfiles_dir` | "" | - | - | - | - |  |
| `sv_mapformat_is_quake2` | - | - | - | `0` | - | indicates the current map is q2bsp format (useful to know because of different entity behaviors, .frame on submodels and other |
| `sv_mapformat_is_quake3` | - | - | - | `0` | - | indicates the current map is q3bsp format (useful to know because of different entity behaviors) |
| `sv_maxairstrafespeed` | - | - | - | `0` | - | when set, replacement for sv\_maxairspeed when just strafing |
| `sv_maxdrate` | `500000` | - | - | - | - | This cvar controls the maximum number of bytes sent to each player per second while that player is downloading |
| `sv_maxgames` | `100` (not built) | - | - | - | - | Limits the number of games that may be known |
| `sv_maxphysicsframesperserverframe` | - | - | - | `10` | - | maximum number of physics frames per server frame |
| `sv_maxrate` | `50000` | - | - | `1000000` | - | This controls the maximum number of bytes any indivual player may receive (when not downloading) |
| `sv_maxservers` | `10000` (not built) | - | - | - | - | Limits the number of servers (total from all games) that may be known |
| `sv_minping` | "" | - | - | - | - | Simulate fake lag for any players with a ping under the value specified here |
| `sv_motd1` | "" | - | - | - | - |  |
| `sv_motd2` | "" | - | - | - | - |  |
| `sv_motd3` | "" | - | - | - | - |  |
| `sv_motd4` | "" | - | - | - | - |  |
| `sv_nailhack` | `1` | - | - | - | - | If set to 1, disables the nail entity networking optimisation |
| `sv_namechangetimer` | - | - | - | `5` | - | how often to allow name changes, in seconds (prevents people from using animated names and other tricks |
| `sv_netsort` | - | - | `1` | - | - | Send what matters most first when not all fits |
| `sv_nopvs` | `0` | - | - | - | - | Set to 1 to ignore pvs on the server |
| `sv_onlycsqcnetworking` | - | - | - | `0` | - | disables legacy entity networking code for higher performance (except on clients, which can still be legacy) |
| `sv_phs` | `1` | - | - | - | - | If 1, do not use the phs |
| `sv_playermodelchecks` | `0` | - | - | - | - |  |
| `sv_playerslots` | "" | - | - | - | - | `"Specify maximum number of player/spectator/bot slots, new value takes effect on the next map (this may result in players |
| `sv_protocol` | "" | - | - | - | - | Specifies which protocol extensions to force |
| `sv_protocol_nq` | "" | - | - | - | - | Specifies the default protocol to use for new NQ clients |
| `sv_protocolname` | - | - | - | `DP7` | - | selects network protocol to host for (values include QUAKE, QUAKEDP, NEHAHRAMOVIE, DP1 and up) |
| `sv_pupglow` | "" | - | - | - | - | Instructs clients to enable hexen2-style powerup pulsing |
| `sv_pure` | "" | - | - | - | - | The most evil cvar in the world, many clients will ignore this |
| `sv_qcstats` | - | - | - | `0` | - | Disables engine sending of stats 220 and above, for use by certain games such as Xonotic, NOTE |
| `sv_qwmasterslave1` | "" (not built) | - | - | - | - | Specifies a different (quakeworld-protocol) master from which to steal server listings |
| `sv_qwmasterslave2` | "" (not built) | - | - | - | - | Specifies a different (quakeworld-protocol) master from which to steal server listings |
| `sv_qwmasterslave3` | "" (not built) | - | - | - | - | Specifies a different (quakeworld-protocol) master from which to steal server listings |
| `sv_random_seed` | - | - | - | "" | - | random seed; when set, on every map start this random seed is used to initialize the random number generator |
| `sv_rconlim` | `4` | - | - | - | - | Blocks repeated (invalid) rcon attempts |
| `sv_readlevel` | `0` | - | - | - | - |  |
| `sv_readonlyworld` | `1` | - | - | - | - |  |
| `sv_realip_kick` | `0` | - | - | - | - | Kicks clients if their realip could not be validated to the level specified by sv\_getrealip |
| `sv_realip_timeout` | `10` | - | - | - | - |  |
| `sv_realiphostname_ipv4` | "" | - | - | - | - | This is the server's public ip:port |
| `sv_realiphostname_ipv6` | "" | - | - | - | - | This is the server's public ip:port |
| `sv_reliable_sound` | `0` | - | - | - | - | Causes all sounds to be sent reliably, so they will not be missed due to packetloss |
| `sv_reportheartbeats` | `2` | `0` | - | - | - | Print a notice each time a heartbeat is sent to a master server |
| `sv_resetparms` | `0` | - | - | - | - |  |
| `sv_rollangle` | - | - | - | `2.0` | - | how much to tilt the view when strafing |
| `sv_rollspeed` | - | - | - | `200` | - | how much strafing is necessary to tilt the view |
| `sv_savefmt` | "" | - | - | - | - | Specifies the format used for the saved game |
| `sv_sendentities_csqc_randomize_order` | - | - | - | `1` | - | Randomize the order of sending CSQC entities (should behave better when packet size or bandwidth limits are exceeded) |
| `sv_serverip` | "" | - | - | - | - | Set this cvar to the server's public ip address if the server is behind a firewall and cannot detect its own public address |
| `sv_showconnectionlessmessages` | `0` | - | - | - | - | Display a line describing each connectionless message that arrives on the server |
| `sv_showpredloss` | `0` | - | - | - | - | Print messages whenever input frames are ignored or forced serverside, to prevent speedcheats or hover cheats |
| `sv_slaverequery` | `120` (not built) | - | - | - | - | Requery slave masters at this frequency |
| `sv_sortlist` | `3` (not built) | - | - | - | - | Controls sorting of the http output |
| `sv_specprint` | `3` | - | - | - | - | Bitfield that controls which player events spectators see when tracking that player |
| `sv_spectalk` | `1` | - | - | - | - |  |
| `sv_sql_defaultdb` | "" | - | - | - | - |  |
| `sv_sql_driver` | "" | - | - | - | - |  |
| `sv_sql_host` | `127.0.0.1` | - | - | - | - |  |
| `sv_sql_password` | "" | - | - | - | - |  |
| `sv_sql_username` | "" | - | - | - | - |  |
| `sv_status_privacy` | - | - | - | `0` | - | do not show IP addresses in 'status' replies to clients |
| `sv_status_show_qcstatus` | - | - | - | `0` | - | show the 'qcstatus' field in status replies, not the 'frags' field |
| `sv_threaded` | - | - | - | `0` | - | enables a separate thread for server code, improving performance, especially when hosting a game while playing, EXPERIMENTAL, |
| `sv_timer` | "" | - | - | - | - |  |
| `sv_userinfo_bytelimit` | `8192` | - | - | - | - | This is the maximum number of bytes that may be stored into each user's userinfo |
| `sv_userinfo_keylimit` | `128` | - | - | - | - | This is the maximum number of userinfo keys each user may create |
| `sv_wallfriction` | `1` | - | - | `1` | - | Additional friction when running into walls |
| `sv_warsowbunny_accel` | - | - | - | `0.1585` | - | how fast you accelerate until after reaching sv\_maxspeed (it gets harder as you near sv\_warsowbunny\_topspeed) |
| `sv_warsowbunny_airforwardaccel` | - | - | - | `1.00001` | - | how fast you accelerate until you reach sv\_maxspeed |
| `sv_warsowbunny_backtosideratio` | - | - | - | `0.8` | - | lower values make it easier to change direction without losing speed; the drawback is "understeering" in sharp turns |
| `sv_warsowbunny_topspeed` | - | - | - | `925` | - | soft speed limit (can get faster with rjs and on ramps) |
| `sv_warsowbunny_turnaccel` | - | - | - | `0` | - | max sharpness of turns (also master switch for the sv\_warsowbunny\_\* mode; set this to 9 to enable) |
| `sv_worldbasename` | - | - | - | "" | - | name of current worldmodel without maps/ prefix or extension |
| `sv_worldmessage` | - | - | - | "" | - | title of current level |
| `sv_worldname` | - | - | - | "" | - | name of current worldmodel |
| `sv_worldnamenoextension` | - | - | - | "" | - | name of current worldmodel without extension |
| `sv_writelevel` | `35` | - | - | - | - | Specifies the required trust level at which user accounts may write to the user-specific subdir of /uploads/USERNAME/\* |
| `sv_writepicture_quality` | - | - | - | `10` | - | WritePicture quality offset (higher means better quality, but slower) |
| `sys_ticrate` | - | `0.05` | `0.05` | `0.01388889` | `0.01388889` | Seconds of a dedicated server's frame |
| `team` | "" | - | - | `none` | - | QW team (4 character limit, example |
| `teamcolor` | - | - | - | - | `off` | Force the colours of your team |
| `teamplay` | "" | `0` | `0` | `0` | `0` | Rules for teams, as the mod reads them |
| `teamskin` | - | - | - | - | "" | Force the skins of your team |
| `timelimit` | "" | `0` | `0` | `0` | `0` | The level ends after so many minutes |
| `votelevel` | `0` | - | - | - | - | This is the restriction level of commands that players may vote for |
| `voteminimum` | `4` | - | - | - | - | At least this many players must vote the same way for the vote to pass |
| `votepercent` | `-1` | - | - | - | - | At least this percentage of players must vote the same way for the vote to pass |
| `votetime` | `10` | - | - | - | - | Votes will be discarded after this many minutes |
| `watervis` | "" | - | - | - | - |  |

## Files, configs and the program

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `_cl_disconnectreason` | "" | - | - | - | - | This cvar contains the reason for the last disconnection, so that mod menus can know why things failed |
| `_cl_voip_capturedevice_opts` | "" | - | - | - | - | The possible audio capture devices, in "value" "description" pairs, for gamecode to read |
| `_host_isclient` | - | - | - | `0` | - | If 1, clientside is active |
| `_pext_infoblobs` | `0` | - | - | - | - | RENAME ME WHEN STABLE |
| `_pext_lerptime` | `0` | - | - | - | - | RENAME ME WHEN STABLE |
| `_pext_vrinputs` | `0` | - | - | - | - | RENAME ME WHEN STABLE |
| `_q3bsp_bihtraces` | `0` | - | - | - | - | Uses runtime-generated bih collision culling for faster traces |
| `_s_device_opts` | "" | - | - | - | - | The possible audio output devices, in "value" "description" pairs, for gamecode to read |
| `cfg_reload_on_gamedir` | `1` | - | - | - | - |  |
| `cfg_save_aliases` | `1` | - | - | - | - | If 1, saves aliases to configs |
| `cfg_save_all` | "" | - | - | - | - | If 1, cfg\_save ALWAYS saves all cvars |
| `cfg_save_auto` | `0` | - | - | - | - | If 1, the config will automatically be saved and without prompts |
| `cfg_save_binds` | `1` | - | - | - | - | If 1, saves all key bindings to configs |
| `cfg_save_buttons` | `0` | - | - | - | - | If 1, saves the state of things such as +mlook or +forward to configs |
| `cfg_save_infos` | `1` | - | - | - | - | If 1, saves userinfo and serverinfo to configs |
| `cfg_save_name` | `fte` | - | - | - | - | This is the config name that is saved by default when no argument is specified |
| `classic` | - | - | - | - | `0` | Have it look and feel as in 1996 |
| `cl_warncmd` | `1` | `1` | - | - | - | Say when a command isn't known |
| `cmd_allowaccess` | `0` | - | - | - | - |  |
| `cmd_gamecodelevel` | set by the build | - | - | - | - |  |
| `cmdline` | - | "" | "" | `0` | - | The command line. Read only |
| `com_fullgamename` | "" | - | - | - | - | The filesystem is trying to run this game |
| `com_gamedirnativecode` | `0` | - | - | - | - | `FULLENGINENAME" blocks all downloads of files with a .dll or .so extension, however other engines (eg |
| `com_parseutf8` | `1` | - | - | - | - | Interpret console messages/playernames/etc as UTF-8 |
| `d_lodbias` | `0` | - | - | - | - | Biases choice of mipmap levels |
| `d_mipcap` | `0 1000` | - | - | - | - | Specifies the range of mipmap levels to use |
| `developer` | `1` | `0` | `0` | `0` | `0` | Say more, for those who make mods |
| `developer_curl` | - | - | - | `0` | - | whether verbose libcurl output should be printed to stderr |
| `developer_entityparsing` | - | - | - | `0` | - | prints detailed network entities information each time a packet is received |
| `developer_extra` | - | - | - | `0` | - | prints additional debugging messages, often very verbose! |
| `developer_font` | - | - | - | `0` | - | prints debug messages about fonts |
| `developer_insane` | - | - | - | `0` | - | prints huge streams of information about internal workings, entire contents of files being read/written, etc |
| `developer_loadfile` | - | - | - | `0` | - | prints name and size of every file loaded via the FS\_LoadFile function (which is almost everything) |
| `developer_loading` | - | - | - | `0` | - | prints information about files as they are loaded or unloaded successfully |
| `developer_memory` | - | - | - | `0` | - | prints debugging information about memory allocations |
| `developer_memorydebug` | - | - | - | `0` | - | enables memory corruption checks (very slow) |
| `developer_memorylargerthanmb` | - | - | - | `16` | - | prints debugging information about memory allocations over this size |
| `developer_networkentities` | - | - | - | `0` | - | prints received entities, value is 0-10 (higher for more info, 10 being the most verbose) |
| `developer_networking` | - | - | - | `0` | - | prints all received and sent packets (recommended only for debugging) |
| `developer_texturelogging` | - | - | - | `0` | - | produces a textures.log file containing names of skins and map textures the engine tried to load |
| `devstats` | - | `0` | `0` | - | - | Show counts of entities, polygons and so on |
| `drate` | `3000000` | - | - | - | - | A rough measure of the bandwidth to try to use while downloading (in bytes per second) |
| `dtls_psk_hint` | "" | - | - | - | - | For DTLS-PSK handshakes |
| `dtls_psk_key` | "" | - | - | - | - | For DTLS-PSK handshakes |
| `dtls_psk_user` | "" | - | - | - | - | For DTLS-PSK handshakes |
| `edit_addcr` | "" | - | - | - | - | make sure that each line ends with a \\r (on save) |
| `edit_stripcr` | `1` | - | - | - | - | remove \\r from eols (on load) |
| `ezcompat_markup` | `1` | - | - | - | - | Attempt compatibility with ezquake's text markup.0 |
| `ffov` | "" | - | - | - | - | Allows you to set a specific field of view for when a custom projection is specified |
| `forceqmenu` | `0` | - | - | `0` | `0` | enables the quake menu instead of the quakec menu.dat (if present) |
| `fs_basepath` | "" | - | - | - | - | Provided for Q2/Q3 compat |
| `fs_cache` | `1` | - | - | - | - | 0: Do individual lookups |
| `fs_empty_files_in_pack_mark_deletions` | - | - | - | `0` | - | if enabled, empty files in a pak/pk3 count as not existing but cancel the search in further packs, effectively allowing patch |
| `fs_game` | "" | - | - | - | - | Provided for Q2 compat |
| `fs_gamedir` | - | - | - | "" | - | the list of currently selected gamedirs (use the 'gamedir' command to change this) |
| `fs_gamepath` | "" | - | - | - | - | Provided for Q2/Q3 compat |
| `fs_hidesyspaths` | `1` | - | - | - | - | 0: Show system paths in console prints that might appear in screenshots or video capture |
| `fs_homepath` | "" | - | - | - | - | Provided for Q2/Q3 compat |
| `fs_packageprioritisation` | `1` | - | - | - | - | Favours the package that is |
| `fs_unload_dlcache` | - | - | - | `1` | - | if enabled, unload dlcache's loaded pak/pk3 files when changing server and/or map WARNING |
| `fs_zip_password` | `thisispublic` | - | - | - | - |  |
| `gameversion` | "" | - | - | `0` | - | gamecode version for server browsers |
| `gameversion_max` | "" | - | - | `-1` | - | gamecode version for server browsers |
| `gameversion_min` | "" | - | - | `-1` | - | gamecode version for server browsers |
| `hand` | "" | - | - | - | - | For gamecode to know which hand to fire from |
| `host_framerate` | - | `0` | `0` | `0` | `0` | A fixed time for each frame |
| `host_limitlocal` | - | - | - | `0` | - | whether to apply rate limiting to the local player in a listen server (only useful for testing) |
| `host_speeds` | `0` | `0` | `0` | `0` | `0` | Show what a frame's time goes to |
| `ipautodump` | `0` | - | - | - | - | Enables dumping the 'iplog.txt' file, which contains a log of usernames seen for a given IP, which is useful for detecting |
| `itburnsitburnsmakeitstop` | `0` | - | - | - | - | Ouch |
| `leftisright` | `0` | - | - | - | - |  |
| `locksession` | - | - | - | `0` | - | Lock the session? |
| `mapname` | "" | - | - | - | - | Cvar that holds the short name of the current map, for scripting type stuff |
| `model` | "" | - | - | - | - |  |
| `pext_predinfo` | `1` | - | - | - | - | Enables some extra things to support prediction over NQ protocols |
| `pext_replacementdeltas` | `1` | - | - | - | - | Enables the use of alternative nack-based entity deltas |
| `playermodel` | - | - | - | "" | - | current player model in Nexuiz/Xonotic |
| `playerskin` | - | - | - | "" | - | current player skin in Nexuiz/Xonotic |
| `plug_loaddefault` | `1` | - | - | - | - | 0: Load plugins only via explicit plug\_load commands 1 |
| `plug_sbar` | `0` | - | - | - | - | Controls whether plugins are allowed to draw the hud, rather than the engine (when allowed by csqc) |
| `pushlatency` | `-999` | - | - | - | - |  |
| `q3bsp_ignorestyles` | `0` | - | - | - | - | Ignores multiple lightstyles in Raven's q3bsp variant(and derivatives) for better batch/rendering performance |
| `q3bsp_mergelightmaps` | `1` | - | - | - | - | Specifies whether to merge lightmaps into atlases in order to boost performance |
| `q3bsp_surf_meshcollision_flag` | `0x80000000` | - | - | - | - | The surfaceparm flag(s) that enables q3bsp trisoup collision |
| `q3bsp_surf_meshcollision_force` | `0` | - | - | - | - | Force mesh-based collisions on all q3bsp trisoup surfaces |
| `sbar_teamstatus` | `1` | - | - | - | - | Display the last team say from each of your team members just above the sbar area |
| `sessionid` | - | - | - | "" | - | ID of the current session (use the -sessionid parameter to set it); this is always either empty or begins with a dot (.) |
| `showpackets` | `0` | - | - | - | - |  |
| `skyroom` | "" | - | - | - | - | Specifies the center position of the skyroom's view |
| `sys_clockprecision` | `1` | - | - | - | - | Attempts to control windows' interrupt interval, in milliseconds |
| `sys_clocktype` | "" | - | - | - | - | Controls which system clock to base timings from |
| `sys_colorconsole` | `1` | - | - | - | - | Parse colour escapes, with ansi colours on stdout |
| `sys_colortranslation` | - | - | - | `1` | - | terminal console color translation (supported values |
| `sys_debugsleep` | - | - | - | `0` | - | write requested and attained sleep times to standard output, to be used with gnuplot |
| `sys_disableTaskSwitch` | `0` | - | - | - | - |  |
| `sys_disableWinKeys` | `0` | - | - | - | - |  |
| `sys_extrasleep` | `0` | - | - | - | - |  |
| `sys_highpriority` | `0` | - | - | - | - | Controls the process priority |
| `sys_keepscreenon` | `1` | - | - | - | - | If set, the screen will never darken |
| `sys_libdir` | - | - | - | "" | - | Default engine library directory |
| `sys_linebuffer` | `1` | - | - | - | - |  |
| `sys_memsize_physical` | - | - | - | "" | - | physical memory size in MB (or empty if unknown) |
| `sys_memsize_virtual` | - | - | - | "" | - | virtual memory size in MB (or empty if unknown) |
| `sys_nostdout` | `0` | - | - | - | - |  |
| `sys_orientation` | `landscape` | - | - | - | - | Specifies what angle to render quake at |
| `sys_osk` | `0` | - | - | - | - | Enables support for text input |
| `sys_platform` | set by the build | - | - | - | - |  |
| `sys_specialcharactertranslation` | - | - | - | `1` | - | terminal console conchars to ASCII translation (set to 0 if your conchars.tga is for an 8bit character set or if you want raw |
| `sys_stdout` | - | - | - | `1` | - | 0: nothing is written to stdout (-nostdout cmdline option sets this), 1 |
| `sys_stdout_blocks` | - | - | - | `0` | - | 1: writes to stdout and stderr streams will block (causing a stutter or complete halt) if the buffer is full, ensuring no |
| `sys_throttle` | - | `0.02` | - | - | - | Seconds to rest between frames |
| `sys_timestamps` | `0` | - | - | - | - | Show timesamps on stdout prints |
| `sys_usenoclockbutbenchmark` | - | - | - | `0` | - | don't use ANY real timing, and simulate a clock (for benchmarking); the game then runs as fast as possible |
| `sys_usequeryperformancecounter` | - | - | - | `1` | - | use windows QueryPerformanceCounter timer (which has issues on systems lacking constant-rate TSCs synchronised across all |
| `sys_usesdldelay` | - | - | - | `0` | - | use SDL\_Delay() (low precision, for debugging) |
| `sys_usesdlgetticks` | - | - | - | `0` | - | use SDL\_GetTicks() timer (low precision, for debugging) |
| `taskqueue_maxthreads` | - | - | - | `32` | - | maximum number of threads to start up as needed based on task count |
| `taskqueue_minthreads` | - | - | - | `0` | - | minimum number of threads to keep active for executing tasks |
| `taskqueue_tasksperthread` | - | - | - | `4000` | - | expected amount of work that a single thread can do in a frame - the number of threads being used depends on the average |
| `timeformat` | - | - | - | `[%Y-%m-%d %H:%M:%S]` | - | time format to use on timestamped console messages |
| `timescale` | `1` | - | - | - | - |  |
| `timestamps` | - | - | - | `0` | - | prints timestamps on console messages |
| `utf8_enable` | `0` | - | - | `0` | - | When 1, changes the qc builtins to act upon codepoints instead of bytes |
| `v2_enabled` | `2` | - | - | - | - |  |
| `v2_scalex` | `0.25` | - | - | - | - |  |
| `v2_scaley` | `0.25` | - | - | - | - |  |
| `v2_x` | `0` | - | - | - | - |  |
| `v2_y` | `0` | - | - | - | - |  |
| `v2_yaw` | `180` | - | - | - | - |  |
| `v3_enabled` | `2` | - | - | - | - |  |
| `v3_scalex` | `0.25` | - | - | - | - |  |
| `v3_scaley` | `0.25` | - | - | - | - |  |
| `v3_x` | `0.25` | - | - | - | - |  |
| `v3_y` | `0` | - | - | - | - |  |
| `v3_yaw` | `90` | - | - | - | - |  |
| `v4_enabled` | `2` | - | - | - | - |  |
| `v4_scalex` | `0.25` | - | - | - | - |  |
| `v4_scaley` | `0.25` | - | - | - | - |  |
| `v4_x` | `0.5` | - | - | - | - |  |
| `v4_y` | `0` | - | - | - | - |  |
| `v4_yaw` | `270` | - | - | - | - |  |
| `v5_enabled` | `2` | - | - | - | - |  |
| `v5_scalex` | `0.25` | - | - | - | - |  |
| `v5_scaley` | `0.25` | - | - | - | - |  |
| `v5_x` | `0.75` | - | - | - | - |  |
| `v5_y` | `0` | - | - | - | - |  |
| `v5_yaw` | `0` | - | - | - | - |  |
| `worker_count` | "" | - | - | - | - | Specifies the number of worker threads to utilise |
| `worker_flush` | `1` | - | - | - | - | If set, process the entire load queue, loading stuff faster but at the risk of stalling the main thread |
| `worker_sleeptime` | `0` | - | - | - | - | Causes workers to sleep for a period of time after each job |

## Players, chat and teams

| Setting | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `_cl_color` | - | - | `0` | `0` | `0` | The player's colours, as kept between games |
| `_cl_info` | - | - | - | - | "" | Other details of the player, as kept between games |
| `_cl_name` | - | - | `player` | `player` | `player` | The player's name, as kept between games |
| `_cl_playerclass` | - | - | - | - | `1` | Hexen II: the player's class, as kept between games |
| `auth_validateclients` | `1` | - | - | - | - |  |
| `b_switch` | "" | - | - | - | - |  |
| `baseskin` | "" | - | - | - | "" | The name of the player skin to use as a fallback |
| `bottomcolor` | `12` | "" | - | `0` | - | The colour of the trousers |
| `cl_aliasoverlap` | `1` | - | - | - | - | Rename new aliases if they would override cvar names |
| `cl_cdkey` | set by the build | - | - | - | - |  |
| `cl_chatmode` | `2` | - | - | - | - | 0(nq) - everything is assumed to be a console command |
| `cl_chatsound` | `1` | - | - | - | - |  |
| `cl_confirmquit` | - | - | `2` | - | - | Ask before quitting: 1 simply, 2 as Quake does |
| `cl_countpendingpl` | `0` | - | - | - | - | If set to 1, packet loss percentages will show packets still in transit as lost, even if they might still be received |
| `cl_enemychatsound` | `misc/talk.wav` | - | - | - | - |  |
| `cl_fakeframes` | `0` | - | - | - | - | Slow GPU? Want to see higher framerates get reported! |
| `cl_fullpitch` | `0` | - | - | - | - | When set, attempts to unlimit the default view pitch |
| `cl_gameclock` | `0` | - | - | - | - |  |
| `cl_gameclock_x` | `0` | - | - | - | - |  |
| `cl_gameclock_y` | `-1` | - | - | - | - |  |
| `cl_iplog_name` | - | - | - | `darkplaces_iplog.txt` | - | name of iplog file containing player addresses for iplog\_list command and automatic ip logging when parsing status command |
| `cl_joinbeforedownloadsfinish` | - | - | - | `1` | - | if non-zero the game will begin after the map is loaded before other downloads finish |
| `cl_keypad` | `1` | - | - | - | - |  |
| `cl_legacystains` | `1` | - | - | - | - | WARNING: this cvar will default to 0 and later removed at some point |
| `cl_model_bobbing` | `0` | - | - | - | - | Makes rotating pickup items bob too |
| `cl_movecliptokeyboard` | - | - | - | `0` | - | if set to 1, any move is clipped to the nine keyboard states; if set to 2, only the direction is clipped, not the amount |
| `cl_mwheelpitch` | - | - | `5` | - | - | Degrees that the wheel turns the view up or down |
| `cl_noblink` | `0` | - | - | - | - | Disable the b text blinking feature |
| `cl_nofake` | `2` | - | - | - | - | value 0: permits \\r chars in chat messages value 1 |
| `cl_parsewhitetext` | `1` | - | - | - | - | When parsing chat messages, enable support for messages like |
| `cl_part_density_fade` | `1024` | - | - | - | - | Specifies the distance over which ssqc pointparticles density fades from all to none |
| `cl_part_density_fade_start` | `1024` | - | - | - | - | Specifies the distance at which ssqc's pointparticles will start to get less dense |
| `cl_playerclass` | "" | - | - | - | - |  |
| `cl_proxyaddr` | "" | - | - | - | - |  |
| `cl_pure` | `0` | - | - | - | - | 0=standard quake rules |
| `cl_readpicture_force` | - | - | - | `0` | - | when enabled, the low quality pictures read by ReadPicture() are preferred over the high quality pictures on the file system |
| `cl_screenshotname` | - | - | `screenshots/%map%_%date%_%time%` | - | - | How screenshots are named |
| `cl_sendchatstate` | `1` | - | - | - | - | Announce your chat state to the server in a privacy-violating kind of way |
| `cl_solid_players` | `1` | - | - | - | - | Consider other players as solid for player prediction |
| `cl_splitscreen` | `0` | - | - | - | `0` | Enables splitscreen support |
| `cl_stairsmoothspeed` | - | - | - | `160` | - | how fast your view moves upward/downward when running up/down stairs |
| `cl_standardchat` | `0` | - | - | - | - | Disables auto colour coding in chat messages |
| `cl_standardmsg` | `0` | - | - | - | - | Disables auto colour coding in console prints |
| `cl_startmenu` | - | - | `1` | - | - | Open the menu at the start, and not demos |
| `cl_teamchatsound` | `misc/talk.wav` | - | - | - | - |  |
| `cl_threadedphysics` | `0` | - | - | - | - | When set, client input frames are generated and sent on a worker thread |
| `cl_titlestats` | - | - | `1` | - | - | Kills and secrets in the window's title |
| `cl_viewmodel_scale` | - | - | - | `1` | - | changes size of gun model, lower values prevent poking into walls but cause strange artifacts on lighting and especially |
| `cl_vrui_force` | `0` | - | - | - | - | Force the use of VR UIs, even with no VR headset active |
| `cl_vrui_lock` | `1` | - | - | - | - | Controls how the UI is positioned when using VR/XR |
| `enemycolor` | - | - | - | - | `off` | Force the colours of enemies |
| `enemyskin` | - | - | - | - | "" | Force the skins of enemies |
| `ignore_flood` | `0` | - | - | - | - | Provides a way to reduce inbound spam from flooding out your chat (dupe messages are ignored) |
| `ignore_flood_duration` | `4` | - | - | - | - | Time limit for inbound messages to be considered duplicates |
| `ignore_mode` | `0` | - | - | - | - |  |
| `ignore_opponents` | `0` | - | - | - | - | 0: Don't ignore chat from enemies |
| `ignore_qizmo_spec` | `0` | - | - | - | - |  |
| `ignore_spec` | `0` | - | - | - | - | 0: Never ignore spectators |
| `locs_enable` | - | - | - | `1` | - | enables replacement of certain % codes in chat messages |
| `locs_show` | - | - | - | `0` | - | shows defined locations for editing purposes |
| `msg` | `1` | - | - | - | - | Filter console prints/messages |
| `msg_filter` | `0` | - | - | - | - | Filter out chat messages |
| `msg_filter_frags` | `0` | - | - | - | - | Prevents frag messages from appearing on the console |
| `name` | `Player` | `player` | - | - | - | The player's name |
| `noaim` | "" | - | - | `1` | - | QW option to disable vertical autoaim |
| `noskins` | `0` | - | - | - | `0` | Don't use players' own skins |
| `pmodel` | - | - | - | `0` | - | current player model number in nehahra |
| `qport` | - | - | - | `0` | - | identification key for playing on qw servers (allows you to maintain a connection to a quakeworld server even if your port |
| `qport_` | `0` | - | - | - | - |  |
| `rate` | `30000` | - | - | `20000` | - | A rough measure of the bandwidth to try to use while playing |
| `rate_burstsize` | - | - | - | `1024` | - | rate control burst size |
| `ruleset` | `none` | - | - | - | - | Known rulesets are |
| `ruleset_allow_fbmodels` | `0` | - | - | - | - | `"When 1, allows all models to be displayed fullbright, completely ignoring the lightmaps |
| `ruleset_allow_frj` | `1` | - | - | - | - | `"Specifies whether Forward-Rocket-Jump scripts are allowed in the current ruleset |
| `ruleset_allow_in` | `1` | - | - | - | - |  |
| `ruleset_allow_larger_models` | `1` | - | - | - | - | `"Enforces a maximum bounds limit on models, to prevent the use of additional spikes attached to the model from being used as |
| `ruleset_allow_localvolume` | `1` | - | - | - | - | `"Allows the use of the snd\_playersoundvolume cvar |
| `ruleset_allow_modified_eyes` | `0` | - | - | - | - | `"When 0, completely hides progs/eyes.mdl if it is not strictly identical to vanilla quake."RULESETADVICE` |
| `ruleset_allow_overlong_sounds` | `1` | - | - | - | - | `"A setting of 0 will block the use of extra-long pickup sounds as item respawn timers."RULESETADVICE` |
| `ruleset_allow_packet` | `1` | - | - | - | - | `"If 0, network packets sent via the 'packet' command will be blocked |
| `ruleset_allow_particle_lightning` | `1` | - | - | - | - | `"A setting of 0 blocks using the particle system to replace lightning gun trails |
| `ruleset_allow_playercount` | `1` | - | - | - | - | `"Specifies whether teamplay triggers that count nearby players are allowed in the current ruleset."RULESETADVICE` |
| `ruleset_allow_semicheats` | `1` | - | - | - | - | `"If 0, this blocks a range of cvars that are marked as semi-cheats |
| `ruleset_allow_sensitive_texture_replacements` | `1` | - | - | - | - | `"Allows the replacement of certain model textures (as well as the models themselves) |
| `ruleset_allow_shaders` | `1` | - | - | - | - | `"When 0, this completely disables the use of external shader files, preventing custom shaders from being used for |
| `ruleset_allow_watervis` | `1` | - | - | - | - | `"When 0, this enforces ugly opaque water."RULESETADVICE` |
| `skin` | "" | - | - | "" | - | QW player skin name (example |
| `topcolor` | `13` | "" | - | `0` | - | The colour of the shirt |
| `tp_disputablemacros` | `1` | - | - | - | - |  |
| `w_switch` | "" | - | - | - | - |  |

## FTEQW's plugins

These settings exist only with the plugin.

| Setting | Plugin | Default | |
|---|---|---|---|
| `developer` | avplug | `0` | Developer spam |
| `ffmpeg_audiodecoder_wip` | avplug | `1` | Enables the use of ffmpeg's decoder for pure audio files |
| `physics_bullet_framerate` | bullet | `60` | Bullet physics run at a fixed framerate in order to preserve numerical stability (interpolation is used to smooth out the result) |
| `physics_bullet_maxiterationsperframe` | bullet | `10` | FIXME: should be 1 when CCD is working properly |
| `r_meshpitch` | bullet | `-1` |  |
| `cef_allowcvars` | cef | `0` |  |
| `cef_allowplugins` | cef | `0` |  |
| `cef_devtools` | cef | `0` |  |
| `cef_incognito` | cef | `0` |  |
| `cl_multiview` | ezhud | `0` |  |
| `cl_weaponpreselect` | ezhud | `0` |  |
| `hud_digits_trim` | ezhud | `1` |  |
| `hud_editor_allowalign` | ezhud | `1` |  |
| `hud_editor_allowmove` | ezhud | `1` |  |
| `hud_editor_allowplace` | ezhud | `1` |  |
| `hud_editor_allowresize` | ezhud | `1` |  |
| `hud_planmode` | ezhud | `0` |  |
| `hud_tp_need` | ezhud | `0` |  |
| `mvd_autohud` | ezhud | `0` |  |
| `tp_name_rlg` | ezhud | `rlg` |  |
| `tp_need_cells` | ezhud | `20` |  |
| `tp_need_ga` | ezhud | `50` |  |
| `tp_need_health` | ezhud | `50` |  |
| `tp_need_nails` | ezhud | `40` |  |
| `tp_need_ra` | ezhud | `50` |  |
| `tp_need_rockets` | ezhud | `5` |  |
| `tp_need_shells` | ezhud | `10` |  |
| `tp_need_weapon` | ezhud | `35687` |  |
| `tp_need_ya` | ezhud | `50` |  |
| `tp_weapon_order` | ezhud | `78654321` |  |
| `viewsize` | ezhud | `100` |  |
| `hl2_contents_remap` | hl2 | `/*solid*/SOLID /*window*/WINDOW...` | Specifies a table for hl2->internal contentbits (one entry for each source bit) |
| `hl2_displacement_scale` | hl2 | `1` | Multiplier for how far displacements can move |
| `hl2_favour_ldr` | hl2 | `0` | Favour LDR data instead of HDR (when both are present) |
| `hl2_lt_face` | hl2 | `-1` | TEST |
| `hl2_lt_scale` | hl2 | `256` | TEST |
| `hl2_lt_srgb_mag` | hl2 | `1` | TEST |
| `map_autoopenportals` | hl2 | `0` | When set to 1, force-opens all area portals |
| `map_noareas` | hl2 | `0` | Ignore areaportals |
| `r_novis` | hl2 | `0` | Multiplier for how far displacements can move |
| `irc_altnick` | irc | "" |  |
| `irc_config` | irc | `1` |  |
| `irc_debug` | irc | `0` |  |
| `irc_hostname` | irc | `localhost` |  |
| `irc_motd` | irc | `0` |  |
| `irc_nick` | irc | "" |  |
| `irc_quitmessage` | irc | "" |  |
| `irc_realname` | irc | `FTE IRC-Plugin` |  |
| `irc_timestamp` | irc | `0` |  |
| `irc_username` | irc | `FTE` |  |
| `net_ice_broker` | irc | "" |  |
| `net_ice_servers` | irc | "" |  |
| `xmpp_autoacceptinvites` | jabber | `0` |  |
| `xmpp_autoacceptjoins` | jabber | `0` |  |
| `xmpp_autoacceptvoice` | jabber | `0` |  |
| `xmpp_debug` | jabber | `0` |  |
| `xmpp_nostatus` | jabber | `0` |  |
| `xmpp_showstatusupdates` | jabber | `0` |  |
| `mod_gltf_fixbuggyanims` | models | `1` | Work around buggy exporters by merging animations that affect only a single bone |
| `mod_gltf_ignoretechniques` | models | `1` | Ignore the GLTF-1 model-specific glsl |
| `mod_gltf_loop` | models | `0` | This forces all gltf models to loop, instead of only when the last frame matches the first |
| `mod_gltf_privatematerials` | models | `0` | Add the model path to material names, to isolate them between different models |
| `mod_gltf_scale` | models | `30` | This defines the number of units per metre, in order to correctly load standard-scale gltf models |
| `mod_gltf_standardorientation` | models | `1` | Transform GLTF files from standard y-up to Quake's z-up orientation |
| `dtls_psk_hint` | net_ssl_openssl.c | "" |  |
| `dtls_psk_key` | net_ssl_openssl.c | "" |  |
| `dtls_psk_user` | net_ssl_openssl.c | "" |  |
| `xr_debug` | openxr.c | `0` | Controls whether to spam debug info or not |
| `xr_enable` | openxr.c | `1` | Controls whether to use openxr rendering or not |
| `xr_fingertracking` | openxr.c | `0` | Attempt to track individual finger joints |
| `xr_formfactor` | openxr.c | `head` | Controls which VR system to try to use |
| `xr_metresize` | openxr.c | `26.24671916` | Size of a metre in game units |
| `xr_skipregularview` | openxr.c | `1` | Skip rendering the regular view when OpenXR is active |
| `xr_viewconfig` | openxr.c | "" | Controls the type of view we aim for |
| `bot_enable` | quake3 | `1` | Controls whether bots may be used by the gamecode or not |
| `cl_c2sdupe` | quake3 | "" |  |
| `cl_cdkey` | quake3 | "" | Quake3 auth |
| `cl_downloadSize` | quake3 | `0` |  |
| `cl_nodelta` | quake3 | "" |  |
| `cl_shownet` | quake3 | "" |  |
| `g_gametype` | quake3 | "" |  |
| `sv_maxclients` | quake3 | "" |  |
