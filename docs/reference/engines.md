[All pages](../README.md) / Reference

# Five Quake engines compared

What FTEQW, QSS, Ironwail, DarkPlaces and bqtools can do, side by side.

This is a snapshot: FTEQW at commit `f09ac7c`, Quakespasm-Spiked (QSS) at `4c0c55f`, Ironwail at `d5979e2`, DarkPlaces at `d93f9c4` of [Xonotic's copy](https://github.com/xonotic/darkplaces), and bqtools at 0.1.6. All were read from their sources and not from running them. Something can be there and still not work, and a "No" can be code with a name that we didn't think of.

- [Settings](engines-settings.md): each one and its value at the start
- [Commands](engines-commands.md) of the console
- [QuakeC](engines-quakec.md): what a mod can use
- This page has the rest

## In numbers

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools |
|---|---|---|---|---|---|
| Settings | 1375 | 301 | 293 | 1426 | 228 |
| Commands | 580 | 176 | 170 | 274 | 199 |
| QuakeC builtins that do something | 728 | 346 | 124 | 377 | 571 |
| Extensions that `checkextension` knows | 229 | 89 | 1 | 225 | 143 |

A number says how much there is to set, not how good an engine is. bqtools does some things without a setting, and FTEQW has settings for things that the others don't do.

## What the words mean

| | Means |
|---|---|
| Yes | It's there, and on unless the player or the game's program says otherwise |
| Off | It's there, but off at the start |
| Partial | Some of it. The note says what |
| Not built | The code is there, but FTEQW's usual build leaves it out |
| No | We found nothing of it in the source |

## The picture

### Renderer backends

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| OpenGL / GLES renderer | Yes | Yes | Yes | Yes | Partial | bqtools: OpenGL ES 3 on Linux and Windows, if you ask for it with `vid_renderer gl`; Macs use Metal. FTEQW and QSS: desktop OpenGL. Ironwail needs desktop OpenGL 4.3; DarkPlaces uses OpenGL 3.2, or ES on some targets |
| Vulkan renderer | Yes | No | No | No | No | FTEQW: `vid_renderer` vk |
| Direct3D 9 / 11 renderer | Yes | No | No | No | No | FTEQW: Windows builds only. D3D8 only for Xbox |
| Metal renderer | No | No | No | No | Yes | bqtools: default on Apple silicon (`vid_renderer`) |
| Software renderer | Not built | No | No | No | Yes | `vid_renderer sw`, which uses all cores, or one in the browser. In FTEQW only its DOS build has one. Ironwail `r_softemu` only imitates the software look on the card |
| WebGL (browser build) | Yes | No | No | Yes | Yes | FTEQW: GL compiled to WebAssembly. bqtools: bqweb draws with WebGL 2 or on the processor. DarkPlaces: a separate Emscripten build, WebGL 2 |
| Headless (no-output) renderer | Yes | No | No | No | Partial | bqtools: render package draws into plain memory with no window. DarkPlaces dedicated server draws nothing |

### Lighting

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Quake lightmaps and lightstyles | Yes | Yes | Yes | Yes | Yes |  |
| Smoothed lightstyle animation | Off | No | Yes | Off | Yes | FTEQW: `r_lightstylesmooth` 0. bqtools fades lamps between steps, unless `r_light_quake` is 1. QSS: see `r_flatlightstyles`. `r_lerplightstyles`: 1 in Ironwail, 0 in DarkPlaces (realtime lights are smoothed either way) |
| Flatten flickering lights (`r_flatlightstyles`) | No | Yes | Yes | No | Yes | Ironwail `r_flatlightstyles` (0) |
| More than 64 lightstyles / LMSTYLE16 | Yes | Yes | No | Partial | Partial | bqtools has more than 64, but reads no `LMSTYLE16`. Ironwail stops at 64; DarkPlaces allows 256 but reads no `LMSTYLE16` |
| Dynamic lights (classic) | Yes | Yes | Yes | Yes | Yes | `r_dynamic`. QSS: `MAX_DLIGHTS` 64. bqtools' dynamic lights are round unless `r_light_quake` is 1, and stop at walls unless `r_dynamic_shadows` is 0. Limit 64 in Ironwail, 256 in DarkPlaces |
| Coloured dynamic lights | Yes | Yes | Partial | Yes | Yes | Ironwail: only the light of quad and pentagram is coloured |
| Flashblend balls (`gl_flashblend`) | Off | Off | No | Off | Off | `gl_flashblend` 0 everywhere. DarkPlaces `gl_flashblend` 0; Ironwail has none |
| Real-time lights for dynamic lights | Yes | No | No | Yes | No | FTEQW RTLIGHTS (on): `r_shadow_realtime_dlight` 1. DarkPlaces `r_shadow_realtime_dlight` 1 |
| Real-time world lighting | Off | No | No | Off | No | FTEQW: `r_shadow_realtime_world` 0. DarkPlaces `r_shadow_realtime_world` 0 |
| Shadow maps / stencil shadow volumes | Yes | No | No | Yes | Yes | FTEQW: `r_shadow_shadowmapping` 1, used by rtlights. DarkPlaces `r_shadow_shadowmapping` 1. bqtools: for up to four dynamic lights at once (`r_dynamic_shadows` 4) |
| `.rtlights` files (load, edit, save) | Yes | No | No | Yes | No | FTEQW: `r_editlights`, `r_editlights_save`. DarkPlaces `r_editlights`, `r_editlights_save` |
| Coronas | Off | No | No | Off | No | FTEQW: `r_coronas` 0. DarkPlaces `r_coronas` 0 |
| Coloured `.lit` (version 1) | Yes | Yes | Yes | Yes | Yes |  |
| HDR `.lit` (E5BGR9 samples) | Yes | Yes | No | No | Yes | FTEQW also looks for `.hdr`. QSS: `.lit` version 0x10001. Ironwail and DarkPlaces read only `.lit` version 1 |
| HDR lightmaps (BSPX `LIGHTING_E5BGR9`) | Yes | Yes | No | No | Yes | QSS uploads `GL_RGB9_E5` where the driver has it |
| HDR framebuffer / eye adaptation | Off | No | No | Off | No | FTEQW: `r_hdr_framebuffer` 0, `r_hdr_irisadaptation` 0. DarkPlaces `r_viewfbo` 0, `r_hdr_irisadaptation` 0 |
| Deluxemaps (`.lux`) | Yes | No | No | Partial | Yes | FTEQW: `r_deluxemapping` 1. bqtools uses it for reliefs and model lighting. DarkPlaces reads an external deluxemap only from `.dlit` beside a `.lit`, not `.lux` |
| BSPX LIGHTINGDIR (embedded deluxemap) | Yes | No | No | No | Yes |  |
| Generate lighting/.lit at load (`r_loadlit` 2/3) | Yes | No | No | Partial | No | FTEQW RUNTIMELIGHTING. bqtools has a separate compiler (bqlight), not at load time. DarkPlaces relights only on the `mod_generatelightmaps` command, in memory, not at load |
| Light grid (BSPX `LIGHTGRID_OCTREE`) for models | Yes | Yes | No | No | Yes | DarkPlaces has the Quake III light grid only |
| Overbright lighting (`gl_overbright`) | Yes | Yes | Yes | Yes | Yes | On by default in FTEQW, QSS and bqtools. Always on in Ironwail and DarkPlaces; no `gl_overbright` |
| Fullbright palette colours (`gl_fullbrights`) | Yes | Yes | Yes | Yes | Yes | FTEQW has no setting for it. `gl_fullbrights` in Ironwail, `r_fullbrights` in DarkPlaces |
| Bounced (indirect) light worked out while playing | No | No | No | Off | No | DarkPlaces `r_shadow_bouncegrid` 0 |

### Surface maps and materials

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Replacement wall textures | Yes | Yes | Yes | Yes | Yes | `textures/MAP/NAME`, then `textures/NAME`. `gl_load24bit` turns them off in FTEQW and QSS |
| Replacement model skins | Yes | Yes | Partial | Yes | Yes | `progs/NAME.mdl_0`. Ironwail: only for MD3 and MD5 models, not for `.mdl` itself |
| Glow / luma maps for replacements | Yes | Yes | Yes | Yes | Yes | _glow, _luma |
| Shirt / pants colour layers | Yes | Yes | No | Yes | No | _shirt, _pants |
| QuakeWorld player skins (PCX) and colours | Yes | Partial | Partial | Yes | Yes | QSS: colours yes; no QW `.pcx` skin loading. Ironwail: colours only, no QuakeWorld `.pcx` skins |
| Normal maps | Yes | No | No | Yes | Yes | _norm (FTEQW, bqtools; bqtools calls them reliefs). FTEQW shows them mainly under rtlights or with deluxemaps. DarkPlaces `_norm` |
| Height (bump) maps converted to normals | Yes | No | No | Yes | Yes | _bump. DarkPlaces `_bump`, `r_shadow_bumpscale_bumpmap` |
| Gloss / specular maps | Yes | No | No | Yes | Yes | _gloss. FTEQW `gl_specular` 0.3 also gives a faint shine without a map; bqtools gives none. DarkPlaces `_gloss`, `r_shadow_gloss` 1 |
| Reflect masks and cubemap reflections | Yes | No | No | Yes | No | BSPX ENVMAP/SURFENVMAP, _reflect. DarkPlaces `_reflect` masks with `dpreflectcube` in a shader script |
| Parallax (offset / relief) mapping | Off | No | No | Off | No | FTEQW: `r_glsl_offsetmapping` 0. DarkPlaces `r_glsl_offsetmapping` 0 |
| PBR materials | Off | No | No | No | No | FTEQW: `r_glsl_pbr` 0 (also used by glTF) |
| Q3 shader scripts (`.shader`) | Yes | No | No | Yes | No | FTEQW reads scripts/*.shader and shaders/*.shader, plus its own extensions. DarkPlaces reads `scripts/*.shader` |
| Custom GLSL / HLSL programs from game data | Yes | No | No | Partial | No | "program" keyword; also hlslprogram. DarkPlaces: game data can replace the engine's own `glsl/default.glsl`, not add programs per material |
| Detail textures | No | No | No | No | No | FTEQW has the code, but not in use |

### Textures, filtering and image formats

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `gl_texturemode` | Yes | Yes | Yes | Yes | Yes | Defaults differ: FTEQW linear-mipmap-linear; bqtools nn (sharp). `gl_texturemode` |
| Anisotropic filtering | Yes | Off | Yes | Off | Partial | `gl_texture_anisotropy`. bqtools: card renderers only. `gl_texture_anisotropy`: 8 in Ironwail, 1 (none) in DarkPlaces |
| `gl_picmip` | Yes | Yes | Yes | Yes | Yes | bqtools: applies to replacement and sky pictures. `gl_picmip` |
| TGA | Yes | Yes | Yes | Yes | Yes | bqtools searches replacement textures and skies as png, tga, jpg, pcx only |
| PNG | Yes | Yes | Yes | Yes | Yes |  |
| JPEG | Yes | Yes | Yes | Yes | Yes |  |
| PCX | Yes | Yes | Yes | Yes | Yes |  |
| DDS | Yes | Yes | No | Off | No | DarkPlaces `r_texture_dds_load` 0 |
| KTX / compressed GPU textures (ASTC, PKM, PVR) | Yes | No | No | No | No | FTEQW searches `.ktx` by default; astc/pkm/pvr load when named |
| BMP | Yes | No | No | No | Partial | FTEQW only by its full name. bqtools for the pictures of programs, not for replacements |
| WebP | No | No | No | No | Partial | bqtools for the pictures of programs, not for replacements |
| GIF | No | No | No | No | Partial | As WebP |
| PSD / XCF / EXR / HDR / PBM | Yes | No | No | No | No | FTEQW only by its full name |
| LMP as replacement/2D picture | Yes | Yes | Yes | Yes | Yes | bqtools: 2D pictures and skins, not textures of a level |
| Half-Life external WAD3 textures | Yes | No | No | Yes | Yes |  |
| Quake II `.wal` textures | Yes | No | No | Yes | Yes |  |
| Compress ordinary textures on the card at load | Off | No | Off | Off | No | FTEQW `gl_compress` 0; Ironwail `gl_compress_textures` 0; DarkPlaces `gl_texturecompression` 0 |
| Texture detail bias (LOD bias) | Yes | No | Yes | No | No | FTEQW `d_lodbias`; Ironwail `gl_lodbias` "auto" |

### Water, sky and fog

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Water warp surfaces | Yes | Yes | Yes | Yes | Yes | bqtools follows FTEQW defaultwarp |
| Water/lava/slime/tele alpha cvars | Yes | Yes | Yes | Partial | Yes | `r_wateralpha`, `r_lavaalpha`, `r_slimealpha`, `r_telealpha`. DarkPlaces has only `r_wateralpha` (water and slime; lava and teleports stay solid) |
| Underwater view warp (`r_waterwarp`) | Yes | Yes | Yes | Yes | Yes | `r_waterwarp` |
| Water refraction / reflection (`r_waterstyle` 2-3) | Off | No | No | Off | No | FTEQW: `r_waterstyle` 1 is plain; altwater needs GL or Vulkan. DarkPlaces `r_water` 0 |
| Water ripple maps (`r_waterstyle` 4-5) | Off | No | No | No | No |  |
| Caustics | No | No | No | No | No | No built-in feature (a `.shader` could fake it in FTEQW) |
| Scrolling two-layer sky | Yes | Yes | Yes | Yes | Yes |  |
| Skyboxes (six pictures) | Yes | Yes | Yes | Yes | Yes | gfx/env (env for Quake II); sky / skyname worldspawn key |
| `r_fastsky` | Yes | Yes | Yes | Partial | Yes | Ironwail `r_fastsky`; DarkPlaces `r_sky` 0 only leaves the sky undrawn (black) |
| Rotating skybox | Yes | No | No | No | No | FTEQW: `r_glsl_skybox_orientation` / autorotate, skyrotate key. Ironwail `skywind_rotate` turns the wind, not the skybox |
| Skywind (moving skybox layers) | No | No | Yes | No | No | From Ironwail. Ironwail `r_skywind` 1, for skyboxes that have wind settings |
| Skyrooms | Yes | Yes | No | No | No | "skyroom" cvar / _skyroom key |
| Global fog (fog command, worldspawn key) | Yes | Yes | Yes | Yes | Yes | bqtools fog by distance (as Ironwail) |
| Sky fog (`r_skyfog`) | Yes | Yes | Yes | No | Yes | 0.5 by default. Ironwail `r_skyfog` 0.5 |
| Separate water fog (waterfog) | Yes | No | No | No | No |  |
| Fog shape options (linear / exp / exp2) | Yes | No | No | Partial | No | `r_fog_linear`, `r_fog_exp2`. QSS is fixed exp2. DarkPlaces: exp, or exp2 with `r_fog_exp2`; no linear curve. Ironwail is fixed exp2 |
| Light on water and other liquids where the map has it | Yes | Yes | Yes | Yes | Yes | Ironwail `r_litwater` 1 |
| Fog that stops at a height and fades with depth | No | No | No | Yes | No | DarkPlaces: height and fade-depth values in the `fog` command and map key |

### Particles, decals and effects

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Classic Quake particles | Yes | Yes | Yes | Off | Yes | `r_particles` (QSS, bqtools). FTEQW `PSET_CLASSIC` (on). bqtools max 8192, fire, smoke and drops by default (`cl_particles_quake` 1 = dots, and `r_particles` 2 = plain squares). Ironwail `r_particles` 2; DarkPlaces draws its own effects unless `cl_particles_quake` is set |
| Scripted particle system (FTEQW `.cfg`) | Yes | Yes | No | No | Partial | `r_particledesc`, default "classic". FTEQW `PSET_SCRIPT` (on). bqtools: `particles/NAME.cfg` for effects that a program asks for as `NAME.EFFECT`, and no `r_particledesc` |
| DarkPlaces effectinfo.txt import | Yes | Yes | No | Yes | Yes | bqtools adds a few words of its own |
| Named effects (particleeffectnum/pointparticles) | Yes | Yes | No | Yes | Yes | bqtools: 12 `te_*` names look as in Quake if no file describes them |
| Textured decals (scorch, blood marks) | Yes | Yes | No | Yes | Yes | bqtools and DarkPlaces `cl_decals` 1. bqtools: on the level, doors and lifts, not on monsters |
| Lightmap stains | Off | No | No | Off | No | FTEQW: `r_stains` 0. QSS parses spawnstain but says unsupported. DarkPlaces `cl_stainmaps` 0 |
| Weather from sky/textures (rain, snow emitters) | Off | Partial | No | Partial | Partial | FTEQW: `r_part_rain` 0. QSS: `r_part_rain` 1, needs a particle config. bqtools: showers only when the game program asks, no sky or texture emitters. DarkPlaces: showers only when the game program asks, no sky or texture emitters |
| Trails and emit effects from entity fields (traileffect/emiteffect) | Yes | Yes | No | Partial | Partial | bqtools: not from what `makestatic` has taken. DarkPlaces `traileffectnum` only, no emit effect |
| pointfile leak line | Yes | Yes | Yes | Yes | Yes |  |

### Post-processing and display

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Gamma and contrast | Yes | Yes | Yes | Yes | Yes | FTEQW also brightness, `v_contrastboost`, gamma invert. Ironwail `gamma`, `contrast`; DarkPlaces `v_gamma`, `v_contrast`, `v_brightness` |
| Screen tints (`v_blend`, `gl_cshiftpercent`) | Yes | Yes | Yes | Yes | Yes | `gl_polyblend`. `gl_polyblend`; DarkPlaces has no `gl_cshiftpercent`, and its GLES build starts with tints off |
| MSAA | Off | Off | Off | Off | Partial | `vid_multisample` / `vid_fsaa`. bqtools: card renderers only. Ironwail `vid_fsaa` 0; DarkPlaces `vid_samples` 1 |
| FXAA | Off | No | No | Off | No | `r_fxaa` 0. DarkPlaces `r_fxaa` 0 |
| Bloom | Off | No | No | Off | Partial | `r_bloom` 0. DarkPlaces `r_bloom` 0. bqtools `r_bloom` 1: on, but card renderers only |
| Render scale | Yes | Partial | Partial | Yes | Yes | FTEQW `r_renderscale`. QSS `r_scale`: integer 1-4 lower resolution only. bqtools `r_renderscale` 0.1-2, in `bqplay`. Ironwail `r_scale`: whole-number lower resolution only; DarkPlaces `r_viewscale` |
| Custom post-process shader | Yes | No | No | Partial | No | `r_postprocshader`. DarkPlaces `r_glsl_postprocess` with a replaced `glsl/default.glsl` |
| Motion blur | Off | No | No | Off | No | `gl_motionblur` 0. DarkPlaces `r_motionblur` 0, `r_damageblur` 0 |
| Fisheye / panorama projections | Yes | No | No | No | No | FTEQW ffov / `r_projection` family shaders |
| Outlines (`gl_outline`) | Off | No | No | Off | No | DarkPlaces `r_celoutlines` 0 |
| Weapon view FOV separate from fov | Yes | Partial | Partial | No | Yes | `r_viewmodel_fov`. QSS only has `cl_gun_fovscale`. Ironwail has only `cl_gun_fovscale` |
| Chase camera (`chase_active`) | Partial | Yes | Yes | Yes | Yes | `chase_active`. FTEQW only where cheats are allowed |
| Software-renderer look (palette colours and light banding) on the card | Off | No | Off | No | No | Ironwail `r_softemu` 0; FTEQW `r_softwarebanding` 0. bqtools has a software renderer but no such emulation setting |
| Colour saturation and black / grey / white colour curves | No | No | No | Yes | No | DarkPlaces `r_glsl_saturation` 1, `v_color_enable` 0 |
| sRGB (linear light) rendering | Off | No | No | Off | No | DarkPlaces `vid_sRGB` 0; FTEQW `vid_srgb` 0 |
| Frame-rate driven dynamic resolution | No | No | No | Off | No | DarkPlaces `r_viewscale_fpsscaling` 0 |
| Noise dithering to hide colour banding | No | No | Yes | No | No | Ironwail `r_dither` 1. FTEQW's `gl_dither` only turns the card's own on |
| Cel shading | No | No | No | Off | No | DarkPlaces `r_celshading` 0 |
| Isometric (no perspective) view | No | No | No | Off | No | DarkPlaces `v_isometric` 0 |

### Portals, shadows and animation

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Portals and mirrors | Yes | No | No | Off | No | Q3 "sort portal" shaders, `r_mirroralpha`, `r_portalrecursion`. DarkPlaces needs `r_water` 1; portals and mirrors come from shader scripts |
| Blob/planar model shadows (`r_shadows`) | Off | Off | No | Off | Off | `r_shadows` 0 everywhere; `r_noshadow_list` in QSS, bqtools. DarkPlaces `r_shadows` 0. Ironwail draws none (it has only `r_noshadow_list`) |
| Model frame interpolation | Yes | Yes | Yes | Yes | Yes | `r_lerpmodels` / FTEQW `r_nolerp`; `r_nolerp_list` in all |
| Movement interpolation | Yes | Yes | Yes | Yes | Yes | `r_lerpmove`; in FTEQW `cl_nolerp`. Ironwail `r_lerpmove`; DarkPlaces `cl_nolerp` |
| Per-entity alpha / scale / colormod | Yes | Yes | Partial | Yes | Yes | Ironwail: alpha and scale, no colormod |
| Order-independent blending of see-through surfaces | No | No | Yes | No | No | Ironwail `r_oit` 1 |

### Model and sprite formats

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Quake MDL | Yes | Yes | Yes | Yes | Yes |  |
| QuakeForge MD16 | Yes | Yes | No | No | No |  |
| Hexen II MDL (mission pack RAPO) | Yes | No | No | No | Yes |  |
| MD2 (Quake II) | Yes | No | No | Yes | No | MD2MODELS |
| MD3 | Yes | Partial | Partial | Yes | Partial | QSS: no tags or shaders. bqtools: no LOD files. Ironwail: only in place of an `.mdl`, and no tags |
| MD5 mesh/anim | Yes | Yes | Partial | No | Partial | bqtools: only as a stand-in for an `.mdl`, one mesh. Ironwail: only in place of an `.mdl` |
| IQM (skeletal) | Yes | Yes | No | Yes | Yes |  |
| DPM, ZYM, PSK | Yes | No | No | Yes | No |  |
| Half-Life MDL | Yes | No | No | No | No | HALFLIFEMODELS. DarkPlaces has the header file but no loader |
| Kingpin MDX, Wavefront OBJ | Yes | No | No | Partial | No | DarkPlaces: OBJ only, no MDX |
| glTF / GLB | Partial | No | No | No | No | FTEQW: "models" plugin, commented out of the default `NATIVE_PLUGINS` |
| Source / Call of Duty models (plugins) | Yes | No | No | No | No | FTEQW hl2 and cod plugins (both in `NATIVE_PLUGINS`) |
| SPR sprites | Yes | Yes | Yes | Yes | Yes |  |
| SPR32 (32-bit sprites) | Yes | Yes | No | Yes | Yes |  |
| Half-Life sprites | Yes | No | No | Yes | No |  |
| SP2 (Quake II sprites) | Yes | No | No | Yes | No | SP2MODELS |
| `.framegroups` files | Yes | No | No | Yes | Yes | bqtools does not read the JSON form |
| `.skin` files for MD3/IQM | Yes | Yes | Yes | Yes | Yes | Ironwail: for its MD3 replacements (it has no IQM) |
| Replacement models for `.mdl` | Yes | Off | Yes | Partial | Yes | `r_replacemodels` "md3 md2 md5mesh" (FTEQW), "" (QSS). bqtools `r_enhancedmodels` 1: md5mesh or md3. Ironwail `r_enhancedmodels` 1, `r_enhancedmodels_priority` "md3,md5". DarkPlaces: no other name is looked for, but another format saved as `.mdl` loads |
| Smooth sprite animation | No | No | No | Off | No | DarkPlaces `r_lerpsprites` 0 |

### Map formats and external map files

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| BSP29 | Yes | Yes | Yes | Yes | Yes |  |
| BSP2 and 2PSB | Yes | Yes | Yes | Yes | Yes |  |
| Quake 64 | Yes | Yes | Yes | No | Yes | bqtools: all 32 levels were loaded and walked in for a few seconds, and none was played to its end |
| Hexen II BSP (8 hulls) | Yes | Partial | No | No | Yes | QSS: loads, but palette is wrong without replacements |
| Half-Life BSP30 | Yes | No | No | Yes | Yes | bqtools: a Quake mod's own levels play, and Half-Life's are to walk around in |
| Quake II BSP (IBSP 38, QBSP) | Yes | No | No | Yes | Yes | bqtools: walk-around only |
| Quake III / RTCW / Raven BSP | Yes | No | No | Partial | No | Q3BSPS, RFBSPS (on). DarkPlaces: IBSP 46 to 48; no Raven RBSP |
| Call of Duty / Source maps (plugins) | Yes | No | No | Partial | No | cod, hl2 plugins. DarkPlaces: unfinished Source loader, refused unless `mod_bsp_vbsptest` is 1; no Call of Duty |
| Terrain / heightmaps (`.hmp`) | Yes | No | No | No | No | TERRAIN (on) |
| Load `.map` source directly | Yes | No | No | No | No | DarkPlaces has a stub that stops with "not yet implemented" |
| External `.ent` | Yes | Yes | Yes | Yes | Yes | `sv_loadentfiles` (FTEQW), `external_ents` (QSS). Ironwail `external_ents`; DarkPlaces `sv_entpatch` |
| External `.vis` patches | Yes | Yes | Yes | No | Yes | `mod_external_vis` (FTEQW), `external_vis` (QSS, Ironwail, bqtools). FTEQW only reads `maps/NAME.vis`; the others also read one file for the whole game folder, such as `id1.vis`. bqtools: tried with a file for e1m1 that `bqvis` had worked out, and not with one from VisPatch |

### BSPX lumps read by the engine

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `RGBLIGHTING` | Yes | Yes | No | No | Yes |  |
| `LMSHIFT` | Yes | Yes | No | No | Yes |  |
| `LMOFFSET / LMSTYLE` | Yes | Yes | No | No | Yes |  |
| `DECOUPLED_LM` | Yes | Yes | No | No | Yes |  |
| `VERTEXNORMALS / FACENORMALS` | Yes | No | No | No | No | Smooth normals |
| `BRUSHLIST` | Yes | No | No | No | Partial | FTEQW: exact collision. bqtools: the library and decompiler read it; no use in the running engine |
| `ENVMAP / SURFENVMAP` | Yes | No | No | No | No |  |

### Stereo, capture and debug views

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Stereo 3D (anaglyph etc.) | Yes | Yes | No | Yes | No | FTEQW `r_stereo_method` (quad-buffer, red/cyan, cross-eyed); QSS `r_stereo` red/cyan. DarkPlaces `r_stereo_redcyan` and others, side by side, `vid_stereobuffer` |
| VR headsets (OpenXR) | Yes | No | No | No | No | FTEQW openxr plugin (in `NATIVE_PLUGINS`) |
| `r_showtris` | Yes | Yes | Yes | Yes | Yes | bqtools: only when alone; 2 = hidden by walls. `r_showtris`; Ironwail only in single player |
| `r_showbboxes` | Yes | Yes | Yes | Yes | Yes | `r_showbboxes` |
| `r_fullbright` / `r_lightmap` | Yes | Yes | Yes | Yes | Yes | DarkPlaces calls the lightmap view `gl_lightmaps` |
| `r_novis` / `r_drawworld` / `r_drawentities` | Partial | Yes | Yes | Yes | Yes | FTEQW: `r_novis` and `r_drawentities`; no `r_drawworld` cvar |
| `r_drawflat` | Yes | Yes | No | No | No |  |
| `r_speeds` | Yes | Yes | Yes | Yes | Yes | `r_speeds` |
| `r_showshaders` / `r_showfields` | Yes | No | Partial | No | No | Ironwail: `r_showfields` only |
| Save the view as six skybox pictures (`envmap`) | Yes | No | No | Yes | No |  |
| Debug views of normals, collision brushes, overdraw and lit areas | No | No | No | Yes | No | DarkPlaces `r_shownormals`, `r_showcollisionbrushes`, `r_showoverdraw`, `r_showlighting` |
| Entity boxes filtered by health or thinking, with lines to targets | No | No | Yes | No | No | Ironwail `r_showbboxes_think`, `r_showbboxes_health`, `r_showbboxes_links` |

### Mod-drawn views

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| CSQC 3D views (addentity, renderscene) | Yes | Yes | No | Yes | Yes | Ironwail runs CSQC for the HUD only |
| CSQC polygons (`R_BeginPolygon`) | Yes | Yes | No | Yes | Yes |  |

## The game, its server and other players

### Protocols

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| NetQuake 15, server | Off | Yes | Yes | Off | Yes | FTEQW: NQ clients need `sv_listen_nq` (default 0). Ironwail `sv_protocol` default 999; DarkPlaces `sv_protocolname` default DP7, NQ clients need QUAKE |
| NetQuake 15, client | Yes | Yes | Yes | Yes | Yes |  |
| FitzQuake 666 (server and client) | Yes | Yes | Yes | No | Yes |  |
| RMQ 999 (server and client) | Yes | Yes | Yes | No | Yes | Server default in QSS and bqtools; FTEQW picks it for NQ with `sv_bigcoords 1`. Server default in Ironwail |
| BJP protocols | Yes | Partial | No | Yes | No | FTEQW: server BJP3, client BJP1-3. QSS: BJP3 only. DarkPlaces reads and serves BJP, BJP2 and BJP3 |
| DarkPlaces 5-7, server | Partial | No | No | Yes | No | FTEQW serves DP6 and DP7, not DP5. DarkPlaces serves DP1 to DP8, DP7 by default |
| DarkPlaces 5-7, client | Yes | Partial | No | Yes | No | QSS: DP7 only, no prediction or CSQC. DarkPlaces with prediction and CSQC |
| Nehahra / Hexen II NetQuake protocol, client | Yes | No | Partial | Partial | Partial | FTEQW accepts NEHD and H2 (19). bqtools reads only Nehahra's transparency in protocol 15. Ironwail reads only Nehahra's transparency in protocol 15. DarkPlaces reads the Nehahra movie and BJP protocols, not Hexen II's |
| QuakeWorld 28, server | Yes | No | No | No | Yes | DarkPlaces has a QW protocol name but its server takes no QW connections |
| QuakeWorld 28, client | Yes | No | No | Yes | Yes |  |
| FTEQW PEXT1 extensions | Yes | Partial | No | No | Partial | QSS: a few, mainly CSQC and BSP hints; no chunked downloads. bqtools: a listed subset, QW only |
| FTEQW PEXT2 extensions | Yes | Yes | No | No | Partial | bqtools: replacement deltas and the new size encoding on QW servers, more in recordings, none of the unfinished ones (`_pext_*`) |
| Replacement deltas | Yes | Yes | No | No | Partial | bqtools reads them from QW servers and in recordings, and doesn't send them |
| MVDSV extensions (MVD1) | Yes | No | No | No | Partial | bqtools: float coordinates for bodies |
| Quake II protocols, server and client | Yes | No | No | No | No | FTEQW built in; needs a Q2 game DLL to host |
| Quake III, server and client | Partial | No | No | No | No | FTEQW: `quake3` plugin, not the engine core |
| Half-Life network protocol | No | No | No | No | No | FTEQW loads its levels and models; its game server is not built. bqtools: only walk around the levels |
| ProQuake additions (finer aim over NetQuake) | Yes | Yes | No | Yes | Partial | bqtools sends finer angles only with a server password. Ironwail only drops ProQuake's messages |

### Transports and server lists

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| UDP (IPv4) | Yes | Yes | Yes | Yes | Yes |  |
| IPv6 | Yes | Yes | No | Yes | Yes | DarkPlaces `net_address_ipv6`. bqtools: to join and to host. Its search at home and its masters know IPv4 alone |
| IPX | Partial | Partial | Partial | No | No | Windows builds only. Ironwail Windows builds only |
| TCP game connections | Yes | Partial | No | No | No | QSS has the code, for its broker |
| WebSocket | Yes | Partial | No | No | No | FTEQW `net_enable_websockets` default depends on build. QSS: broker and `ws://` connect |
| WebRTC / ICE with a broker | Yes | Yes | No | No | No | FTEQW `net_ice_broker`; QSS `sv_port_rtc`, `net_ice_broker` |
| DTLS / TLS encryption | Yes | Partial | No | No | No | QSS: DTLS only with GnuTLS. FTEQW `net_enable_dtls` empty by default. DarkPlaces has its own optional encryption instead, not DTLS or TLS |
| NQ and QW clients in one server | Yes | No | No | No | Yes | FTEQW: `sv_listen_qw 1`, `sv_listen_nq 0` |
| Heartbeats to master servers | Off | Yes | No | Yes | No | `sv_public`. bqtools servers appear on no list. DarkPlaces and QSS: `sv_public` is 0, but a dedicated server sets it to 1. FTEQW: 0 |
| Can itself be a master server | Yes | No | No | No | No | `sv_masterport` |
| In-engine server browser | Yes | Partial | Partial | Yes | Partial | bqtools: LAN and QW masters, no built-in master address. QSS: `slist` with DP-style masters. Ironwail `slist` finds LAN servers only. DarkPlaces lists DP and QW servers from built-in masters |
| Favourite servers kept in the server list | Yes | No | No | Yes | No | DarkPlaces `net_slist_favorites` |
| Simulated lag or packet loss, for testing | Off | No | No | Off | No | FTEQW `net_fakeloss` only; DarkPlaces `net_fakelag` and `net_fakeloss_send`/`_receive` |

### Downloads

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Server sends missing files | Yes | Yes | No | Yes | Off | `allow_download 1` in FTEQW and QSS; bqtools `sv_downloads 0`. DarkPlaces `sv_allowdownloads` 1; files inside paks are refused by default |
| Client accepts downloads | Yes | Yes | No | Yes | Off | bqtools `cl_downloads 0`. DarkPlaces fetches missing maps, models, sounds and CSQC when its server offers |
| Chunked downloads (FTEQW) | Yes | No | No | No | Off | bqtools: as the two before. It sends 512 KB/s per player |
| HTTP downloads | Yes | No | No | Yes | No | FTEQW `sv_dlURL`, `cl_download_redirection`. DarkPlaces `sv_curl_defaulturl`, `curl_enabled`; needs libcurl at run time |
| Per-category server download policy | Yes | Partial | No | Yes | Partial | FTEQW `allow_download_*`; QSS fixed folder list; bqtools: only what the level names plus player skins, never id's files. DarkPlaces `sv_allowdownloads_archive`, `_config`, `_dlcache`, `_inarchive` |
| CSQC program download | Yes | No | No | Yes | Off | QSS runs a copy that it has, from `csprogsvers`. bqtools `cl_download_csprogs 0`, and its server needs `sv_downloads 1` |

### Prediction, lag compensation, interpolation

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Player movement prediction | Yes | Off | No | Off | Yes | QSS `sv_nqplayerphysics 1` by default, so no prediction. bqtools: also on NQ servers without extensions, and in Hexen II between its own programs. Alone with a mod for Quake, only bqtools does it: FTEQW's `sv_nqplayerphysics auto` turns it off there. DarkPlaces `cl_movement` 0 on DP servers; on for QW servers |
| `cl_nopred` | Yes | Yes | No | Yes | Yes | DarkPlaces: QW servers only |
| Weapons that fire with the key, whatever the mod | No | No | No | No | Yes | bqtools `cl_predict_weapons`, between its own programs. Elsewhere a mod has to predict its weapons itself, in a `csprogs.dat` |
| Prediction of other players / extrapolation | Yes | No | No | No | Partial | FTEQW `cl_predict_players`, `cl_predict_extrapolate`. bqtools: at most 50 ms on after a lost packet |
| Entity interpolation | Yes | Yes | Yes | Yes | Yes | `cl_nolerp`, but in bqtools `r_lerpmove`, which QSS and Ironwail have too |
| Server antilag (`sv_antilag`) | Yes | No | No | No | Yes | Default 1 (the program chooses). bqtools goes back 200 ms at most, for NQ clients too, and 3 acts as 2; FTEQW 3 also recalculates trace starts |

### Players and limits

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Max players | 255 | 255 | 16 | 255 | 16 | Defaults: FTEQW `maxclients 8`, bqtools 8. Ironwail and DarkPlaces default to 8 for a dedicated server |
| Max entities | 4194303 | 32000 | 32000 | 32768 | 131072 | Defaults: FTEQW `pr_maxedicts 131072`, QSS `max_edicts 15000`; FTEQW web build 32767. Ironwail `max_edicts` default 16384; DarkPlaces limit is lower with old protocols |
| Max models | 16384 | 4096 | 4096 | 8192 | 16384 |  |
| Max sounds | 4096 | 2048 | 2048 | 4096 | 4095 |  |
| Spectators over the network | Yes | No | No | No | Yes | bqtools: up to 16, `maxspectators 8`. `spectator_delay` shows them a deathmatch later |
| QC spectator functions (`SpectatorConnect`) | Yes | No | No | No | Yes |  |
| Cooperative and deathmatch rules | Yes | Yes | Yes | Yes | Yes | Game program plus `coop`/`deathmatch` |
| Split screen | 4 | No | No | No | 4 | FTEQW `cl_splitscreen`; bqtools "players at one screen" |
| Bot clients (`spawnclient`) | Yes | Yes | No | Yes | Yes |  |
| Loads `.nav` navigation files | Yes | No | No | No | Yes | bqtools reads versions 12-18, walking only |
| `ex_walkpathtogoal` (rerelease) | No | No | No | No | Yes | In FTEQW it always fails, and in QSS too, so that mods fall back on `movetogoal`. In Ironwail it always fails, so that mods fall back on `movetogoal` |
| `route_calculate` | Yes | No | No | No | No | bqtools: present but does nothing |
| Botlib | Partial | No | No | No | No | Quake III only, in the `quake3` plugin |
| Bandwidth limit per player (`rate`) | Yes | No | No | Yes | Yes | DarkPlaces `rate` and `sv_maxrate` |

### Administration

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `status` / `kick` | Yes | Yes | Yes | Yes | Yes |  |
| Bans | Yes | Yes | Yes | No | Yes | FTEQW `addip`, `ban`, `banname`; bqtools `--bans` file. Ironwail `ban`: one IPv4 address and mask, not saved |
| Mute / cuff | Yes | No | No | No | No |  |
| Flood protection | Yes | No | No | Partial | Yes | FTEQW `floodprot`; bqtools fixed limits (10 things/s after 40, one `say`/s). DarkPlaces limits connect and status requests, not chat |
| `rcon_password` | Yes | Yes | No | Yes | Yes | bqtools: hashed, timestamped, at least 8 characters. DarkPlaces `rcon_password` |
| Server password | Yes | Yes | No | No | Yes | bqtools: QuakeWorld's clients can give it, and its own over Quake's protocol, but QuakeSpasm can't |
| Spectator password | Yes | No | No | No | Yes |  |
| Per-address connection limit | No | No | No | No | Yes | `maxclientsperip` |
| `sv_cheats` | Yes | Yes | No | Yes | Yes | Ironwail declares `sv_cheats` for game code only; the engine never reads it and refuses cheats in deathmatch |
| Speed-cheat protection | Yes | No | No | Yes | Yes | FTEQW `sv_cheatpc`; bqtools limits time covered by steps. DarkPlaces limits the time that a move may cover |
| Real address behind a proxy (`sv_realip`) | Yes | No | No | No | No |  |
| Second rcon password limited to listed commands | No | No | No | Off | No | DarkPlaces `rcon_restricted_password`, empty by default |
| Limit on how often a player may change name | Yes | No | No | Yes | No | DarkPlaces `sv_namechangetimer` 5 seconds; FTEQW mutes those who change too often |

### Demos and streaming

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Play `.dem` | Yes | Yes | Yes | Yes | Yes |  |
| Play `.qwd` / `.mvd` | Yes | No | No | No | Yes | FTEQW also `.gz` |
| Play `.dm2` (Quake II) | Yes | No | No | No | No |  |
| Record `.dem` on client | Yes | Yes | Yes | Yes | Yes | bqtools writes protocol 999 |
| Record `.qwd` on client | Yes | No | No | No | No | bqtools has a `.qwd` writer in its library, not used by the game |
| Start recording mid-game | Partial | Yes | Yes | No | Yes | FTEQW refuses mid-map for DarkPlaces protocols. DarkPlaces refuses once connected; `cl_autodemo` records from the start |
| Server-side MVD recording | Yes | No | No | No | No | `record`, `easyrecord`, `sv_demo*` |
| MVD auto-record | Off | No | No | No | No | `sv_demoAutoRecord 0` |
| QTV server | Off | No | No | No | No | `qtv_maxstreams 0` disables streaming |
| QTV viewing client | Yes | No | No | No | No | `qtvplay` |
| Seek in a demo | Yes | No | Partial | No | Yes | `demo_jump`. Ironwail rewinds and fast-forwards with keys and shows a bar; no jump to a time |
| Playback speed | Yes | No | Yes | Yes | Yes | `demo_setspeed`; bqtools 0.1-10. Ironwail arrow keys, 0.25 to 8 times; DarkPlaces `slowmo` |
| `timedemo` | Yes | Yes | Yes | Yes | Yes |  |
| Server records a demo for each player | No | No | No | Off | No | DarkPlaces `sv_autodemo_perclient` 0. FTEQW records one for all players |

### Saved games and level state

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Read/write id's version 5 `.sav` | Yes | Yes | Yes | Yes | Yes |  |
| Own extra data in saves | Yes | Yes | Partial | Yes | Yes | QSS: extra lightstyles and precaches in a comment. Ironwail only adds entity `alpha`. DarkPlaces appends lightstyles, precaches and string buffers in a comment |
| Read QuakeWorld/FTEQW version 6 and 667 saves | Yes | No | Partial | No | Partial | bqtools reads version 6 as the rerelease/Ironwail form only. Ironwail reads version 6 in the rerelease's form only |
| FTEQW multiplayer folder saves | Yes | No | No | No | No | `saves/NAME/info.fsv`, `sv_savefmt` |
| Autosave | Yes | No | Yes | No | Yes | FTEQW `sv_autosave 5` (minutes); bqtools `sv_autosave 1`, `sv_autosave_interval 30`, `sv_autoload 1`. Ironwail `sv_autosave` 1, `sv_autosave_interval` 30 |
| Hub level state (Hexen II) | Yes | No | No | No | Yes |  |
| Lightstyle slots | 65535 | 1024 | 64 | 256 | 65536 |  |
| Coloured lightstyles sent (FTEQW) | Yes | No | No | No | No | `svcfte_lightstylecol` |
| Reload the last save after death | No | No | Yes | No | Yes | `sv_autoload`: Ironwail 2, which loads without asking once dead |
| Saves written in the background, without a hitch | No | No | Yes | No | Partial | bqtools spreads the writing of its own autosaves over some frames |

### Timing and visibility

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Server tick control | Yes | Yes | Yes | Yes | Yes | FTEQW `sv_mintic`/`sv_maxtic`. The others have `sys_ticrate`: 0.05 in QSS and Ironwail, about 0.0139 in DarkPlaces and bqserver |
| Pause | Yes | Yes | Yes | Yes | Yes | `pausable` |
| PVS culling | Yes | Yes | Yes | Yes | Yes |  |
| Trace-based anti-wallhack | Off | No | No | Off | No | `sv_cullplayers_trace`, `sv_cullentities_trace`. DarkPlaces `sv_cullentities_trace` 0 |
| `sv_nopvs` | Off | No | No | Off | No | DarkPlaces `sv_cullentities_pvs` 0 turns culling off |

### Move types and solid types

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| None, walk, step, fly, toss, push, noclip, flymissile, bounce | Yes | Yes | Yes | Yes | Yes |  |
| `MOVETYPE_BOUNCEMISSILE` | Yes | Yes | No | Yes | Yes | In Ironwail 11 is the rerelease's gib movetype, which has gravity |
| `MOVETYPE_FOLLOW` | Yes | Yes | No | Yes | Yes |  |
| `MOVETYPE_ANGLENOCLIP` / `ANGLECLIP` | Partial | Partial | No | No | Partial | Only the first. Neither Ironwail nor DarkPlaces runs these two movetypes |
| Swim (14) | Yes | No | No | No | Yes | Hexen II |
| 6DOF / wallwalk movetypes | Partial | No | No | No | No | Players only |
| `MOVETYPE_FLY_WORLDONLY` | Yes | No | No | Yes | No |  |
| `MOVETYPE_PHYSICS` (rigid bodies) | No | No | No | No | No | FTEQW: ODE/Bullet plugins exist but are not built by default. DarkPlaces has ODE code that its default build leaves out |
| `SOLID` not, trigger, bbox, slidebox, bsp | Yes | Yes | Yes | Yes | Yes |  |
| `SOLID_CORPSE` | Yes | Yes | No | Yes | Yes | bqtools: not in Hexen II |
| `SOLID_BSPTRIGGER` | Yes | Yes | No | No | Yes |  |
| `SOLID_PORTAL` | Yes | No | No | No | No |  |
| Ladders for players | Yes | Yes | No | No | Partial | FTEQW `SOLID_LADDER` and contents. bqtools: in the Quake II/Half-Life viewer game, not in QW-style player steps |
| `SOLID_PHYSICS_*` shapes | No | No | No | No | No | Only used by the ODE plugin. DarkPlaces: only its ODE code uses them, which is not built |

### Collision and physics features

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Rotating brush collision | Yes | Partial | No | Yes | Partial | QSS: only after the mod asks for `DP_SV_ROTATINGBMODEL`. bqtools: if the mod has that name in it, or is version 7 or Hexen II's |
| Capsule collision | Partial | No | No | No | No | FTEQW: capsule vs bbox marked NYI. DarkPlaces has capsules only in its ODE code, which is not built |
| Arbitrary gravity direction | Yes | No | No | No | No | `gravitydir` |
| Per-entity `.gravity` | Yes | Yes | Yes | Yes | Yes |  |
| `.hull` selection | Yes | No | No | No | Partial | bqtools: Hexen II only for the field |
| Game code takes over physics (`customphysics`) | Yes | Yes | No | No | No |  |
| `SV_RunClientCommand` / `SV_PlayerPhysics` hooks | Yes | Yes | No | Yes | Yes | DarkPlaces `SV_PlayerPhysics`, not `SV_RunClientCommand` |
| QW-style or NQ-style player movement choice | Yes | Yes | No | No | Partial | `sv_nqplayerphysics` (FTEQW `auto`, QSS `1`). bqtools decides by the client's protocol, no setting. DarkPlaces `sv_airaccel_qw` reaches only its client's prediction and the game's program |
| `sv_maxvelocity` default | 10000 | 2000 | 2000 | 2000 | 2000 | bqtools: 10000 for programs of version 7 |
| `sv_gravity`, `sv_friction`, `sv_stopspeed`, `sv_maxspeed`, `sv_accelerate` | Yes | Yes | Yes | Yes | Yes |  |
| `sv_airaccelerate`, `sv_wateraccelerate`, `sv_waterfriction`, `sv_spectatormaxspeed` | Yes | Yes | No | Partial | No | bqtools uses accelerate and friction for water too. DarkPlaces has all but `sv_spectatormaxspeed`; -1 means as on the ground |
| `edgefriction` | Yes | Yes | Yes | Off | Yes | Default 2. DarkPlaces `edgefriction` default 1, which adds none; Ironwail 2 |
| `sv_aim` default | 2 | 1 | 1 | 2 | 2 | 1 means autoaim off. 1 means autoaim off |
| `sv_nostep` / `sv_altnoclip` | No | Yes | Yes | Partial | No | DarkPlaces has `sv_nostep` only |

### `pm_` settings

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `pm_bunnyspeedcap` | Yes | Yes | No | No | Partial | bqtools: the client reads all its `pm_` values from a remote server's info for prediction |
| `pm_ktjump` | Yes | Yes | No | No | Partial |  |
| `pm_slidefix` | Yes | Yes | No | No | Partial | QSS default 1 |
| `pm_airstep` | Yes | Yes | No | Off | Partial | DarkPlaces `sv_jumpstep` 0 |
| `pm_pground` | Yes | Yes | No | No | Partial |  |
| `pm_stepdown` | Yes | Yes | No | Off | No | DarkPlaces `sv_gameplayfix_stepdown` 0 |
| `pm_walljump` | Yes | Yes | No | No | No |  |
| `pm_slidyslopes` | Yes | Yes | No | No | No |  |
| `pm_autobunny` | Yes | Yes | No | No | No |  |
| `pm_bunnyfriction` | Yes | Yes | No | No | No | QSS default 1 |
| `pm_watersinkspeed` | Yes | Yes | No | No | No |  |
| `pm_flyfriction` | Yes | Yes | No | No | No |  |
| `pm_stepheight` | Yes | Yes | No | Yes | No | DarkPlaces `sv_stepheight` 18 |
| `pm_edgefriction` | Yes | Yes | No | Off | Partial | As `edgefriction` in DarkPlaces, default 1, which adds none, and in bqtools, default 2. A client of bqtools doesn't read another server's |
| `pm_noround` | Off | No | No | No | No |  |

### `sv_gameplayfix_` and compatibility settings

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `sv_gameplayfix_setmodelrealbox` | Yes | Off | No | Off | No | FTEQW default 1 or 0 by build. DarkPlaces sets it to 0 for Quake and its mods |
| `sv_gameplayfix_spawnbeforethinks` | Off | Off | No | No | No |  |
| bounce down slopes | Off | Off | No | Off | Off | FTEQW name `sv_gameplayfix_grenadebouncedownslopes`, QSS `..._bouncedownslopes`. DarkPlaces `sv_gameplayfix_grenadebouncedownslopes`, 0 for Quake |
| `sv_gameplayfix_multiplethinks` | Yes | No | No | Off | Partial | Default 1. bqtools: for programs of version 7 and QuakeWorld's, without a setting. DarkPlaces `sv_gameplayfix_multiplethinksperframe`, 0 for Quake |
| `sv_gameplayfix_stepdown` | Off | No | No | Off | No | DarkPlaces default 0 |
| `sv_gameplayfix_noairborncorpse` | Off | No | No | Off | No | DarkPlaces sets it to 0 for Quake and its mods |
| `sv_gameplayfix_trappedwithin` | Off | No | No | No | No |  |
| `sv_gameplayfix_nolinknonsolid` | Yes | No | No | Off | No | Default 1. DarkPlaces `sv_areagrid_link_SOLID_NOT` 1 keeps them linked; 0 is this fix |
| `sv_gameplayfix_blowupfallenzombies` | Off | No | No | Off | No | DarkPlaces sets it to 0 for Quake and its mods |
| `sv_gameplayfix_findradiusdistancetobox` | Off | No | No | Off | No | DarkPlaces sets it to 0 for Quake and its mods |
| `sv_gameplayfix_droptofloorstartsolid` | Off | No | No | Off | No | DarkPlaces sets it to 0 for Quake and its mods |
| `sv_gameplayfix_honest_tracelines` | Yes | No | No | No | No | Default 1 |
| `sv_gameplayfix_setmodelsize_qw` | Off | No | No | No | No |  |
| `dpcompat_noretouchground` | Off | No | No | No | No |  |
| Players don't get stuck in lifts (`sv_gameplayfix_elevators`) | No | No | Yes | No | No | Ironwail default 2: everything that rides |

### Games supported

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Quake | Yes | Yes | Yes | Yes | Yes |  |
| QuakeWorld (join and host) | Yes | No | No | Partial | Yes | DarkPlaces can join QW servers, not host them |
| Mission packs (hipnotic, rogue) | Yes | Yes | Yes | Yes | Yes |  |
| 2021 rerelease content (localisation, detection) | Yes | Yes | Yes | No | Partial | bqtools: its builtins for bots do nothing. Ironwail's bot builtins do nothing |
| Hexen II | Yes | Partial | No | No | Yes | QSS: only the levels' format. bqtools: with the mission pack. Scripts tried every level, and nobody has played it through |
| Quake II game | Partial | No | No | Partial | Partial | FTEQW needs the game DLL. bqtools: look-around of levels only. DarkPlaces loads Quake II levels and models, but has no Quake II game |
| Quake III game | Partial | No | No | Partial | No | FTEQW plugin. DarkPlaces loads Quake III levels, models and shaders, but has no Quake III game |
| Half-Life | Partial | No | No | Partial | Partial | FTEQW loads its levels and models; its game server is not built. bqtools: only walk around the levels. DarkPlaces loads Half-Life levels, not its models or game |
| Quake 64 levels | Yes | Yes | Yes | No | Yes | bqtools: `bqlevel` read, checked and converted all 32 levels. `bqvis` and `bqlight` were tried on one |

## The program that you play with

### Console language

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Aliases | Yes | Yes | Yes | Yes | Yes | `alias`/`unalias` |
| Alias arguments | Yes | No | No | Yes | Yes | bqtools: `%1`-`%9`, `%*`, `$1`-`$9`, `$*`. DarkPlaces `$1`, `$*`, `$2-` |
| $cvar / ${cvar} expansion | Yes | No | No | Yes | Yes |  |
| Built-in $macros ($time, $date...) | Yes | No | No | No | No | FTEQW: $random,$time,$date,$version,$qt |
| if / else | Yes | No | No | No | Yes | bqtools reads conditions left to right |
| in / defer (delayed command) | Yes | No | No | Yes | Yes | FTEQW: `ruleset_allow_in`. DarkPlaces `defer` |
| wait | Yes | Yes | Yes | Yes | Yes |  |
| vstr | Yes | No | No | No | Yes |  |
| set / seta | Yes | Yes | No | Yes | Yes | Ironwail: a setting is changed by typing its name |
| toggle | Yes | Yes | Yes | Yes | Yes | FTEQW: between two values. DarkPlaces `toggle` also takes a list of values |
| cycle | No | Yes | Yes | Partial | Yes | DarkPlaces has no `cycle`; `toggle` with a list of values does it |
| inc | Yes | Yes | Yes | No | Yes |  |
| Reset one cvar / all | Yes | Yes | Yes | Partial | Yes | FTEQW `cvarreset`, `cfg_reset`; QSS `reset`, `resetall`, `resetcfg`; bqtools `reset`, `resetdefaults`. Ironwail `reset`, `resetall`, `resetcfg`; DarkPlaces resets all only (`cvar_resettodefaults_all`) |
| exec | Yes | Yes | Yes | Yes | Yes |  |
| autoexec.cfg at start | Yes | Yes | Yes | Yes | Yes |  |
| Config saving command | Yes | No | Yes | Yes | Yes | QSS writes config.cfg by itself, no command; FTEQW `cfg_save`; bqtools `saveconfig`/`writeconfig`. Ironwail `writeconfig`; DarkPlaces `saveconfig` |
| Config written automatically | Partial | Yes | Yes | Yes | Yes | FTEQW governed by `cfg_save_auto`. Ironwail writes `ironwail.cfg` |
| echo, cmdlist, cvarlist | Yes | Yes | Yes | Yes | Yes |  |
| apropos / find | Yes | Yes | Yes | Yes | Yes | QSS matches names only |
| Cvar/command descriptions | Yes | No | No | Yes | No | FTEQW shows them while completing and in apropos. DarkPlaces shows them in `apropos` and `cvarlist` |
| Tab completion of names | Yes | Yes | Yes | Yes | Yes |  |
| Completion of arguments (maps, games, demos) | Yes | Yes | Yes | Yes | Partial | bqtools: keys, aliases, settings, levels, mods and saved games. Ironwail: maps, mods, demos, saves, skies, keys |
| Completion of cvar values | Yes | No | Partial | No | No | Ironwail: a few settings only, such as video mode, `gl_texturemode` and `language` |
| Command history, kept between runs | Yes | Yes | Yes | Yes | Yes | FTEQW `con_savehistory` |
| Scrollback | Yes | Yes | Yes | Yes | Yes |  |
| Paste into console | Yes | Yes | Yes | Yes | Yes |  |
| Copy from console | Yes | No | Yes | No | Yes | bqtools copies the line or the whole log. Ironwail copies text selected with the mouse |
| Clickable links in console | Yes | No | Partial | No | No | QSS and bqtools parse `^[..^]` and show the text only. Ironwail: clickable file names that the engine prints (screenshots, dumps), not `^[..^]` links |
| ^0-^9 colour codes | Yes | Partial | No | Yes | Yes | QSS: parsed only with `pr_checkextension`, colours discarded |
| &c / ^&XX / ^xRGB colours | Yes | Partial | No | Partial | Partial | FTEQW `&cRGB` via `ezcompat_markup` 1. bqtools: `^xRGB`, `^&` front only; no `&cRGB`. QSS skips the codes. DarkPlaces `^xRGB` only |
| UTF-8 / Unicode (^U, ^{}) text | Yes | Partial | Partial | Off | Yes | QSS reads `^U` and `^{}`. Ironwail converts UTF-8 to and from the Quake character set; DarkPlaces `utf8_enable` 0 |
| condump | Yes | Yes | Yes | Yes | Yes |  |
| Log console to file | Off | Off | Off | Off | Off | `-condebug`; FTEQW also `log_enable` 0. `-condebug`; DarkPlaces also `log_file`, empty by default |

### Keys and binds

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Modifier combos (ctrl/alt/shift+key) | Yes | No | Partial | No | Yes | Ironwail: `+altmodifier` gives a second set of gamepad binds only |
| Bind maps (`in_bind`) | Yes | Yes | No | Yes | No | QSS: 8 maps (`MAX_BINDMAPS`); FTEQW also `bindlevel` |
| Per-seat commands/settings (split screen) | Yes | No | No | No | Yes | FTEQW `p2 ...`; bqtools `p2_fov`, `P1`-`P4` |
| bindlist / unbindall | Partial | Yes | Yes | Yes | Yes | FTEQW has no `bindlist` |
| Weapon wheel | Yes | No | No | No | Yes | `+weaponwheel`, `wwheel.txt`; bqtools none in Hexen II |
| Best-weapon / weapon preference command | Yes | No | No | Yes | Yes | `bestweapon`. FTEQW also has `weapon` and `+fire`. DarkPlaces `bestweapon` |

### Mouse

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Sensitivity, m_pitch/m_yaw, freelook | Yes | Yes | Yes | Yes | Yes |  |
| lookspring / lookstrafe | Yes | Yes | Yes | Yes | Yes |  |
| Raw input | Partial | Partial | Partial | Partial | Yes | FTEQW `in_rawinput` Windows (else SDL); QSS via SDL relative mode; bqtools raw counts (XInput2, Core Graphics, `WM_INPUT`). Ironwail and DarkPlaces use SDL relative mouse mode |
| Mouse acceleration setting | Yes | Partial | Partial | Yes | No | FTEQW `m_accel*`; QSS only `in_disablemacosxmouseaccel`. Ironwail only `in_disablemacosxmouseaccel`; DarkPlaces `m_accelerate*`, off by default |
| Mouse filter (`m_filter`) | Yes | No | No | Yes | No |  |
| Release mouse in window (`in_windowed_mouse`) | Yes | No | No | Yes | Yes | DarkPlaces `vid_mouse` |

### Gamepad and touch

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Gamepad support | Yes | Yes | Yes | Off | Yes | bqtools: up to 4, tried with one PlayStation 5 controller on a Mac and on Windows. DarkPlaces `joy_enable` 0 |
| Deadzones / response curve | Yes | Yes | Yes | Partial | Yes | `joy_deadzone_*`, `joy_exponent*`; FTEQW `joyexponent`, `joyradialdeadzone`. Ironwail `joy_deadzone_*`, `joy_exponent*`; DarkPlaces deadzones only, no curve |
| Swap sticks / invert | Partial | Yes | Yes | Partial | Yes | `joy_swapmovelook`, `joy_invert`. FTEQW gives each axis a job, with `joyadvaxisx` and the like. Ironwail `joy_swapmovelook`, `joy_invert`; DarkPlaces gives each axis a job and a signed sensitivity (`joy_axisforward` etc.) |
| Rumble | Partial | No | Yes | No | Yes | FTEQW: only via CSQC builtin (mods). bqtools `joy_rumble` 0.5, on. Ironwail `joy_rumble` 0.3, driven by the sound being played |
| Trigger rumble | Partial | No | No | No | No | CSQC only |
| Gyro aiming | Partial | No | Yes | No | No | FTEQW forwards gyro to CSQC only. Ironwail `gyro_enable` 1 |
| Flick stick | No | No | Off | No | No | Ironwail `joy_flick` 0; needs a controller with a gyro |
| Gamepad glyph key names (GP_/bind) | Yes | Yes | Yes | Partial | Yes | QSS uses `K_A`.../LTHUMB names. DarkPlaces `X360_` names on Windows XInput only, else `JOY1` etc |
| Touch screen controls | Yes | No | No | Off | Partial | bqtools: only in the web page. DarkPlaces `vid_touchscreen` 0 |

### HUD and screen

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Built-in status bar variants (`cl_sbar`) | Yes | No | Yes | No | Yes | FTEQW default 0; bqtools 0-3 default 1. Ironwail `hudstyle` |
| viewsize (hide/shrink bar) | Yes | Yes | Yes | Yes | Yes |  |
| Scriptable/custom HUD (ezQuake style) | Partial | No | No | No | No | FTEQW: ezhud plugin, or mod CSQC |
| CSQC-drawn HUD | Yes | Yes | Yes | Yes | Yes | QSS "simple" CSQC |
| HUD/menu/console scaling | Yes | Yes | Yes | Yes | Yes | FTEQW `vid_conautoscale`; others `scr_sbarscale`, `scr_menuscale`, `scr_conscale`. DarkPlaces `vid_conwidth`, `vid_conheight` |
| Status bar alpha | Yes | Yes | Yes | Yes | Yes | `scr_sbaralpha`. DarkPlaces `sbar_alpha_bg`, `sbar_alpha_fg` |
| hudswap (weapon list side) | Yes | No | No | No | No |  |
| Mini scoreboard in deathmatch | Yes | Yes | Yes | Yes | Yes | bqtools: not in Hexen II |
| Scoreboard (+showscores) | Yes | Yes | Yes | Yes | Yes |  |
| Recent team-say lines above bar | Yes | No | No | No | No | FTEQW `sbar_teamstatus` |
| Crosshair styles | Yes | Partial | Off | Off | Yes | QSS: one glyph, on/off; bqtools and Ironwail cross, dot or any letter of the game's font. Ironwail `crosshair` 0; DarkPlaces numbered pictures, `crosshair` 0 |
| Crosshair colour / size / alpha | Yes | Partial | Partial | Yes | Yes | QSS only `scr_crosshairscale`. Ironwail only `scr_crosshairscale`; DarkPlaces `crosshair_color_*`, `crosshair_size` |
| Custom crosshair image | Yes | No | No | Partial | No | `crosshairimage`. DarkPlaces: replace the `gfx/crosshair1` etc. pictures; no setting for a file |
| Zoom command (+zoom/togglezoom) | No | No | Yes | No | Yes | bqtools `zoom_fov` 30. FTEQW: only mod-driven viewzoom stat. Ironwail `zoom_fov` 30 |
| Mod-driven zoom (viewzoom stat) | Yes | Yes | No | Yes | Yes | The field `viewzoom` |
| FOV adapts to wide screens | Yes | Yes | Yes | Yes | Yes | `fov_adapt`; FTEQW `scr_fov_mode`. Ironwail `fov_adapt`; DarkPlaces always |
| Gun offsets (cl_gun_x/y/z) | Yes | No | Yes | No | Yes | `cl_gun_x`; in FTEQW `cl_gunx` |
| Hide view model (`r_drawviewmodel`) | Yes | Yes | Yes | Yes | Yes |  |
| Quake-style gun position (`r_viewmodel_quake`) | Yes | Yes | Yes | Yes | Off |  |
| FPS counter | Yes | Yes | Yes | Yes | Yes | `show_fps`/`scr_showfps`. DarkPlaces `showfps` |
| Speed meter | Yes | No | Yes | Yes | Yes | `show_speed`/`scr_showspeed`. DarkPlaces `showspeed` |
| Clock | Yes | Yes | Yes | Yes | Yes | `cl_clock`/`scr_clock`. DarkPlaces `showtime` |
| Frag/obituary tracker | Yes | No | No | No | No | `r_tracker_frags` 0 |
| Name tags over players (autoid) | Yes | No | No | No | No | FTEQW: `scr_autoid` while spectating; team variant |
| Centre-print formatting codes (/P /W ...) | Yes | Partial | No | No | No | QSS honours persist/typewriter; some codes parsed and ignored |
| Centre print / notify timing | Yes | Yes | Yes | Yes | Yes | `scr_centertime`, `con_notifytime` |
| Log centre prints to console | Yes | Yes | Yes | Yes | Yes | `con_logcenterprint`. DarkPlaces and bqtools always log them |
| Automap / map overview | No | No | No | No | Yes | bqtools: `togglemap` and `cl_map`. `bqagent` draws one as text |
| Fading or centred message lines | Yes | No | Off | No | No | FTEQW fades them, and `con_centernotify` 0 centres them; Ironwail `con_notifyfade` and `con_notifycenter`, both off |

### View effects

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| View bob / roll / gun kick cvars | Yes | Yes | Yes | Yes | Yes | `cl_bob*`, `cl_rollangle`, `v_kick*`, `v_gunkick`. DarkPlaces has no `v_gunkick` |
| Idle sway / view offsets (`v_idlescale`, `scr_ofs*`) | Yes | Yes | Yes | Partial | Yes | DarkPlaces has no `scr_ofs*` |
| `v_cshift` / bf commands | Yes | Yes | Yes | Yes | Yes |  |
| Mirrored view (left-handed) | Yes | No | No | Yes | No | DarkPlaces `v_flipped`; off unless set |

### Menus

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Built-in menus | Yes | Yes | Yes | Yes | Yes |  |
| Mod menu programs (menu.dat / MenuQC) | Yes | Yes | No | Yes | Yes | FTEQW `MENU_DAT` |
| Key binding menu | Yes | Yes | Yes | Yes | Yes | QSS: mods can add entries |
| Mods list menu | Yes | No | Yes | Yes | Yes | QSS has `mods`/`games` command and completion only |
| Maps: console list | Yes | Yes | Yes | Yes | Yes | `maps`, `randmap` (QSS/bqtools). Ironwail also `randmap` |
| Maps: menu | No | No | Yes | No | Yes | bqtools Levels page, type to find |
| Server browser | Yes | Yes | Partial | Yes | Yes | LAN plus master servers; FTEQW filter text. Ironwail: local network only, no master server |
| Download manager / packages | Yes | No | Yes | Partial | No | FTEQW `menu_download`, `pkg`, `pkg_autoupdate`. Ironwail installs add-ons from the re-release server in its Mods menu; DarkPlaces `curl` downloads packages, no menu |
| Options search | No | No | Yes | No | No | Ironwail: type in the Options menu |
| Demo menu | Yes | No | No | Partial | No | FTEQW `menu_demo`. DarkPlaces: only in its Nehahra mode |
| Media/music player menu | Yes | No | No | No | No | FTEQW `menu_media` |
| Mouse in the built-in menus | Yes | No | Yes | No | Yes | Ironwail `ui_mouse` 1; DarkPlaces: only menus that the game draws itself |

### Localisation and accessibility

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Rerelease localisation (`loc_*.txt`) | Yes | Partial | Yes | No | Yes | QSS loads English only. bqtools: en fr de it ru es |
| Language selection | Yes | No | Yes | Yes | Yes | `lang`. Ironwail `language`; DarkPlaces `prvm_language` |
| Engine string translation (`.po`) | Yes | No | No | Yes | No | DarkPlaces `prvm_language` loads `.po` files for the game code |

### Chat and players

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| say / `say_team` / tell | Yes | Yes | Yes | Yes | Yes |  |
| Say macros (%h %a %l ...) and locs | Yes | No | No | Yes | Yes | DarkPlaces `locs_enable`, on |
| ignore list | Yes | No | No | No | Yes | bqtools until quit |
| Teamplay messages/triggers (`msg_trigger`, `tp_*`) | Yes | No | No | No | No |  |
| Voice chat | Off | Off | No | No | No | FTEQW `VOICECHAT`, `cl_voip_send` 0; QSS `cl_voip_send` 0, `+voip` |
| IRC client | Partial | No | No | No | No | FTEQW plugin |
| Force skins (enemyskin/teamskin, noskins) | Yes | No | No | No | Yes |  |
| Force colours (enemycolor/teamcolor) | Yes | Partial | Partial | No | Yes | QSS only `gl_nocolors` (no colours at all). Ironwail only `gl_nocolors` |
| Setting for the chat message sound | Yes | No | No | Yes | No | FTEQW `cl_chatsound`; DarkPlaces `con_chatsound`; Ironwail always plays it |
| Separate chat area on screen | Off | No | No | Off | No | FTEQW `con_separatechat` 0; DarkPlaces `con_chat` 0 |

### Sound

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| WAV effects with loop cues | Yes | Yes | Yes | Yes | Yes | 8/16-bit |
| Ogg/Opus/FLAC sound effects | Yes | No | No | Partial | Yes | FTEQW by extension .opus/.ogg. DarkPlaces Ogg Vorbis only (and tracker files); no Opus or FLAC. bqtools also MP3 |
| 3D spatialisation | Yes | Yes | Yes | Yes | Yes |  |
| Speaker count / surround (`s_numspeakers`) | Yes | No | No | Yes | No | DarkPlaces `snd_channels`, up to 8 |
| Stereo swap (`s_swapstereo`) | Yes | No | No | Yes | No | DarkPlaces `snd_swapstereo` |
| Resampling options | Yes | Yes | Yes | Yes | Yes | FTEQW and bqtools `s_linearresample`; QSS `snd_mixspeed`, `snd_filterquality`. Ironwail `snd_mixspeed`, `snd_filterquality`; DarkPlaces `snd_speed` |
| Ambient sounds (level/fade) | Yes | Yes | Yes | Yes | Yes | `ambient_level`, `ambient_fade` |
| Underwater sound filter | Partial | No | Yes | Yes | Yes | FTEQW: reverb preset, OpenAL only. bqtools `snd_waterfx` 1. `snd_waterfx` 1 |
| Reverb (environmental) | Partial | No | No | No | No | FTEQW OpenAL `s_al_use_reverb` 1 |
| OpenAL backend | Yes | No | No | No | No | `AVAIL_OPENAL` |
| HRTF | Partial | No | No | No | No | FTEQW `s_al_hrtf` (OpenAL) |
| Doppler | Off | No | No | No | No | `s_doppler` 0 |
| Playback rate / follows game speed | Yes | No | No | Partial | Partial | FTEQW `snd_playbackrate`, `ignoregamespeed`; bqtools pitch via Source. DarkPlaces: the game code can set a sound's speed; no overall rate, does not follow `slowmo` |
| Output device choice | Yes | No | No | No | No | `s_device`; bqtools system default |
| Mix-ahead / mute when inactive | Yes | Partial | Partial | Yes | Yes | QSS `_snd_mixahead` only; `s_inactive`. Ironwail `_snd_mixahead`; it always mutes when inactive. DarkPlaces `snd_mutewhenidle` |
| Volume and music volume | Yes | Yes | Yes | Yes | Yes | `volume`, `bgmvolume`. DarkPlaces also `mastervolume` |
| play / stopsound / soundlist | Yes | Yes | Yes | Yes | Yes | QSS also `playvol`, `soundinfo` |
| Sounds in words, with their direction | No | No | No | No | Yes | `cl_captions`, off |
| Sounds quieter behind walls (occlusion) | No | No | No | Yes | No | DarkPlaces `snd_spatialization_occlusion`, on |
| Volume per sound channel | No | No | No | Yes | No | DarkPlaces `snd_entchannel0volume` and the like |

### Music

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Ogg Vorbis music | Yes | Yes | Yes | Yes | Yes |  |
| MP3 music | Partial | Yes | Yes | No | Yes | FTEQW built-in MP3 is Windows ACM/web; else plugin |
| Opus music | Partial | Yes | Partial | No | Yes | FTEQW needs AVAIL_OGGOPUS/web or plugin (not set in default config). Ironwail: off in the Unix Makefile, on in the Windows ones |
| FLAC music | Partial | Partial | Partial | No | Yes | FTEQW ffmpeg plugin; QSS off in Unix Makefile, on in mac/win builds. Ironwail: off in the Unix Makefile, on in the Windows ones |
| WAV music | Yes | Yes | Yes | Yes | Yes | QSS build flag `USE_CODEC_WAVE` |
| Tracker music (it/s3m/xm/mod/umx) | Partial | Partial | Partial | Partial | No | FTEQW via plugin; QSS XMP/UMX off in default Unix, on in mac/win. Ironwail: off in the Unix Makefile, on in the Windows ones; DarkPlaces: by file name through libxmp, if installed |
| MIDI | No | No | No | No | Partial | bqtools: Hexen II, macOS only |
| CD audio hardware | Yes | Partial | No | No | No | bqtools: `cd` plays files. DarkPlaces `cd` plays files |
| music / cd commands, pause, stop | Yes | Yes | Yes | Yes | Yes | Ironwail `music*`; DarkPlaces `cd` |
| Skip/seek/next track, playlist | Yes | Partial | Partial | Partial | No | FTEQW fforward/rewind/next, `media_add`; QSS `music_jump` (tracker order). Ironwail `music_jump` (tracker order); DarkPlaces `music_playlist_*` settings and a start position, no skip command |
| Music loop command / loop points | Partial | Partial | Partial | Yes | Yes | bqtools reads `LOOPSTART` and `LOOPLENGTH`. Ironwail `music_loop`, no loop points; DarkPlaces reads `LOOPSTART` and `LOOPLENGTH` |
| Fade between tracks | Yes | No | No | No | Yes | FTEQW `music_fade` |

### Filesystem

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| PAK | Yes | Yes | Yes | Yes | Yes |  |
| PK3 / ZIP / KPF | Yes | Yes | Partial | Partial | Yes | bqtools loads pk3 by itself, and [levels from a loose `.zip`](../playing/start.md#levels-that-you-download); QSS also pk4, apk. Ironwail reads only the re-release `QuakeEX.kpf`, no PK3; DarkPlaces PK3 and DPK, not `.zip` or `.kpf` |
| PK4 / APK archives | Yes | Partial | No | No | No | QSS: by extension when loaded as a package; wildcard loads pak/pk3 only. DarkPlaces loads `.obb`, not `.pk4` or `.apk` |
| VPK | Partial | No | No | No | No | FTEQW hl2 plugin |
| Archives inside archives | Yes | No | No | No | No |  |
| Load any-named pak/pk3 in game folder | Yes | Yes | No | Yes | Yes | QSS: `-nowildpaks` turns it off. Ironwail loads `pak0.pak`, `pak1.pak` and so on only |
| game / -game switching at run time | Yes | Yes | Yes | Yes | Yes | multiple `-game` stack. DarkPlaces `gamedir` |
| Manifest files (`.fmf`, -manifest) | Yes | No | No | No | No | standalone games |
| Per-user writable folder | Yes | Off | Yes | Yes | Yes | QSS `~/.quakespasm` only if built with `DO_USERDIRS` (off in mac Makefile); bqtools XDG |
| Finds Steam install | Yes | No | Yes | No | Yes | bqtools: Linux/mac/Wine paths |
| Finds GOG / Epic installs | No | No | Yes | No | Yes | bqtools via Heroic/Legendary lists and Wine folders. Ironwail: Windows only |
| `QUAKE_BASEDIR` / -basedir | Yes | Partial | Partial | Partial | Yes | QSS only has `-basedir`. `-basedir` only |
| path / which / dir listing | Yes | Yes | Partial | Yes | Partial | bqtools has `path`; no which/dir. Ironwail `path` only |

### Command line and platforms

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Dedicated server | Yes | Yes | Yes | Yes | Yes | bqtools separate `bqserver` |
| -window/-fullscreen/-nosound/-nomouse | Yes | Yes | Yes | Partial | Yes | DarkPlaces has no `-nomouse` |
| Start a level/demo from command line (+cmd) | Yes | Yes | Yes | Yes | Yes |  |
| Windows build | Yes | Yes | Yes | Yes | Partial | bqtools: as an experiment |
| macOS build | Yes | Yes | No | Yes | Yes | bqtools release: macOS 15+, arm64. Ironwail does not support macOS (needs OpenGL 4.3) |
| Linux build | Yes | Yes | Yes | Yes | Yes | bqtools `x86_64` (AVX2), arm64 |
| Android build | Yes | No | No | No | No | DarkPlaces has Android code but no build target |
| Web (WebAssembly) build | Yes | No | No | Yes | Yes | bqweb: one player, no network. DarkPlaces `emscripten-release` |

### Plugins, scripting, data

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Native plugin system | Yes | No | No | No | No | `PLUGINS` |
| SQL database for QuakeC | Yes | No | No | No | No | `USE_SQLITE`; off in client-only/no-thread builds |
| Lua game code | Off | No | No | No | No | `VM_LUA` disabled in default config |
| In-game text editor | Yes | No | No | No | No | `TEXTEDITOR` |
| TrueType / OpenType fonts | Yes | No | No | Yes | Partial | FTEQW `gl_font`; DarkPlaces `loadfont` (needs FreeType); bqtools `loadfont`, for TrueType outlines |
| Steam status and achievements | No | No | Yes | No | No | Ironwail: when run with the Steam copy |

### Screenshots, demos, video

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| screenshot command | Yes | Yes | Yes | Yes | Yes | bqtools: desktop window only |
| PNG/JPG/TGA screenshot formats | Yes | Yes | Yes | Yes | Partial | bqtools: PNG and JPG. DarkPlaces JPG by default |
| 360 / cubemap / stereo screenshots | Yes | No | No | Partial | No | `screenshot_360` etc. DarkPlaces `envmap` saves the faces of a cube map; no 360 panorama |
| Video capture (capture/capturedemo) | Yes | No | No | Yes | No | `MEDIA_ENCODER`; avplug for ffmpeg formats. DarkPlaces `cl_capturevideo` (AVI, Ogg Theora) |
