[All pages](../README.md) / Reference

# QuakeC in five engines

What a mod can use in each of the five engines.

This is a snapshot: FTEQW at commit `f09ac7c`, Quakespasm-Spiked (QSS) at `4c0c55f`, Ironwail at `d5979e2`, DarkPlaces at `d93f9c4` of [Xonotic's copy](https://github.com/xonotic/darkplaces), and bqtools as it is here. All were read from their sources and not from running them. The [comparison of the engines](engines.md) says what they do for players. [QuakeC for FTEQW](quakec-fteqw.md) is about the language and not the engine.

The words are [those of the comparison](engines.md#what-the-words-mean).

## The machine: program formats

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| progs version 6 (id) | Yes | Yes | Yes | Yes | Yes |  |
| QTest progs version 3 | Yes | No | No | No | No |  |
| Extended version 7, FTEQW 16-bit | Yes | No | No | Partial | Yes | DarkPlaces loads it with a warning; refuses files that use types or compression |
| Extended version 7, FTEQW 32-bit | Yes | No | No | Partial | Yes | DarkPlaces loads it with a warning; refuses files that use types or compression |
| Version 7, KK7 (KKQWSV) | Yes | No | No | No | No | FTEQW assumes it for unknown v7; bqtools refuses |
| Hexen II progs | Yes | No | No | No | Yes | FTEQW: HEXEN2 in default config. Ironwail and DarkPlaces refuse Hexen II progs. bqtools also reads the 32-bit ones of the unofficial patch 1.15 |
| Compressed progs | Yes | No | No | No | No |  |
| System defs CRC check | Yes | Yes | Yes | No | No | bqtools uses CRC to tell the game apart, not to refuse a program. DarkPlaces only logs a CRC it does not know |
| Rerelease (2021) progs detected/adapted | Partial | Partial | Partial | No | Yes | QSS: detects `ex_` builtins; FTEQW: notrerelease checks on extensions. Ironwail: `ex_` builtins, moved print builtin numbers, light flags |
| Line numbers / debug info (-g, `.lno`) | Yes | No | No | Yes | Yes |  |

## The machine: instructions and types

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Hexen II extended opcodes | Yes | No | No | No | Yes |  |
| Integer (int32) opcodes | Yes | No | No | Partial | Yes | DarkPlaces lacks a few, such as integer xor and mixed int/float stores |
| int64 / uint64 opcodes | Yes | No | No | No | Yes |  |
| double opcodes | Yes | No | No | No | Yes |  |
| Pointers (load/store, address of globals) | Yes | No | No | Yes | Yes | bqtools pointers are byte offsets in the program's own memory, unlike FTEQW. DarkPlaces: no one-byte or two-byte access |
| Arrays / bounds check / switch opcodes | Yes | No | No | Partial | Yes | DarkPlaces: arrays and bounds checks, no switch opcodes |
| All FTEQW opcodes accepted | Yes | No | No | Partial | Partial | bqtools refuses three unfinished FTEQW opcodes. DarkPlaces stops with an error when it reaches one it lacks |
| memalloc heap | Yes | No | No | No | Yes | QSS entry is commented out |

## The machine: strings

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| strzone / strunzone | Yes | Yes | Yes | Yes | Yes | bqtools: strings live while referenced, so strzone only copies |
| Tempstrings stay valid while referenced (garbage collected) | Yes | No | No | No | Yes | QSS uses a ring of buffers. DarkPlaces frees them when the call into QuakeC returns |
| Tempstring ring size (buffers x bytes) | unlimited | 1024 x 1024 | 1024 x 1024 | unlimited | unlimited | FTEQW: pr_tempstringcount/size apply only to a fixed buffer fallback. DarkPlaces: one buffer that grows up to 256 MB. bqtools: 256 MB of those in use |

## The machine: limits

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Runaway limit per call | 100,000,000 | 268,435,456 | 16,777,216 | 10,000,000 | 100,000,000 | bqtools CSQC/menu calls: 20,000,000. FTEQW and bqtools may count differently. DarkPlaces counts jumps, not statements; `-norunaway` turns the check off |
| Call stack depth | 1024 | 1024 | 1024 | 1024 | 1024 |  |
| Saved-locals stack (words) | 1,048,576 | 16,384 | 16,384 | 16,384 | 1,048,576 |  |
| Max edicts | 4,194,303 | 32,000 | 32,000 | 32,768 | 131,072 | FTEQW web build: 32,767. DarkPlaces: lower under the older network protocols |
| Default max edicts | 131,072 | 15,000 | 16,384 | 32,768 | 131,072 | Ironwail `max_edicts`; DarkPlaces starts at 512 and grows to the limit |
| Globals addressable (words) | 32-bit | 65,536 | 65,536 | 32-bit | 267 million | 16-bit operands without the 32-bit format. DarkPlaces and bqtools: more than 65,536 only with the 32-bit format |
| Configurable QC memory size | Yes | No | No | No | Yes | bqtools: host sets byte limit (library API) |
| Sandbox limits for untrusted programs (work/memory/text) | No | No | No | No | Yes |  |

## The machine: multiple programs and linking

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Multiple progs (addprogs) | Yes | No | No | No | No | QSS entry commented out; bqtools returns -1 |
| externcall/externvalue | Yes | No | No | No | Partial | bqtools: one program only; lookup by name with MissingFunc fallback |
| Call function by name (callfunction/isfunction) | Yes | Yes | No | Yes | Yes |  |
| Builtins bound by name (#0) | Yes | Yes | Yes | No | Yes |  |
| `autocvar_` globals | Yes | Yes | Yes | Yes | Yes | bqtools: float globals only |

## The machine: control flow, threads, faults

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| QC threads: sleep | Yes | No | No | No | No |  |
| QC threads: fork | Yes | No | No | No | No |  |
| abort builtin | Yes | No | No | No | Yes |  |
| Level survives a fault in entity code | No | No | No | No | Yes | FTEQW/QSS end the game on a runtime error. A runtime error ends the game |
| Live reload of code into a running game | Yes | No | No | No | Yes | FTEQW: applycompile command |

## The machine: debugging and tooling

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| Interactive debugger: breakpoints | Yes | No | No | Partial | Yes | bqtools: in the bqcvm tool, not a running game; also stops on break(). DarkPlaces `prvm_breakpoint` prints a stack trace and carries on; Ironwail `break` crashes the engine |
| Watchpoints | Yes | No | No | Yes | Yes | bqtools: bqcvm tool only. DarkPlaces `prvm_globalwatchpoint`, `prvm_edictwatchpoint` |
| Statement tracing (traceon) | Yes | Yes | Yes | Yes | Yes |  |
| Profiling command | Yes | Yes | Yes | Yes | Yes | bqtools counts statements. Ironwail `profile`; DarkPlaces `prvm_profile` |
| Entity dump (coredump/edicts) | Yes | Yes | Yes | Yes | Yes |  |
| Poke/evaluate QC from console | Yes | No | No | Yes | Partial | bqtools: `print` in `bqcvm`'s debugger. The console's `edict` only shows an entity. DarkPlaces `prvm_edictset`, `prvm_globalset`, `prvm_global` |
| Builtin reference dump from engine | Yes | Yes | No | No | No |  |
| Compile QC from the engine | Yes | No | No | No | Yes | FTEQW internal compiler; bqtools play compiles while running |
| Decompile progs | Yes | No | No | No | Yes | bqtools: bqcvm, and bqcc for Blood. DarkPlaces `prvm_printfunction` only disassembles |
| Time spent in each function, when profiling | Yes | No | No | Off | No | DarkPlaces `prvm_timeprofiling`; Ironwail counts statements only |
| Game saved for study when the program fails | Yes | No | No | Off | No | FTEQW `pr_coreonerror`; DarkPlaces `prvm_errordump` |
| Coverage report: which code of the program has run | No | No | No | Off | No | DarkPlaces `prvm_coverage` |

## Server program's functions

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| StartFrame | Yes | Yes | Yes | Yes | Yes |  |
| PlayerPreThink / PlayerPostThink | Yes | Yes | Yes | Yes | Yes |  |
| ClientConnect / PutClientInServer | Yes | Yes | Yes | Yes | Yes |  |
| ClientDisconnect | Yes | Yes | Yes | Yes | Yes |  |
| ClientKill | Yes | Yes | Yes | Yes | Yes |  |
| SetNewParms / SetChangeParms | Yes | Yes | Yes | Yes | Yes |  |
| parm count carried between levels | 64 | 16 | 16 | 16 | 16 | FTEQW accepts parm17..parm64; bqtools does not |
| SetTransferParms | Yes | No | No | No | No |  |
| worldspawn/spawn by classname | Yes | Yes | Yes | Yes | Yes |  |
| `spawnfunc_CLASSNAME` preferred | Yes | Yes | No | Yes | Yes |  |
| initents | Yes | No | No | No | Yes |  |
| CheckSpawn | Yes | No | No | No | Yes |  |
| SV_OnEntityPreSpawn/NoSpawn/PostSpawnFunction | Yes | No | No | Yes | Yes |  |
| EndFrame | Yes | Yes | No | Yes | Yes |  |
| `SV_RunClientCommand` | Yes | Yes | No | No | Yes | bqtools: once per frame, and once per move for players who send theirs |
| `SV_PlayerPhysics` | Yes | No | No | Yes | Yes | bqtools uses it if present, unless there's an `SV_RunClientCommand`. DarkPlaces `sv_playerphysicsqc` (on) |
| `SV_ParseClientCommand` | Yes | Yes | Yes | Yes | Yes |  |
| `CSEv_` client events (sendevent) | Yes | Yes | No | No | Yes | bqtools: up to 6 arguments |
| ConsoleCmd | Yes | No | No | Yes | Yes | server console commands |
| GameCommand (server) | No | No | No | Yes | Yes | FTEQW and QSS use the name for CSQC/menu only; FTEQW server commands sv/mod go to ConsoleCmd. DarkPlaces `sv_cmd` |
| `GE_ClientCommand` | Yes | No | No | No | No |  |
| UserCmd (QW) | Yes | No | No | No | No | FTEQW: QuakeWorld progs only |
| ChatMessage | Yes | No | No | No | No |  |
| `UserInfo_Changed` / localinfoChanged | Yes | No | No | No | No |  |
| `SV_ParseConnectionlessPacket` | Yes | No | No | No | No |  |
| `SV_CheckRejectConnection` | Yes | No | No | No | No |  |
| SpectatorConnect / Disconnect / Think | Yes | No | No | No | No | bqtools has spectators in serve, without QC calls |
| `SV_PausedTic` | Yes | No | No | Yes | Yes |  |
| `SV_ShouldPause` | Yes | No | No | No | No |  |
| `SV_Shutdown` | Yes | No | No | Yes | No |  |
| `SV_ParseClusterEvent` | Yes | No | No | No | No | FTEQW SUBSERVERS |
| `SV_AddDebugPolygons` | Yes | No | No | No | No |  |
| ClassChangeWeapon (Hexen II) | Yes | No | No | No | No |  |
| ClientReEnter (Hexen II) | Yes | No | No | No | Yes |  |
| RestoreGame | Yes | No | No | Yes | Yes |  |
| `SV_PerformSave` / `SV_PerformLoad` | Yes | No | No | No | No |  |
| `__fullspawndata`: all of an entity's map keys given to its spawn function | Yes | No | No | Yes | Yes | Lets a mod read keys that are not fields |
| `URI_Get_Callback`: answers to web requests from the program | Yes | No | No | Yes | No | bqtools programs cannot reach the network |
| `SV_ChangeTeam`: the program decides on a team or colour change | No | No | No | Yes | No |  |

## Server program's functions for one entity

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| think / touch / blocked | Yes | Yes | Yes | Yes | Yes |  |
| `.customphysics` | Yes | Yes | No | No | No | Ironwail looks the field up but never calls it |
| `.contentstransition` | Yes | No | No | Yes | No |  |
| `.camera_transform` | Yes | No | No | Yes | No |  |
| .SendEntity / .SendFlags (CSQC entities) | Yes | Yes | No | Yes | Yes | Ironwail looks the fields up but never uses them |
| `.customizeentityforclient` | Yes | Yes | No | Yes | Yes |  |

## Client program's functions

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| CSQC support as a whole | Yes | Yes | Partial | Yes | Yes | Ironwail: the HUD-only kind |
| Simple CSQC (HUD only, progs.dat/restricted) | Yes | Yes | Yes | Partial | Yes | `cl_nocsqc` turns it off in Ironwail and bqtools; DarkPlaces loads csprogs.dat only, not progs.dat |
| `CSQC_Init` | Yes | Yes | Yes | Yes | Yes |  |
| `CSQC_WorldLoaded` | Yes | No | No | No | Yes |  |
| `CSQC_Shutdown` | Yes | Yes | Yes | Yes | No | bqtools declares it but never calls it |
| `CSQC_UpdateView` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_UpdateViewLoading` | Yes | Yes | No | No | No |  |
| `CSQC_DrawHud` | Yes | Yes | Yes | Yes | Yes | bqtools: UpdateView overrides it. DarkPlaces: only when there is no `CSQC_UpdateView` |
| `CSQC_DrawScores` | Yes | Yes | Yes | Yes | Yes | Ironwail and DarkPlaces need `CSQC_DrawHud` too |
| `CSQC_InputEvent` | Yes | Yes | No | Yes | Yes |  |
| InputEvent: key down/up, mouse delta, mouse abs | Yes | Yes | No | Yes | Yes |  |
| InputEvent: joystick axis | Yes | Yes | No | No | No |  |
| InputEvent: accelerometer/gyro/focus/paste | Yes | No | No | No | No |  |
| `CSQC_Input_Frame` | Yes | Yes | No | No | Yes |  |
| `CSQC_ConsoleCommand` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_ConsoleLink` | Yes | No | No | No | No |  |
| GameCommand (CSQC) | Yes | No | No | Yes | No | FTEQW: `cl_cmd`. DarkPlaces `cl_cmd` |
| `CSQC_Ent_Update` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_Ent_Remove` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_Ent_Spawn` | Yes | No | No | Yes | No |  |
| `CSQC_Parse_Event` | Yes | Yes | No | No | Yes |  |
| `CSQC_Parse_TempEntity` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_Parse_StuffCmd` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_Parse_CenterPrint` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_Parse_Print` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_Parse_Damage` | Yes | Yes | No | No | Yes |  |
| `CSQC_Parse_SetAngles` | Yes | No | No | No | No |  |
| `CSQC_Event_Sound` | Yes | Yes | No | Yes | Yes |  |
| `CSQC_ServerSound` (deprecated) | Yes | No | No | No | No |  |
| `CSQC_RendererRestarted` | Yes | No | No | No | No |  |
| `CSQC_PlayerInfoChanged` / ServerInfoChanged | Yes | No | No | No | No |  |
| `CSQC_GenerateMaterial` | Yes | No | No | No | No |  |
| `CSQC_MapEntityEdited` | Yes | No | No | No | No |  |
| StartFrame / EndFrame on the client | Yes | No | No | No | Yes |  |
| Client-side entity think | Yes | No | No | Yes | Yes |  |
| `.predraw` per entity | Yes | Yes | No | Yes | Yes |  |

## Menu program's functions

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| MenuQC (menu.dat) as a whole | Yes | Yes | No | Yes | Yes | DarkPlaces `forceqmenu` brings back the engine menu |
| `m_init` | Yes | Yes | No | Yes | Yes |  |
| `m_shutdown` | Yes | No | No | Yes | Yes |  |
| `m_draw` | Yes | Yes | No | Yes | Yes |  |
| `m_toggle` | Yes | Yes | No | Yes | Yes |  |
| `m_keydown` / `m_keyup` | Yes | Yes | No | Yes | Yes |  |
| `Menu_InputEvent` | Yes | Yes | No | No | Yes |  |
| `m_consolecommand` | Yes | Yes | No | No | Yes |  |
| GameCommand (menu) | Yes | Yes | No | Yes | Yes | DarkPlaces `menu_cmd` |
| `m_drawloading` | Yes | No | No | No | No |  |
| `m_gethostcachecategory` | Yes | No | No | Yes | No |  |
| `Menu_RendererRestarted` | Yes | No | No | No | No |  |
| `m_newmap`: the menu program is told of a new map | No | No | No | Yes | No |  |

## Extended entity fields: looks and visibility

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `.alpha` | Yes | Yes | Yes | Yes | Yes |  |
| `.scale` | Yes | Yes | Yes | Yes | Yes |  |
| `.colormod` | Yes | Yes | No | Yes | Yes |  |
| `.glowmod` | Yes | No | No | Yes | No |  |
| `.glow_size` / `.glow_color` / `.glow_trail` | Yes | No | No | Yes | No |  |
| `.fatness` | Yes | No | No | No | No |  |
| `.color` / `.light_lev` / `.style` / `.pflags` (entity lights) | Yes | No | No | Yes | No |  |
| `.modelflags` | Yes | Yes | No | Yes | No | Ironwail adds the field but never reads it |
| `.effects` | Yes | Yes | Yes | Yes | Yes |  |
| `.traileffectnum` / `.emiteffectnum` | Yes | Yes | No | Partial | Yes | DarkPlaces: `.traileffectnum` only |
| `.viewmodelforclient` | Yes | Yes | No | Yes | Yes |  |
| `.exteriormodeltoclient` | Yes | Yes | No | Yes | Yes |  |
| `.nodrawtoclient` | Yes | Yes | No | Yes | Yes |  |
| `.drawonlytoclient` | Yes | Yes | No | Yes | Yes |  |
| `.tag_entity` / `.tag_index` (attachments) | Yes | Yes | No | Yes | Yes |  |
| `.pvsflags` | Yes | Yes | No | No | Yes |  |
| .dimension_see/seen/ghost | Yes | No | No | No | Yes |  |
| `.dimension_solid` / `.dimension_hit` | Yes | No | No | No | Yes |  |
| `.ghost_alpha` | Yes | No | No | No | Yes |  |
| `.viewzoom` | Yes | Yes | No | Yes | Yes |  |
| `.view2` | Yes | No | No | No | No |  |
| `.clientcamera` | Yes | No | No | Yes | Yes |  |
| `.vw_index` | Yes | No | No | No | No |  |

## Extended entity fields: animation

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `.frame2` / `.lerpfrac` | Yes | Yes | No | Yes | Yes |  |
| `.frame1time` / `.frame2time` | Yes | Yes | No | Yes | Yes |  |
| `.basebone` / `.baseframe` | Yes | No | No | No | Yes |  |
| `.frame3` / `.frame4` blends | Yes | No | No | Yes | No |  |
| `.skeletonindex` | Yes | No | No | Yes | Yes |  |
| `.renderflags` | Yes | Yes | No | Yes | Yes |  |
| `.drawmask` / `.entnum` (CSQC) | Yes | Yes | No | Yes | Yes |  |

## Extended entity fields: movement, physics, player

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `.gravity` | Yes | Yes | Yes | Yes | Yes |  |
| `.maxspeed` | Yes | No | No | No | Yes |  |
| `.movement` | Yes | Yes | No | Yes | Yes |  |
| `.button3` - `.button8` | Yes | Yes | No | Yes | Yes |  |
| `.buttonuse` | Yes | No | No | Yes | Yes |  |
| `.buttonchat` / `.cursor_active` / `.button9`+ | Yes | No | No | Yes | No |  |
| `.ping` / `.ping_packetloss` | Yes | No | No | Yes | Partial |  |
| `.items2` | Yes | Yes | Yes | Yes | Yes |  |
| `.punchangle` | Yes | Yes | Yes | Yes | Yes |  |
| `.idealpitch` / `.pitch_speed` | Yes | Yes | Partial | Yes | Yes | Ironwail: `.idealpitch` only |
| `.pmove_flags` | Yes | Yes | No | Yes | No | DarkPlaces: in client-side prediction |
| `.gravitydir` | Yes | No | No | No | No |  |
| `.hull` (Hexen II) | Yes | No | No | No | Yes |  |
| `.drawflags` / `.abslight` (Hexen II) | Yes | No | No | No | Yes |  |
| `.hitcontentsmaski` | Yes | No | No | No | No | DarkPlaces has `.dphitcontentsmask` under its own name |
| `.friction` (per entity) | Partial | No | No | No | Partial | bqtools: for Hexen II's mission pack only. DarkPlaces: only rigid bodies read it, and the normal build leaves them out |
| `.mass` / `.jointtype` (rigid bodies) | Partial | No | No | No | No | DarkPlaces: needs a build with `DP_LINK_ODE`, then `physics_ode 1` |
| `.geomtype` | Yes | No | No | No | No | DarkPlaces: needs a build with `DP_LINK_ODE`, then `physics_ode 1` |
| `.bouncefactor` / `.bouncestop` | Yes | No | No | Yes | No |  |
| `.clipgroup` | No | No | No | Yes | No |  |
| `.uniquespawnid` | Yes | No | No | No | Partial | bqtools only keeps it in saves |
| `.netaddress`: the player's address, for the program | Yes | No | No | Yes | No | For bans and admin mods |
| `.crypto_idfp`: a player's key fingerprint, for the program | No | No | No | Yes | No | Tells who a player is across visits |

## Globals read or written

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `trace_allsolid` ... `trace_ent`, `trace_inwater` (id set) | Yes | Yes | Yes | Yes | Yes |  |
| `trace_surfacename` / `trace_dphittexturename` | Yes | No | No | Yes | Yes |  |
| `trace_surfaceflags` / `trace_endcontents` | Yes | No | No | Partial | No | DarkPlaces has them as `trace_dphitq3surfaceflags` and `trace_dphitcontents` |
| `trace_brush_id` / `brush_faceid` / `surface_id` / `bone_id` / `triangle_id` | Yes | No | No | No | No |  |
| `trace_networkentity` (CSQC) | Yes | No | No | Yes | No |  |
| `dimension_default` / `dimension_send` | Yes | No | No | No | Partial | bqtools: `dimension_default` only |
| `physics_mode` | Yes | Yes | No | No | Yes |  |
| input_timelength/angles/movevalues/buttons/impulse/sequence | Yes | Yes | No | Partial | Yes | DarkPlaces: no `input_impulse` or `input_sequence` |
| `input_weapon` / `input_cursor*` / `input_servertime` | Yes | Yes | No | No | No |  |
| `input_lightlevel` / `input_head`*/left*/right* (VR) | Yes | No | No | No | No |  |
| `global_gravitydir` | Yes | No | No | No | No |  |
| `parm_string` / serverid | Yes | No | No | No | No |  |
| cltime / clframetime / maxclients | Yes | Yes | Yes | Partial | Yes | DarkPlaces: no `clframetime` |
| `player_localnum` / `player_localentnum` | Yes | Yes | Yes | Yes | Yes |  |
| `view_angles` / intermission / `intermission_time` | Yes | Yes | Partial | Partial | Yes | Ironwail never sets `view_angles`; DarkPlaces never sets `intermission_time` |
| clientcommandframe / servercommandframe | Yes | Yes | No | Yes | Yes | Ironwail declares them but never sets them |
| `pmove_org` / `pmove_vel` / `pmove_onground` | Yes | No | No | Yes | Yes |  |

## View properties

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| VF_MIN/SIZE/VIEWPORT | Yes | Yes | No | Yes | Yes | QSS: viewport is set only |
| VF_FOV/AFOV | Yes | Yes | No | Partial | Yes | DarkPlaces: no `VF_AFOV` |
| VF_ORIGIN/ANGLES | Yes | Yes | No | Yes | Yes |  |
| VF_DRAWWORLD/DRAWENGINESBAR/DRAWCROSSHAIR | Yes | Yes | No | Yes | Yes |  |
| `VF_PERSPECTIVE` | Yes | No | No | Yes | Yes |  |
| `VF_ACTIVESEAT` (local player) | Yes | Yes | No | No | No |  |

## Constants: effects and model flags

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| EF_BRIGHTFIELD/MUZZLEFLASH/BRIGHTLIGHT/DIMLIGHT | Yes | Yes | Yes | Yes | Yes |  |
| `EF_NODRAW` (16) | Yes | No | No | Yes | Yes |  |
| `EF_ADDITIVE` / BLUE / RED | Yes | Yes | No | Yes | Yes |  |
| `EF_FULLBRIGHT` | Yes | Yes | No | Yes | Yes |  |
| `EF_GREEN` | Yes | Yes | No | No | Yes | DarkPlaces: only when run as Tenebrae |
| `EF_NOSHADOW` | Yes | Yes | No | Yes | No |  |
| `EF_NOMODELFLAGS` | Yes | Yes | No | Yes | No |  |
| `EF_NODEPTHTEST` / NOGUNBOB / FLAME / STARDUST (DP) | Yes | No | No | Yes | No |  |
| Rerelease quad/pentagram/candle light flags | Yes | No | Partial | No | Partial | Ironwail and bqtools: quad and pentagram lights; candle is accepted but gives no light |
| `MF_` rocket/grenade/gib/rotate/tracer trails | Yes | Yes | Yes | Yes | Yes |  |

## Constants: entity flags, solid, movetype

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| FL_FLY/SWIM/MONSTER/GODMODE/NOTARGET/ITEM/ONGROUND/PARTIALGROUND/WATERJUMP/JUMPRELEASED | Yes | Yes | Yes | Yes | Yes |  |
| `FL_FINDABLE_NONSOLID` / `MOVECHAIN_ANGLE` / `CLASS_DEPENDENT` | Yes | No | No | No | Yes |  |
| `SOLID_CORPSE` (5) | Yes | Yes | No | Yes | Yes |  |
| `SOLID_BSPTRIGGER` (22) | Yes | Yes | No | No | Yes |  |
| `MOVETYPE_BOUNCEMISSILE` / FOLLOW | Yes | Yes | No | Yes | Yes |  |

## Constants: contents and traces

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `CONTENTS_EMPTY`..SKY | Yes | Yes | Yes | Yes | Yes |  |
| `CONTENTS_CURRENT_*` | Yes | Yes | Yes | No | Yes | DarkPlaces reads current volumes in a Quake map as empty, not water. bqtools: water that doesn't carry anybody |
| `CONTENTS_LADDER` | Yes | Yes | No | No | Partial | bqtools tells programs of it, but players of a QuakeC game don't climb |
| `MOVE_NORMAL` / NOMONSTERS / MISSILE | Yes | Yes | Yes | Yes | Yes |  |
| `MOVE_WORLDONLY` (3) | Yes | No | No | Yes | Yes |  |
| `MOVE_HITMODEL` / TRIGGERS / EVERYTHING / ENTCHAIN / OTHERONLY | Yes | No | No | Partial | No | DarkPlaces: `MOVE_HITMODEL` only |
| `MOVE_HITALLCONTENTS` | No | Yes | No | No | No | QSS extension |
| `MOVE_LAGGED` (lag compensation) | Yes | No | No | No | Yes |  |

## Constants: sound flags

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| SOUNDFLAG reliable (1) | Yes | Yes | No | Yes | No |  |
| SOUNDFLAG forceloop / nospatialise | Yes | Yes | No | Partial | Yes | bqtools names them repeats, even. DarkPlaces: forceloop only |
| SOUNDFLAG no-reverb (32) / follow (64) / no-replace (128) | Yes | Yes | No | No | Yes | bqtools names them dry, follows, yields |
| SOUNDFLAG unicast (256) | Yes | Yes | No | No | Yes |  |

## Constants: temp entities, messages, stats

| | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `TE_` 0-13 (spike ... colored burst/rope) | Yes | Yes | Yes | Yes | Yes |  |
| `TE_EXPLOSION2` (colour mapped) / BEAM | Yes | Yes | Yes | Yes | Yes |  |
| DP temp entities (blood, spark, custom flash...) | Yes | Yes | No | Yes | Partial | bqtools has builtins for them, such as `te_blood` |
| QW `TE_BULLET`-style and Nehahra temp entities | Yes | Partial | No | Partial | No | DarkPlaces: the Nehahra ones, not the QuakeWorld ones |
| `te_*` builtins for effects | Yes | Yes | No | Yes | Yes | [Each of them](#builtins) |
| QC-written svc messages (WriteByte protocol) | Yes | Yes | Yes | Yes | Partial | bqtools re-reads what the mod writes |
| DP/FTEQW extended `svc_` messages | Yes | Yes | No | Yes | Partial |  |
| Stats sent to the client (max) | 256 | 256 | 256 | 256 | 256 |  |
| clientstat / globalstat / pointerstat (custom stats) | Yes | Yes | Partial | Partial | Yes | Ironwail and DarkPlaces `clientstat` only |

## The 2021 re-release

It isn't in the tables, as nobody outside can read its engine, and we didn't try it. This is what the QuakeC that id published for it declares, at commit `634eefa` of [its repository](https://github.com/id-Software/quake-rerelease-qc):

- the builtins of 1996 with their numbers, but for `bprint`, `sprint` and `centerprint`. In their places are `ex_bprint`, `ex_sprint` and `ex_centerprint`, which are found by name
- `checkextension` as `#99`, and in *Capture the Flag* `setcolor` as `#401`
- by name: `ex_localsound`, `ex_finaleFinished`, `ex_CheckPlayerEXFlags`, `ex_walkpathtogoal`, `ex_bot_movetopoint` and `ex_bot_followentity`
- by name, for what's drawn to find mistakes: `ex_draw_point`, `ex_draw_line`, `ex_draw_arrow`, `ex_draw_ray`, `ex_draw_circle`, `ex_draw_bounds`, `ex_draw_worldtext`, `ex_draw_sphere` and `ex_draw_cylinder`
- by name, in *Capture the Flag* only: `ex_prompt`, `ex_promptchoice` and `ex_clearprompt`. It asks for `checkextension("EX_PROMPT")` first

There's nothing in it for the player's side or a menu.

## Builtins

The letters say which programs can call it: S is the server's, C the client's and M the menu's. H is for the server's programs of Hexen II only, whose numbers mean something else in Quake's. bqtools has one table for all sides, so it only says Yes. `Nothing` means that a program can call it, but that nothing happens, and `Refused` that the call is an error.

| Builtin | Number | FTEQW | QSS | Ironwail | DarkPlaces | bqtools |
|---|---|---|---|---|---|---|
| `abort` | 211 | SCM | - | - | - | Yes |
| `acos` | 472 | SCM | SCM | SC | SCM | Yes |
| `adddecal` | 375 | C | - | - | - | Yes |
| `adddynamiclight` | 305 | - | - | - | C | Yes |
| `addentities` | 301 | C | C | - | C | Yes |
| `addentity` | 302 | CM | CM | - | C | Yes |
| `addentity_lighting` |  | CM | - | - | - | Yes |
| `addprogs` | 202 | SCM | - | - | - | Nothing |
| `addtrisoup_simple` |  | C | - | - | - | Yes |
| `addwantedhostcachekey` | 623 | CM | Nothing | - | M | Nothing |
| `AdvanceFrame` | 63 | H | - | - | - | H |
| `advanceweaponframe` | 83 | H | - | - | - | H |
| `aim` | 44 | SC | S | S | S | Yes |
| `altstr_count` | 82 | M | - | - | M | Yes |
| `altstr_get` | 84 | M | - | - | M | Yes |
| `altstr_ins` | 86 | M | - | - | M | Nothing |
| `altstr_prepare` | 83 | M | - | - | M | Yes |
| `altstr_set` | 85 | M | - | - | M | Yes |
| `ambientsound` | 74 | SC | SC | S | SC | Yes |
| `anglemod` | 102 | SC | SC | - | - | Yes |
| `anglesub` |  | SC | - | - | - | Yes |
| `applycustomskin` | 378 | C | - | - | - | Nothing |
| `argc` |  | C | SCM | SC | - | Yes |
| `argescape` | 295 | SCM | - | - | - | Yes |
| `argv` | 442 | SCM | SCM | SC | SCM | Yes |
| `argv_end_index` | 516 | SCM | SCM | - | SCM | Yes |
| `argv_start_index` | 515 | SCM | SCM | - | SCM | Yes |
| `asin` | 471 | SCM | SCM | SC | SCM | Yes |
| `atan` | 473 | SCM | SCM | SC | SCM | Yes |
| `atan2` | 474 | SCM | SCM | SC | SCM | Yes |
| `base64decode` |  | SCM | - | - | - | Yes |
| `base64encode` |  | SCM | - | - | - | Yes |
| `bitshift` | 218 | SC | SCM | - | SC | Yes |
| `bound` | 96 | SCM | SCM | SC | SCM | Yes |
| `boxparticles` | 502 | C | - | - | C | Yes |
| `bprint` | 23 | SCM | S | S | SM | Yes |
| `breakpoint` | 6 | SC | SC | SC | SC | Yes |
| `brush_calcfacepoints` |  | SC | - | - | - | Nothing |
| `brush_create` |  | SC | - | - | - | Nothing |
| `brush_delete` |  | SC | - | - | - | Nothing |
| `brush_findinvolume` |  | SC | - | - | - | Nothing |
| `brush_get` |  | SC | - | - | - | Nothing |
| `brush_getfacepoints` |  | SC | - | - | - | Nothing |
| `brush_selected` |  | SC | - | - | - | Nothing |
| `buf_copy` | 463 | SCM | SCM | - | SCM | Yes |
| `buf_create` | 460 | SCM | SCM | - | SCM | Yes |
| `buf_cvarlist` | 517 | SCM | SCM | - | SCM | Yes |
| `buf_del` | 461 | SCM | SCM | - | SCM | Yes |
| `buf_getsize` | 462 | SCM | SCM | - | SCM | Yes |
| `buf_implode` | 465 | SCM | SCM | - | SCM | Yes |
| `buf_loadfile` | 535 | SCM | SCM | - | SCM | Yes |
| `buf_sort` | 464 | SCM | SCM | - | SCM | Yes |
| `buf_writefile` | 536 | SCM | SCM | - | SCM | Yes |
| `bufstr_add` | 468 | SCM | SCM | - | SCM | Yes |
| `bufstr_find` | 537 | SCM | - | - | SCM | Yes |
| `bufstr_free` | 469 | SCM | SCM | - | SCM | Yes |
| `bufstr_get` | 466 | SCM | SCM | - | SCM | Yes |
| `bufstr_set` | 467 | SCM | SCM | - | SCM | Yes |
| `builtin_find` | 100 | S | SC | - | - | Yes |
| `bwriteangle` |  | S | - | - | - | Nothing |
| `bwritebyte` |  | S | - | - | - | Nothing |
| `bwritechar` |  | S | - | - | - | Nothing |
| `bwritecoord` |  | S | - | - | - | Nothing |
| `bwriteentity` |  | S | - | - | - | Nothing |
| `bwritelong` |  | S | - | - | - | Nothing |
| `bwriteshort` |  | S | - | - | - | Nothing |
| `bwritestring` |  | S | - | - | - | Nothing |
| `callfunction` | 605 | SCM | SCM | - | SCM | Yes |
| `calltimeofday` | 231 | SC | - | - | - | Yes |
| `ceil` | 38 | SCM | SCM | SC | SCM | Yes |
| `centerprint` | 73 | SC | S | S | SCM | Yes |
| `changelevel` | 70 | SCM | S | S | SM | Yes |
| `changepic` | 107 | S | - | - | - | Nothing |
| `changepitch` | 63 | SC | - | - | SC | Yes |
| `changeyaw` | 49 | SC | SC | S | SC | Yes |
| `chat` | 214 | SC | - | - | - | Nothing |
| `checkbottom` | 40 | SC | SC | S | SC | Yes |
| `checkbuiltin` |  | SCM | SCM | - | - | Yes |
| `checkclient` | 17 | SC | S | S | S | Yes |
| `checkcommand` | 294 | SCM | SCM | SC | - | Yes |
| `checkextension` | 99 | SCM | SCM | SC | SCM | Yes |
| `checkpvs` | 240 | SC | SC | - | SC | Yes |
| `chr2str` | 223 | SCM | SCM | SC | SCM | Yes |
| `cin_close` | 462 | CM | - | - | M | Nothing |
| `cin_getstate` | 464 | CM | - | - | M | Nothing |
| `cin_open` | 461 | CM | - | - | M | Nothing |
| `cin_restart` | 465 | CM | - | - | M | Nothing |
| `cin_setstate` | 463 | CM | - | - | M | Nothing |
| `CL_RotateMoves` | 638 | C | - | - | C | Nothing |
| `clearscene` | 300 | CM | CM | - | C | Yes |
| `clientcommand` | 440 | SCM | S | S | S | Yes |
| `clientcount` | 61 | M | - | - | M | Yes |
| `clientstat` | 232 | SC | S | S | S | Yes |
| `clientstate` | 62 | M | M | - | M | Yes |
| `clienttype` | 455 | SC | S | - | S | Yes |
| `clipboard_get` |  | M | - | - | - | Nothing |
| `clipboard_set` |  | CM | - | - | - | Nothing |
| `clusterevent` |  | S | - | - | - | Nothing |
| `clustertransfer` |  | S | - | - | - | Nothing |
| `con_draw` | 393 | CM | - | - | - | Nothing |
| `con_getset` | 391 | CM | - | - | - | Nothing |
| `con_input` | 394 | CM | - | - | - | Nothing |
| `con_printf` | 392 | CM | - | - | - | Nothing |
| `concatv` | 91 | H | - | - | - | H |
| `conprint` | 95 | S | - | - | - | Yes |
| `controller_query` | 740 | CM | - | - | - | Nothing |
| `controller_rumble` | 741 | CM | - | - | - | Nothing |
| `controller_rumbletriggers` | 742 | CM | - | - | - | Nothing |
| `copyentity` | 400 | SCM | SCM | - | SCM | Yes |
| `coredump` | 28 | SCM | SCM | S | SCM | Yes |
| `cos` | 61 | SCM | SCM | SC | SCM | Yes |
| `coverage` | 642 | Nothing | - | - | SCM | - |
| `cprint` | 338 | CM | C | - | - | Yes |
| `crash` | 72 | M | - | - | M | Yes |
| `crc16` | 494 | SCM | SCM | - | SCM | Yes |
| `createbuffer` |  | SCM | - | - | - | Yes |
| `crossproduct` |  | SCM | SCM | - | - | Yes |
| `crypto_getencryptlevel` | 635 | M | - | - | M | Nothing |
| `crypto_getidfp` | 634 | M | - | - | M | Nothing |
| `crypto_getidstatus` | 643 | M | - | - | M | Nothing |
| `crypto_getkeyfp` | 633 | M | - | - | M | Nothing |
| `crypto_getmyidfp` | 637 | M | - | - | M | Nothing |
| `crypto_getmyidstatus` | 641 | M | - | - | M | Nothing |
| `crypto_getmykeyfp` | 636 | M | - | - | M | Nothing |
| `csqc_cvar_defstring` | 482 | M | - | - | - | Yes |
| `CustomTempEnt` | 209 | S | - | - | - | Nothing |
| `customtempent` | 209 | C | - | - | - | Nothing |
| `cvar` | 45 | SCM | SCM | SC | SCM | Yes |
| `cvar_defstring` | 482 | SCM | SCM | - | SCM | Yes |
| `cvar_description` | 518 | SCM | SCM | - | SCM | Yes |
| `cvar_set` | 72 | SCM | SCM | SC | SCM | Yes |
| `cvar_setf` | 176 | S | - | - | - | Yes |
| `cvar_string` | 448 | SCM | SCM | - | SCM | Yes |
| `cvar_type` | 495 | SCM | SCM | - | SCM | Yes |
| `cvars_haveunsaved` |  | CM | - | - | - | Nothing |
| `delayedparticle` | 528 | - | - | - | C | - |
| `deltalisten` | 371 | C | - | - | - | Nothing |
| `digest_hex` | 639 | SCM | SCM | - | SCM | Yes |
| `digest_ptr` |  | SCM | - | - | - | Yes |
| `dowhiteflash` | 104 | H | - | - | - | H |
| `dprint` | 25 | SCM | SCM | SC | SCM | Yes |
| `dprintf` | 60 | - | - | - | - | H |
| `dprintv` | 64 | - | - | - | - | H |
| `drawcharacter` | 320 | CM | CM | C | CM | Yes |
| `drawcolorcodedstring` | 326 | - | - | - | CM | - |
| `drawfill` | 323 | CM | CM | C | CM | Yes |
| `drawgetimagesize` | 318 | CM | CM | C | CM | Yes |
| `drawline` | 315 | CM | - | - | CM | Yes |
| `drawpic` | 322 | CM | CM | C | CM | Yes |
| `drawrawstring` | 321 | CM | CM | C | - | Yes |
| `drawresetcliparea` | 325 | CM | CM | C | CM | Yes |
| `drawrotpic` |  | CM | - | - | CM | Yes |
| `drawrotpic_dp` | 329 | CM | - | - | - | Yes |
| `drawrotsubpic` |  | CM | - | - | - | Yes |
| `drawsetcliparea` | 324 | CM | CM | C | CM | Yes |
| `drawstring` | 326 | CM | CM | C | CM | Yes |
| `drawsubpic` | 328 | CM | CM | C | CM | Yes |
| `drawtextfield` |  | CM | - | - | - | Yes |
| `dropclient` | 453 | SC | S | - | S | Yes |
| `droptofloor` | 34 | SC | SC | S | SC | Yes |
| `dynamiclight_add` | 305 | C | C | - | - | Yes |
| `dynamiclight_get` | 372 | C | - | - | - | Yes |
| `dynamiclight_set` | 373 | C | - | - | - | Yes |
| `dynamiclight_spawnstatic` |  | C | - | - | - | Yes |
| `edict_num` | 459 | SC | SC | - | - | Yes |
| `effect` | 404 | SC | Nothing | - | SC | Nothing |
| `endeffect` | 89 | H | - | - | - | H |
| `entityfieldname` | 497 | SCM | SCM | - | SCM | Yes |
| `entityfieldref` |  | SCM | SCM | - | - | Yes |
| `entityfieldtype` | 498 | SCM | SCM | - | SCM | Yes |
| `entityprotection` |  | SCM | - | - | - | Nothing |
| `eprint` | 31 | SCM | SCM | S | SCM | Yes |
| `error` | 10 | SCM | SCM | S | SCM | Yes |
| `etof` | 79 | M | SCM | - | - | Yes |
| `etos` | 65 | SCM | SC | SC | SCM | Yes |
| `ex_bot_followentity` |  | Nothing | S | - | - | Nothing |
| `ex_bot_movetopoint` |  | Nothing | S | - | - | Nothing |
| `ex_bprint` |  | S | S | S | - | Yes |
| `ex_centerprint` |  | S | S | S | - | Yes |
| `ex_CheckPlayerEXFlags` |  | S | Nothing | Nothing | - | Yes |
| `ex_clearprompt` |  | S | - | - | - | Yes |
| `ex_draw_arrow` |  | Nothing | - | - | - | Nothing |
| `ex_draw_bounds` |  | Nothing | - | - | - | Nothing |
| `ex_draw_circle` |  | Nothing | - | - | - | Nothing |
| `ex_draw_cylinder` |  | Nothing | - | - | - | Nothing |
| `ex_draw_line` |  | Nothing | - | - | - | Nothing |
| `ex_draw_point` |  | Nothing | - | - | - | Nothing |
| `ex_draw_ray` |  | Nothing | - | - | - | Nothing |
| `ex_draw_sphere` |  | Nothing | - | - | - | Nothing |
| `ex_draw_worldtext` |  | Nothing | - | - | - | Nothing |
| `ex_finaleFinished` |  | S | Nothing | Nothing | - | Yes |
| `ex_localsound` |  | S | S | S | - | Yes |
| `ex_prompt` |  | S | - | - | - | Yes |
| `ex_promptchoice` |  | S | - | - | - | Yes |
| `ex_sprint` |  | S | S | S | - | Yes |
| `ex_walkpathtogoal` |  | Nothing | Nothing | Nothing | - | Yes |
| `executecommand` | 83 | S | - | - | - | Nothing |
| `externcall` | 201 | SCM | - | - | - | Yes |
| `externrefcall` | 205 | SC | - | - | - | Yes |
| `externset` | 204 | SCM | - | - | - | Yes |
| `externvalue` | 203 | SCM | - | - | - | Yes |
| `fabs` | 43 | SCM | SCM | SC | SCM | Yes |
| `fclose` | 111 | SCM | SCM | - | SCM | Yes |
| `fcopy` | 650 | SCM | - | - | - | Yes |
| `fexists` | 653 | SCM | - | - | - | Yes |
| `fgets` | 112 | SCM | SCM | - | SCM | Yes |
| `finaleFinished` |  | - | - | Nothing | - | Yes |
| `find` | 18 | SCM | SCM | S | SCM | Yes |
| `find_list` |  | SCM | - | - | - | Yes |
| `findbox` | 566 | - | - | - | SC | - |
| `findchain` | 402 | SCM | SCM | - | SCM | Yes |
| `findchainflags` | 450 | SCM | SC | - | SCM | Yes |
| `findchainfloat` | 403 | SCM | SCM | - | SCM | Yes |
| `findentity` | 98 | CM | - | - | - | Yes |
| `findentityfield` |  | SCM | SCM | - | - | Yes |
| `findflags` | 449 | SCM | SCM | - | SCM | Yes |
| `findfloat` | 98 | SCM | SC | - | SCM | Yes |
| `findfont` | 356 | CM | - | - | C | Nothing |
| `findkeysforcommand` | 521 | CM | CM | - | CM | Yes |
| `findkeysforcommand_dp` | 610 | Nothing | - | - | - | - |
| `findkeysforcommand_menu` | 610 | C | - | - | - | Yes |
| `findkeysforcommandex` |  | CM | CM | - | - | Yes |
| `findradius` | 22 | SC | SC | S | SC | Yes |
| `findradius_list` |  | SC | - | - | - | Yes |
| `floor` | 37 | SCM | SCM | SC | SCM | Yes |
| `fopen` | 110 | SCM | SCM | - | SCM | Yes |
| `forcedemoframe` | 103 | S | - | - | - | Nothing |
| `forceinfokey` | 213 | SC | S | - | - | Yes |
| `forceinfokeyblob` |  | SC | - | - | - | Yes |
| `fork` | 210 | SCM | - | - | - | Nothing |
| `fputs` | 113 | SCM | SCM | - | SCM | Yes |
| `frameduration` | 277 | SCM | SC | - | SC | Yes |
| `frameforaction` |  | SCM | - | - | - | Yes |
| `frameforname` | 276 | SCM | SC | - | SC | Yes |
| `frametoname` | 284 | SCM | SC | - | - | Yes |
| `fread` |  | SCM | - | - | - | Yes |
| `free_pic` | 453 | M | - | - | - | Yes |
| `freepic` | 319 | C | - | - | CM | Yes |
| `fremove` | 652 | SCM | - | - | - | Yes |
| `frename` | 651 | SCM | - | - | - | Yes |
| `fseek` |  | SCM | SCM | - | - | Yes |
| `fseek64` |  | SCM | - | - | - | Yes |
| `fsize` |  | SCM | - | - | - | Yes |
| `fsize64` |  | SCM | - | - | - | Yes |
| `ftoe` | 80 | M | SCM | - | SCM | Yes |
| `ftoi` |  | SCM | SCM | SC | - | Yes |
| `ftos` | 26 | SCM | SCM | SC | SCM | Yes |
| `ftou` |  | SCM | SCM | - | - | Yes |
| `fwrite` |  | SCM | - | - | - | Yes |
| `gecko_create` | 487 | CM | - | - | CM | Nothing |
| `gecko_destroy` | 488 | CM | - | - | CM | Nothing |
| `gecko_get_texture_extent` | 493 | CM | - | - | CM | Nothing |
| `gecko_getproperty` |  | CM | - | - | - | Nothing |
| `gecko_keyevent` | 490 | CM | - | - | CM | Nothing |
| `gecko_mousemove` | 491 | CM | - | - | CM | Nothing |
| `gecko_navigate` | 489 | CM | - | - | CM | Nothing |
| `gecko_resize` | 492 | CM | - | - | CM | Nothing |
| `generateentitydata` |  | SCM | - | - | - | Yes |
| `getbindmaps` | 631 | CM | Nothing | - | CM | Yes |
| `getchannellevel` |  | C | - | - | - | Yes |
| `getcursormode` |  | CM | CM | - | - | Yes |
| `getentity` | 504 | C | C | - | C | Yes |
| `getentityfieldstring` | 499 | SCM | SCM | - | SCM | Yes |
| `getentitytoken` | 355 | C | C | - | - | Yes |
| `getextresponse` | 624 | CM | - | - | SCM | Nothing |
| `getgamedirinfo` | 626 | CM | CM | - | M | Yes |
| `gethostcacheindexforkey` | 622 | CM | CM | - | M | Nothing |
| `gethostcachenumber` | 621 | CM | CM | - | M | Nothing |
| `gethostcachestring` | 612 | CM | CM | - | M | Nothing |
| `gethostcachevalue` | 611 | CM | CM | - | M | Nothing |
| `getinputstate` | 345 | C | C | - | C | Yes |
| `getkeybind` | 342 | CM | CM | - | CM | Yes |
| `getkeydest` | 602 | M | M | - | M | Yes |
| `getlight` | 92 | SC | SC | - | SC | Yes |
| `getlightstyle` |  | SC | - | - | - | Yes |
| `getlightstylergb` |  | SC | - | - | - | Yes |
| `getlocalinfo` |  | S | - | - | - | Yes |
| `getlocaluserinfo` |  | CM | - | - | - | Nothing |
| `getlocaluserinfoblob` |  | CM | - | - | - | Nothing |
| `getlocationname` |  | C | - | - | - | Nothing |
| `getmodeleventidx` |  | SCM | - | - | - | Yes |
| `getmodelindex` | 200 | SCM | - | - | - | Yes |
| `getmousepos` | 344 | CM | M | - | CM | Yes |
| `getmousetarget` | 604 | CM | M | - | M | Yes |
| `getnextmodelevent` |  | SCM | - | - | - | Yes |
| `getpackagemanagerinfo` |  | CM | - | - | - | Nothing |
| `getplayerkeyblob` |  | C | - | - | - | Yes |
| `getplayerkeyfloat` |  | C | C | C | - | Yes |
| `getplayerkeyvalue` | 348 | C | C | C | C | Yes |
| `getplayerstat` |  | C | - | - | - | Nothing |
| `getproperty` | 309 | CM | CM | - | C | Yes |
| `getqueuedaudio` |  | Nothing | - | - | - | - |
| `getqueuedaudiotime` |  | CM | - | - | - | Nothing |
| `getresolution` | 608 | CM | CM | - | M | Yes |
| `getrmqeffectsversion` | 666 | Nothing | - | - | - | - |
| `getsoundindex` |  | SC | - | - | - | Yes |
| `getsoundtime` | 533 | C | - | - | SCM | Yes |
| `getstatf` | 331 | C | C | C | C | Yes |
| `getstati` | 330 | C | C | C | C | Yes |
| `getstats` | 332 | C | C | C | C | Yes |
| `getstring` | 92 | H | - | - | - | H |
| `getsurfaceclippedpoint` | 439 | SC | SC | - | SC | Yes |
| `getsurfacenearpoint` | 438 | SC | SC | - | SC | Yes |
| `getsurfacenormal` | 436 | SC | SC | - | SC | Yes |
| `getsurfacenumpoints` | 434 | SC | SC | - | SC | Yes |
| `getsurfacenumtriangles` | 628 | SC | SC | - | SC | Yes |
| `getsurfacepoint` | 435 | SC | SC | - | SC | Yes |
| `getsurfacepointattribute` | 486 | SC | SC | - | SC | Yes |
| `getsurfacetexture` | 437 | SC | SC | - | SC | Yes |
| `getsurfacetriangle` | 629 | SC | SC | - | SC | Yes |
| `gettagindex` | 451 | SC | - | - | SC | Yes |
| `gettaginfo` | 452 | SC | - | - | SC | Yes |
| `gettime` | 519 | SM | SCM | - | SCM | Yes |
| `gettimed` |  | SCM | SCM | - | - | Yes |
| `gettimef` | 519 | C | - | - | - | Yes |
| `getviewprop` |  | - | - | - | - | Yes |
| `globalstat` | 233 | S | S | - | - | Yes |
| `gp_getbuttontype` |  | Nothing | - | - | - | - |
| `gp_getlayout` |  | CM | - | - | - | Nothing |
| `gp_rumble` |  | CM | - | - | - | Nothing |
| `gp_rumbletriggers` |  | CM | - | - | - | Nothing |
| `gp_setledcolor` |  | CM | - | - | - | Nothing |
| `gp_settriggerfx` |  | CM | - | - | - | Nothing |
| `hash_add` | 289 | SCM | - | - | - | Yes |
| `hash_createtab` | 287 | SCM | - | - | - | Yes |
| `hash_delete` | 291 | SCM | - | - | - | Yes |
| `hash_destroytab` | 288 | SCM | - | - | - | Yes |
| `hash_get` | 290 | SCM | - | - | - | Yes |
| `hash_getcb` | 293 | SCM | - | - | - | Nothing |
| `hash_getkey` | 292 | SCM | - | - | - | Yes |
| `hidepic` | 105 | S | - | - | - | Nothing |
| `hidepicent` | 109 | S | - | - | - | Nothing |
| `htos` | 262 | SCM | SCM | - | - | Yes |
| `infoadd` | 226 | SCM | SCM | - | SCM | Yes |
| `infoget` | 227 | SCM | SCM | - | SCM | Yes |
| `infokey` | 80 | SC | S | - | - | Yes |
| `infokey_blob` |  | S | - | - | - | Yes |
| `infokeyf` |  | S | S | - | - | Yes |
| `initparticlespawner` | 522 | - | - | - | C | - |
| `instr` | 206 | SC | - | - | - | Yes |
| `isbackbuffered` | 234 | S | S | - | - | Nothing |
| `iscachedpic` | 316 | CM | CM | C | CM | Yes |
| `isdemo` | 349 | CM | CM | - | CM | Yes |
| `isfunction` | 607 | SCM | SCM | - | SCM | Yes |
| `isserver` | 350 | CM | CM | - | SCM | Yes |
| `itof` |  | SCM | SCM | SC | M | Yes |
| `itos` | 260 | SCM | SCM | - | - | Yes |
| `js_run_script` |  | SCM | - | - | - | Refused |
| `json_find_object_child` |  | SCM | - | - | - | Yes |
| `json_free` |  | SCM | - | - | - | Yes |
| `json_get_child_at_index` |  | SCM | - | - | - | Yes |
| `json_get_float` |  | SCM | - | - | - | Yes |
| `json_get_integer` |  | SCM | - | - | - | Yes |
| `json_get_length` |  | SCM | - | - | - | Yes |
| `json_get_name` |  | SCM | - | - | - | Yes |
| `json_get_string` |  | SCM | - | - | - | Yes |
| `json_get_value_type` |  | SCM | - | - | - | Yes |
| `json_parse` |  | SCM | - | - | - | Yes |
| `keynumtostring` | 340 | CM | CM | - | CM | Yes |
| `keynumtostring_csqc` | 340 | M | - | - | - | Yes |
| `keynumtostring_menu` | 609 | C | - | - | - | Yes |
| `keynumtostring_omgwtf` | 520 | C | - | - | - | Yes |
| `lightstyle` | 35 | SC | SC | S | SC | Yes |
| `lightstylestatic` | 5 | H | - | - | - | H |
| `lightstylevalue` | 71 | H | - | - | - | H |
| `loadcubemap` | 358 | - | - | - | C | - |
| `loadcustomskin` | 377 | C | - | - | - | Nothing |
| `loadfont` | 357 | CM | - | - | CM | Nothing |
| `loadfromdata` | 529 | SCM | - | - | SCM | Yes |
| `loadfromfile` | 530 | SCM | - | - | SCM | Yes |
| `localcmd` | 46 | SCM | SCM | SC | SCM | Yes |
| `localsound` | 177 | SCM | CM | S | CM | Yes |
| `log` | 532 | SCM | SCM | - | SCM | Yes |
| `logarithm` |  | SCM | - | - | - | Yes |
| `logfrag` | 79 | SC | - | - | - | Nothing |
| `logtext` | 100 | S | - | - | - | Nothing |
| `makestatic` | 69 | SC | SC | S | SC | Yes |
| `makevectors` | 1 | SC | SC | S | SC | Yes |
| `map_builtin` | 220 | S | - | - | - | Yes |
| `matchangletoslope` | 99 | H | - | - | - | H |
| `matchclientname` | 241 | S | - | - | - | Yes |
| `matchpattern` | 538 | - | - | - | SCM | - |
| `max` | 95 | SCM | SCM | SC | SCM | Yes |
| `memalloc` | 384 | SCM | - | - | - | Yes |
| `memcmp` |  | SCM | - | - | - | Yes |
| `memcpy` | 386 | SCM | - | - | - | Yes |
| `memfill8` | 387 | SCM | - | - | - | Yes |
| `memfree` | 385 | SCM | - | - | - | Yes |
| `memgetval` | 388 | SCM | - | - | - | Yes |
| `memptradd` | 390 | SCM | - | - | - | Yes |
| `memrealloc` |  | SCM | - | - | - | Yes |
| `memsetval` | 389 | SCM | - | - | - | Yes |
| `memstrsize` |  | SCM | - | - | - | Yes |
| `menu_print` |  | - | M | - | - | - |
| `min` | 94 | SCM | SCM | SC | SCM | Yes |
| `mod` | 245 | SCM | SCM | SC | SC | Yes |
| `modelframecount` |  | SCM | - | - | - | Yes |
| `modelnameforindex` | 334 | SC | SC | - | SC | Yes |
| `modulo` |  | S | - | - | M | Yes |
| `movepic` | 106 | S | - | - | - | Nothing |
| `movestep` | 82 | H | - | - | - | H |
| `movetogoal` | 67 | SC | SC | S | S | Yes |
| `msprint` | 6 | M | - | - | - | Yes |
| `multicast` | 82 | SC | S | - | - | Yes |
| `mvdargc` | 85 | S | - | - | - | Yes |
| `mvdargv` | 86 | S | - | - | - | Yes |
| `mvdcalltimeofday` | 102 | S | - | - | - | Yes |
| `mvdfreestr` | 94 | S | - | - | - | Nothing |
| `mvdnewstr` | 93 | S | - | - | - | Nothing |
| `mvdstrcat` | 89 | S | - | - | - | Yes |
| `mvdstrcpy` | 97 | S | - | - | - | Nothing |
| `mvdstrlen` | 90 | S | - | - | - | Yes |
| `mvdstrncpy` | 99 | S | - | - | - | Nothing |
| `mvdtokenize` | 84 | S | - | - | - | Yes |
| `netaddress_resolve` | 625 | SCM | - | - | M | Refused |
| `nextent` | 47 | SCM | SCM | S | SCM | Yes |
| `nodegraph_graph_add_link` | 709 | Nothing | - | - | - | - |
| `nodegraph_graph_add_node` | 705 | Nothing | - | - | - | - |
| `nodegraph_graph_clear` | 703 | Nothing | - | - | - | - |
| `nodegraph_graph_does_link_exist` | 711 | Nothing | - | - | - | - |
| `nodegraph_graph_find_nearest_nodeid` | 712 | Nothing | - | - | - | - |
| `nodegraph_graph_get_node` | 708 | Nothing | - | - | - | - |
| `nodegraph_graph_is_node_valid` | 707 | Nothing | - | - | - | - |
| `nodegraph_graph_nodes_count` | 704 | Nothing | - | - | - | - |
| `nodegraph_graph_query_nodes_in_radius` | 715 | Nothing | - | - | - | - |
| `nodegraph_graph_query_nodes_in_radius_fly_reachable` | 723 | Nothing | - | - | - | - |
| `nodegraph_graph_query_nodes_in_radius_walk_reachable` | 724 | Nothing | - | - | - | - |
| `nodegraph_graph_query_nodes_linked` | 714 | Nothing | - | - | - | - |
| `nodegraph_graph_query_path` | 713 | Nothing | - | - | - | - |
| `nodegraph_graph_remove_link` | 710 | Nothing | - | - | - | - |
| `nodegraph_graph_remove_node` | 706 | Nothing | - | - | - | - |
| `nodegraph_graphset_clear` | 700 | Nothing | - | - | - | - |
| `nodegraph_graphset_load` | 701 | Nothing | - | - | - | - |
| `nodegraph_graphset_remove` | 725 | Nothing | - | - | - | - |
| `nodegraph_graphset_save` | 702 | Nothing | - | - | - | - |
| `nodegraph_moveprobe_fly` | 721 | Nothing | - | - | - | - |
| `nodegraph_moveprobe_walk` | 722 | Nothing | - | - | - | - |
| `nodegraph_query_entries_count` | 717 | Nothing | - | - | - | - |
| `nodegraph_query_get_graphid` | 719 | Nothing | - | - | - | - |
| `nodegraph_query_get_nodeid` | 720 | Nothing | - | - | - | - |
| `nodegraph_query_is_valid` | 718 | Nothing | - | - | - | - |
| `nodegraph_query_release` | 716 | Nothing | - | - | - | - |
| `normalize` | 9 | SCM | SCM | SC | SCM | Yes |
| `nudgeoutofsolid` | 567 | - | - | - | SC | - |
| `num_for_edict` | 512 | SCM | SCM | - | SCM | Yes |
| `numentityfields` | 496 | SCM | SCM | - | SCM | Yes |
| `objerror` | 11 | SCM | SCM | S | SCM | Yes |
| `openportal` | 207 | SC | - | - | - | Yes |
| `parseentitydata` | 613 | SCM | SCM | - | SCM | Yes |
| `particle` | 48 | SC | SC | S | SC | Yes |
| `particle2` | 215 | SC | - | - | - | Nothing |
| `particle3` | 216 | SC | - | - | - | Nothing |
| `particle4` | 217 | SC | - | - | - | Nothing |
| `particleeffectnum` | 335 | SC | SC | - | SC | Yes |
| `particleeffectquery` | 374 | C | - | - | - | Partial |
| `particleexplosion` | 81 | H | - | - | - | H |
| `particletheme` | 524 | - | - | - | C | - |
| `particlethemefree` | 526 | - | - | - | C | - |
| `particlethemeupdate` | 525 | - | - | - | C | - |
| `patch_create` |  | SC | - | - | - | Nothing |
| `patch_evaluate` |  | SC | - | - | - | Nothing |
| `patch_getcp` |  | SC | - | - | - | Nothing |
| `patch_getmesh` |  | SC | - | - | - | Nothing |
| `physics_addforce` | 541 | SC | - | - | SC | Nothing |
| `physics_addtorque` | 542 | SC | - | - | SC | Nothing |
| `physics_enable` | 540 | SC | - | - | SC | Nothing |
| `physics_supported` |  | S | - | - | - | Nothing |
| `plaque_draw` | 79 | H | - | - | - | H |
| `pointcontents` | 41 | SC | SC | S | SC | Yes |
| `pointcontentsmask` |  | SC | - | - | - | Yes |
| `pointerstat` |  | S | S | - | - | Yes |
| `pointparticles` | 337 | SC | SC | - | SC | Yes |
| `pointsound` | 483 | SC | SC | - | SC | Yes |
| `pow` | 97 | SCM | SCM | SC | SCM | Yes |
| `precache_file` | 68 | SCM | SCM | S | SCM | Yes |
| `precache_file2` | 77 | SC | SC | S | SC | Yes |
| `precache_file3` | 98 | - | - | - | - | H |
| `precache_file4` | 103 | H | - | - | - | H |
| `precache_model` | 20 | SCM | SCM | S | SC | Yes |
| `precache_model2` | 75 | SC | SC | S | SC | Yes |
| `precache_model3` | 97 | H | - | - | - | H |
| `precache_model4` | 102 | H | - | - | - | H |
| `precache_model5` | 116 | H | - | - | - | Yes |
| `precache_pic` | 317 | CM | CM | C | CM | Yes |
| `precache_puzzle_model` | 90 | H | - | - | - | H |
| `precache_sound` | 19 | SCM | SCM | S | SCM | Yes |
| `precache_sound2` | 76 | SC | SC | S | SC | Yes |
| `precache_sound3` | 96 | H | - | - | - | H |
| `precache_sound4` | 101 | H | - | - | - | H |
| `precache_sound5` | 117 | H | - | - | - | Yes |
| `precache_vwep_model` | 532 | S | - | - | - | Nothing |
| `print` | 339 | SCM | SCM | - | SCM | Yes |
| `print_csqc` | 339 | M | - | - | - | Yes |
| `printfloat` | 60 | H | - | - | - | Nothing |
| `printvec` | 64 | H | - | - | - | Nothing |
| `processmodelevents` |  | SCM | - | - | - | Yes |
| `project` | 311 | C | C | - | C | Yes |
| `pushmove` |  | SC | - | - | - | Yes |
| `putentityfieldstring` | 500 | SCM | SCM | - | SCM | Yes |
| `qsg_cvar_string` | 103 | S | - | - | - | Yes |
| `qtest_canreach` | 39 | Nothing | - | - | - | - |
| `qtest_setabssize` | 5 | S | - | - | - | Yes |
| `queueaudio` |  | CM | - | - | - | Nothing |
| `R_BeginPolygon` | 306 | SCM | CM | - | C | Yes |
| `R_EndPolygon` | 308 | SCM | CM | - | C | Yes |
| `R_EndPolygonRibbon` |  | C | - | - | - | Yes |
| `R_PolygonVertex` | 307 | SCM | CM | - | C | Yes |
| `r_readimage` |  | CM | - | - | - | Yes |
| `r_uploadimage` |  | CM | - | - | - | Yes |
| `rain_go` | 80 | H | - | - | - | H |
| `random` | 7 | SCM | SCM | SC | SCM | Yes |
| `randomvec` | 91 | SCM | SC | - | SCM | Yes |
| `readangle` | 365 | C | C | - | C | Yes |
| `readbyte` | 360 | C | C | - | C | Yes |
| `readchar` | 361 | C | C | - | C | Yes |
| `readcmd` |  | S | - | - | - | Nothing |
| `readcoord` | 364 | C | C | - | C | Yes |
| `readdouble` |  | C | C | - | - | Yes |
| `readentitynum` | 368 | C | C | - | - | Yes |
| `readfloat` | 367 | C | C | - | C | Yes |
| `readint` |  | C | C | - | - | Yes |
| `readint64` |  | C | C | - | - | Yes |
| `readlong` | 363 | C | C | - | C | Yes |
| `ReadPicture` | 501 | C | - | - | C | Yes |
| `readshort` | 362 | C | C | - | C | Yes |
| `readstring` | 366 | C | C | - | C | Yes |
| `readuint` |  | Nothing | C | - | - | - |
| `readuint64` |  | C | C | - | - | Yes |
| `redirectcmd` | 101 | S | - | - | - | Nothing |
| `refreshhostcache` | 620 | CM | CM | - | M | Nothing |
| `registercommand` | 352 | SCM | CM | C | SCM | Yes |
| `registercvar` | 93 | SCM | SC | - | SCM | Yes |
| `registertempent` | 208 | C | - | - | - | Nothing |
| `RegisterTempEnt` | 208 | S | - | - | - | Nothing |
| `releasecustomskin` | 379 | C | - | - | - | Nothing |
| `remapshader` |  | C | - | - | - | Nothing |
| `remove` | 15 | SCM | SCM | S | SCM | Yes |
| `removeentity` |  | C | - | - | - | Yes |
| `removeinstant` |  | SCM | - | - | - | Yes |
| `renderscene` | 304 | CM | CM | - | C | Yes |
| `resethostcachemasks` | 615 | CM | CM | - | M | Nothing |
| `resetparticle` | 523 | - | - | - | C | - |
| `resorthostcache` | 618 | CM | CM | - | M | Nothing |
| `resourcestatus` | 286 | SC | - | - | - | Yes |
| `respawnedict` |  | S | - | - | - | Nothing |
| `RewindFrame` | 65 | H | - | - | - | H |
| `rint` | 36 | SCM | SCM | SC | SCM | Yes |
| `rmtree` | 654 | SCM | - | - | - | Nothing |
| `rotatevectorsbyangle` | 235 | SC | - | - | - | Yes |
| `rotatevectorsbytag` | 234 | C | - | - | - | Yes |
| `rotatevectorsbyvectors` | 236 | SC | - | - | - | Yes |
| `route_calculate` |  | SC | - | - | - | Nothing |
| `runclientphys` | 233 | C | - | - | - | Nothing |
| `runstandardplayerphysics` | 347 | SC | SC | - | C | Yes |
| `search_begin` | 444 | SCM | SCM | - | SCM | Yes |
| `search_end` | 445 | SCM | SCM | - | SCM | Yes |
| `search_fopen` |  | SCM | - | - | - | Yes |
| `search_getfilemtime` |  | SCM | SCM | - | - | Yes |
| `search_getfilename` | 447 | SCM | SCM | - | SCM | Yes |
| `search_getfilesize` |  | SCM | SCM | - | - | Yes |
| `search_getpackagename` |  | SCM | SCM | - | - | Yes |
| `search_getsize` | 446 | SCM | SCM | - | SCM | Yes |
| `sendevent` | 359 | C | C | - | - | Yes |
| `sendpacket` | 242 | SCM | - | - | - | Refused |
| `serverkey` | 354 | SCM | SC | - | SC | Yes |
| `serverkeyblob` |  | SCM | - | - | - | Yes |
| `serverkeyfloat` |  | SCM | SC | - | - | Yes |
| `set_extra_flags` | 107 | Nothing | - | - | - | - |
| `set_fx_color` | 108 | Nothing | - | - | - | - |
| `setattachment` | 443 | SC | SC | - | SC | Yes |
| `setbindmaps` | 632 | CM | Nothing | - | CM | Yes |
| `setclass` | 66 | H | - | - | - | H |
| `setcolor` | 401 | SC | S | - | S | Yes |
| `setcursormode` | 343 | CM | CM | - | C | Yes |
| `setcustomskin` | 376 | CM | - | - | - | Nothing |
| `sethostcachemasknumber` | 617 | CM | Nothing | - | M | Nothing |
| `sethostcachemaskstring` | 616 | CM | Nothing | - | M | Nothing |
| `sethostcachesort` | 619 | CM | CM | - | M | Nothing |
| `setkeybind` | 630 | CM | CM | - | CM | Yes |
| `setkeydest` | 601 | M | M | - | M | Yes |
| `SetListener` | 351 | C | C | - | C | Yes |
| `setlocalinfo` |  | S | - | - | - | Yes |
| `setlocaluserinfo` |  | CM | - | - | - | Nothing |
| `setlocaluserinfoblob` |  | CM | - | - | - | Nothing |
| `setmodel` | 3 | SCM | SCM | S | SC | Yes |
| `setmodelindex` | 333 | C | SC | - | SC | Yes |
| `setmousepos` |  | CM | - | - | - | Nothing |
| `setmousetarget` | 603 | CM | M | - | M | Yes |
| `setorigin` | 2 | SCM | SC | S | SC | Yes |
| `setpause` | 531 | SC | - | - | SC | Yes |
| `setproperty` | 303 | CM | CM | - | C | Yes |
| `setpuzzlemodel` | 87 | H | - | - | - | H |
| `setsendneeded` |  | S | - | - | - | Yes |
| `setsensitivityscaler` | 346 | C | C | - | C | Yes |
| `setserverkey` |  | S | - | - | - | Yes |
| `setsize` | 4 | SC | SC | S | SC | Yes |
| `setspawnparms` | 78 | SC | S | S | S | Yes |
| `setup_reverb` |  | C | - | - | - | Nothing |
| `setviewprop` |  | - | - | - | - | Yes |
| `setwatchpoint` |  | SCM | - | - | - | Nothing |
| `setwindowcaption` |  | CM | CM | - | - | Nothing |
| `shaderforname` | 238 | CM | - | - | - | Nothing |
| `showpic` | 104 | S | - | - | - | Nothing |
| `showpicent` | 108 | S | - | - | - | Nothing |
| `sin` | 60 | SCM | SCM | SC | SCM | Yes |
| `skel_build` | 264 | SCM | - | - | SC | Yes |
| `skel_build_ptr` |  | SCM | - | - | - | Yes |
| `skel_copybones` | 274 | SCM | - | - | SC | Yes |
| `skel_create` | 263 | SCM | - | - | SC | Yes |
| `skel_delete` | 275 | SCM | - | - | SC | Yes |
| `skel_find_bone` | 268 | SCM | - | - | SC | Yes |
| `skel_get_boneabs` | 270 | SCM | - | - | SC | Yes |
| `skel_get_bonename` | 266 | SCM | - | - | SC | Yes |
| `skel_get_boneparent` | 267 | SCM | - | - | SC | Yes |
| `skel_get_bonerel` | 269 | SCM | - | - | SC | Yes |
| `skel_get_numbones` | 265 | SCM | - | - | SC | Yes |
| `skel_mmap` | 282 | SC | - | - | - | Nothing |
| `skel_postmul_bone` |  | SCM | - | - | - | Yes |
| `skel_premul_bone` | 272 | SCM | - | - | SC | Yes |
| `skel_premul_bones` | 273 | SCM | - | - | SC | Yes |
| `skel_ragupdate` | 281 | SC | - | - | - | Nothing |
| `skel_set_bone` | 271 | SCM | - | - | SC | Yes |
| `skel_set_bone_world` | 283 | SC | - | - | - | Yes |
| `skinforname` | 237 | SC | - | - | - | Yes |
| `skintoname` | 285 | SC | - | - | - | Yes |
| `sleep` | 212 | SCM | - | - | - | Nothing |
| `sound` | 8 | SC | SC | S | SC | Yes |
| `soundlength` | 534 | CM | CM | - | SCM | Yes |
| `soundnameforindex` |  | SC | - | - | - | Yes |
| `soundupdate` |  | C | - | - | - | Yes |
| `spawn` | 14 | SCM | SCM | S | SCM | Yes |
| `spawn_temp` | 93 | - | - | - | - | H |
| `spawnclient` | 454 | SC | S | - | S | Yes |
| `spawntemp` | 93 | H | - | - | - | Nothing |
| `sprint` | 24 | SC | S | S | SM | Yes |
| `sprintf` | 627 | SCM | SCM | SC | SCM | Yes |
| `spriteframe` |  | C | - | - | - | Yes |
| `sqlclosequery` | 253 | SC | - | - | - | Refused |
| `sqlconnect` | 250 | SC | - | - | - | Refused |
| `sqldisconnect` | 251 | SC | - | - | - | Refused |
| `sqlerror` | 255 | SC | - | - | - | Refused |
| `sqlescape` | 256 | SC | - | - | - | Refused |
| `sqlescapeblob` |  | S | - | - | - | Refused |
| `sqlopenquery` | 252 | SC | - | - | - | Refused |
| `sqlreadblob` |  | S | - | - | - | Refused |
| `sqlreadfield` | 254 | SC | - | - | - | Refused |
| `sqlreadfloat` | 258 | SC | - | - | - | Refused |
| `sqlversion` | 257 | SC | - | - | - | Refused |
| `sqrt` | 62 | SCM | SCM | SC | SCM | Yes |
| `stachievement_query` | 731 | Nothing | - | - | - | - |
| `stachievement_register` | 735 | Nothing | - | - | - | - |
| `stachievement_unlock` | 730 | Nothing | - | - | - | - |
| `stackdump` | 73 | M | - | - | M | Yes |
| `starteffect` | 88 | H | - | - | - | H |
| `stof` | 81 | SCM | SCM | SC | SCM | Yes |
| `stoh` | 261 | SCM | SCM | - | - | Yes |
| `stoi` | 259 | SCM | SCM | - | - | Yes |
| `stopsound` | 106 | SC | - | - | - | Yes |
| `stov` | 117 | SCM | SCM | SC | SCM | Yes |
| `str2byte` | 91 | S | - | - | - | Yes |
| `str2chr` | 222 | SCM | SCM | SC | SCM | Yes |
| `str2short` | 92 | S | - | - | - | Yes |
| `strcasecmp` | 229 | SCM | SCM | - | SCM | Yes |
| `strcat` | 115 | SCM | SCM | SC | SCM | Yes |
| `strcmp` | 228 | CM | - | - | - | Yes |
| `strconv` | 224 | SCM | SCM | SC | SCM | Yes |
| `strdecolorize` | 477 | SCM | SCM | - | SCM | Yes |
| `strftime` | 478 | SCM | SCM | - | SCM | Yes |
| `strhash` | 109 | H | - | - | - | Nothing |
| `stringtokeynum` | 341 | CM | CM | - | CM | Yes |
| `stringtokeynum_csqc` | 341 | M | - | - | - | Yes |
| `stringtokeynum_menu` | 614 | C | - | - | - | Yes |
| `stringwidth` | 327 | CM | CM | C | CM | Yes |
| `strireplace` | 485 | SCM | SCM | - | SCM | Yes |
| `strlen` | 114 | SCM | SCM | SC | SCM | Yes |
| `strlennocol` | 476 | SCM | SCM | - | SCM | Yes |
| `strncasecmp` | 230 | SCM | SCM | - | SCM | Yes |
| `strncmp` | 228 | SCM | SCM | - | SCM | Yes |
| `strpad` | 225 | SCM | SCM | - | SCM | Yes |
| `strreplace` | 484 | SCM | SCM | - | SCM | Yes |
| `strstr` | 98 | S | - | - | - | Yes |
| `strstrofs` | 221 | SCM | SCM | - | SCM | Yes |
| `strtolower` | 480 | SCM | SCM | - | SCM | Yes |
| `strtoupper` | 481 | SCM | SCM | - | SCM | Yes |
| `strtrim` |  | SCM | SCM | - | - | Yes |
| `strunzone` | 119 | SCM | SCM | SC | SCM | Yes |
| `strzone` | 118 | SCM | SCM | SC | SCM | Yes |
| `ststat_increment` | 733 | Nothing | - | - | - | - |
| `ststat_query` | 734 | Nothing | - | - | - | - |
| `ststat_register` | 736 | Nothing | - | - | - | - |
| `ststat_setvalue` | 732 | Nothing | - | - | - | - |
| `stuffcmd` | 21 | SC | S | S | S | Yes |
| `stuffcmdflags` |  | S | - | - | - | Yes |
| `substr` | 88 | S | - | - | - | Yes |
| `substring` | 116 | SCM | SCM | SC | SCM | Yes |
| `swriteangle` |  | S | - | - | - | Nothing |
| `swritebyte` |  | S | - | - | - | Nothing |
| `swritechar` |  | S | - | - | - | Nothing |
| `swritecoord` |  | S | - | - | - | Nothing |
| `swriteentity` |  | S | - | - | - | Nothing |
| `swritelong` |  | S | - | - | - | Nothing |
| `swriteshort` |  | S | - | - | - | Nothing |
| `swritestring` |  | S | - | - | - | Nothing |
| `tan` | 475 | SCM | SCM | SC | SCM | Yes |
| `te_beam` | 431 | SC | SC | - | SC | Yes |
| `te_blood` | 405 | SC | S | - | SC | Yes |
| `te_bloodqw` | 239 | SC | S | - | - | Yes |
| `te_bloodshower` | 406 | SC | Nothing | - | SC | Yes |
| `te_customflash` | 417 | SC | Nothing | - | SC | Yes |
| `te_explosion` | 421 | SC | SC | - | SC | Yes |
| `te_explosion2` | 427 | SC | SC | - | SC | Yes |
| `te_explosionquad` | 415 | SC | Nothing | - | SC | Yes |
| `te_explosionrgb` | 407 | SC | Nothing | - | SC | Yes |
| `te_flamejet` | 457 | SC | - | - | SC | Yes |
| `te_gunshot` | 418 | SC | SC | - | SC | Yes |
| `te_gunshotquad` | 412 | SC | Nothing | - | SC | Yes |
| `te_knightspike` | 424 | SC | SC | - | SC | Yes |
| `te_lavasplash` | 425 | SC | SC | - | SC | Yes |
| `te_lightning1` | 428 | SC | SC | - | SC | Yes |
| `te_lightning2` | 429 | SC | SC | - | SC | Yes |
| `te_lightning3` | 430 | SC | SC | - | SC | Yes |
| `te_lightningblood` | 219 | SC | S | - | - | Yes |
| `te_muzzleflash` |  | S | SC | - | - | Yes |
| `te_particlecube` | 408 | SC | Nothing | - | SC | Yes |
| `te_particlerain` | 409 | SC | S | - | SC | Yes |
| `te_particlesnow` | 410 | SC | S | - | SC | Yes |
| `te_plasmaburn` | 433 | SC | Nothing | - | SC | Yes |
| `te_smallflash` | 416 | SC | Nothing | - | SC | Yes |
| `te_spark` | 411 | SC | Nothing | - | SC | Yes |
| `te_spike` | 419 | SC | SC | - | SC | Yes |
| `te_spikequad` | 413 | SC | Nothing | - | SC | Yes |
| `te_superspike` | 420 | SC | SC | - | SC | Yes |
| `te_superspikequad` | 414 | SC | Nothing | - | SC | Yes |
| `te_tarexplosion` | 422 | SC | SC | - | SC | Yes |
| `te_teleport` | 426 | SC | SC | - | SC | Yes |
| `te_wizspike` | 423 | SC | SC | - | SC | Yes |
| `teamfield` | 87 | S | - | - | - | Nothing |
| `terrain_edit` | 278 | SC | - | - | - | Nothing |
| `timescale` | 656 | Nothing | - | - | - | - |
| `tj_cvar_string` | 97 | S | - | - | - | Yes |
| `tokenize` | 441 | SCM | SCM | SC | SCM | Yes |
| `tokenize_console` | 514 | SCM | SCM | SC | SCM | Yes |
| `tokenize_menuqc` |  | - | SCM | - | - | - |
| `tokenizebyseparator` | 479 | SCM | SCM | - | SCM | Yes |
| `touchtriggers` | 279 | SC | SC | - | - | Yes |
| `tq_fclose` | 87 | S | - | - | - | Yes |
| `tq_fgets` | 88 | S | - | - | - | Yes |
| `tq_fopen` | 86 | S | - | - | - | Yes |
| `tq_fputs` | 89 | S | - | - | - | Yes |
| `tq_stof` | 84 | S | - | - | - | Yes |
| `tq_stov` | 85 | S | - | - | - | Yes |
| `tq_strcat` | 82 | S | - | - | - | Yes |
| `tq_strlen` | 81 | S | - | - | - | Yes |
| `tq_substring` | 83 | S | - | - | - | Yes |
| `tq_unzone` | 80 | S | - | - | - | Yes |
| `tq_zone` | 79 | S | - | - | - | Yes |
| `tracearea` | 33 | H | - | - | - | Yes |
| `tracebox` | 90 | SC | SC | - | SC | Yes |
| `traceline` | 16 | SC | SC | S | SC | Yes |
| `traceoff` | 30 | SCM | SCM | SC | SCM | Yes |
| `traceon` | 29 | SCM | SCM | SC | SCM | Yes |
| `tracetoss` | 64 | SC | SC | - | SC | Yes |
| `trailparticles` | 336 | SC | SC | - | SC | Yes |
| `trailparticles_dp` | 336 | C | - | - | - | Yes |
| `unproject` | 310 | C | C | - | C | Yes |
| `updateinfoplaque` | 100 | H | - | - | - | H |
| `updatesoundpos` | 105 | H | - | - | - | H |
| `uri_escape` | 510 | SCM | SCM | - | SCM | Yes |
| `uri_get` | 513 | SCM | Nothing | - | SCM | Refused |
| `uri_post` | 513 | SCM | - | - | - | Refused |
| `uri_unescape` | 511 | SCM | SCM | - | SCM | Yes |
| `utof` |  | SCM | SCM | - | - | Yes |
| `V_CalcRefdef` | 640 | C | - | - | C | Nothing |
| `v_factor` | 94 | H | - | - | - | H |
| `v_factorrange` | 95 | H | - | - | - | H |
| `validstring` | 81 | M | - | - | - | Yes |
| `vectoangles` | 51 | SCM | SCM | SC | SCM | Yes |
| `vectoangles2` | 51 | - | SC | - | - | - |
| `vectorvectors` | 432 | SC | SC | SC | SC | Yes |
| `vectoyaw` | 13 | SCM | SCM | SC | SCM | Yes |
| `vhlen` | 50 | H | - | - | - | H |
| `videoplaying` | 355 | M | - | - | CM | Nothing |
| `vlen` | 12 | SCM | SCM | SC | SCM | Yes |
| `vtos` | 27 | SCM | SCM | SC | SCM | Yes |
| `walkmove` | 32 | SC | SC | S | SC | Yes |
| `walkmovedist` | 655 | S | - | - | - | Yes |
| `wasfreed` | 353 | SCM | SCM | - | SCM | Yes |
| `whichpack` | 503 | SCM | SCM | - | SCM | Yes |
| `WriteAngle` | 57 | S | S | S | SM | Yes |
| `WriteByte` | 52 | S | S | S | SM | Yes |
| `WriteChar` | 53 | S | S | S | SM | Yes |
| `WriteCoord` | 56 | S | S | S | SM | Yes |
| `WriteDouble` |  | S | S | - | - | Yes |
| `WriteEntity` | 59 | S | S | S | SM | Yes |
| `WriteFloat` | 280 | S | S | - | - | Yes |
| `WriteInt` |  | S | S | - | - | Yes |
| `WriteInt64` |  | S | S | - | - | Yes |
| `WriteLong` | 55 | S | S | S | SM | Yes |
| `WritePicture` | 501 | S | - | - | S | Yes |
| `WriteShort` | 54 | S | S | S | SM | Yes |
| `WriteString` | 58 | S | S | S | SM | Yes |
| `writetofile` | 606 | SCM | SCM | - | SCM | Yes |
| `WriteUInt` |  | S | S | - | - | Yes |
| `WriteUInt64` |  | S | S | - | - | Yes |
| `WriteUnterminatedString` | 456 | S | S | - | S | Yes |

## Extensions

What `checkextension` says yes to.

Ironwail says no to all but one, so that mods choose the ways that suit it. It still has the builtins of others.

| Extension | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `BX_COLOREDTEXT` | Yes | - | - | - | - |  |
| `BX_WAL_SUPPORT` | - | - | - | Yes | - |  |
| `DP_BUTTONCHAT` | - | - | - | Yes | - |  |
| `DP_BUTTONUSE` | - | - | - | Yes | - |  |
| `DP_CINEMATIC_DPV` | - | - | - | Yes | - |  |
| `DP_CL_LOADSKY` | - | - | - | Yes | - |  |
| `DP_CON_ALIASPARAMETERS` | - | - | - | Yes | Yes |  |
| `DP_CON_BESTWEAPON` | - | - | - | Yes | - |  |
| `DP_CON_EXPANDCVAR` | - | - | - | Yes | - |  |
| `DP_CON_SET` | Yes | Yes | - | Yes | Yes | The 'set' console command exists, and can be used to create/set cvars |
| `DP_CON_SETA` | Yes | Yes | - | Yes | Yes | The 'seta' console command exists, like the 'set' command, but also marks the cvar for archiving, allowing it to be written |
| `DP_CON_STARTMAP` | - | - | - | Yes | - |  |
| `DP_COVERAGE` | - | - | - | Yes | - |  |
| `DP_CRYPTO` | - | - | - | Yes | - |  |
| `DP_CSQC_BINDMAPS` | - | - | - | Yes | - |  |
| `DP_CSQC_BOXPARTICLES` | - | - | - | Yes | - |  |
| `DP_CSQC_ENTITYMODELLIGHT` | - | - | - | Yes | - |  |
| `DP_CSQC_ENTITYTRANSPARENTSORTING_OFFSET` | - | - | - | Yes | - |  |
| `DP_CSQC_ENTITYWORLDOBJECT` | - | - | - | Yes | - |  |
| `DP_CSQC_MAINVIEW` | - | - | - | Yes | - |  |
| `DP_CSQC_MINFPS_QUALITY` | - | - | - | Yes | - |  |
| `DP_CSQC_MULTIFRAME_INTERPOLATION` | - | - | - | Yes | - |  |
| `DP_CSQC_QUERYRENDERENTITY` | - | Yes | - | Yes | - |  |
| `DP_CSQC_ROTATEMOVES` | Yes | - | - | Yes | - |  |
| `DP_CSQC_SETPAUSE` | - | - | - | Yes | - |  |
| `DP_CSQC_SPAWNPARTICLE` | - | - | - | Yes | - |  |
| `DP_CSQC_V_CALCREFDEF_WIP1` | - | - | - | Yes | - |  |
| `DP_CSQC_V_CALCREFDEF_WIP2` | - | - | - | Yes | - |  |
| `DP_EF_ADDITIVE` | Yes | - | - | Yes | Yes |  |
| `DP_EF_BLUE` | Yes | Yes | - | Yes | Yes |  |
| `DP_EF_DOUBLESIDED` | - | - | - | Yes | - |  |
| `DP_EF_DYNAMICMODELLIGHT` | - | - | - | Yes | - |  |
| `DP_EF_FLAME` | - | - | - | Yes | - |  |
| `DP_EF_FULLBRIGHT` | Yes | - | - | Yes | Yes |  |
| `DP_EF_NODEPTHTEST` | Yes | - | - | Yes | - |  |
| `DP_EF_NODRAW` | Yes | - | - | Yes | Yes |  |
| `DP_EF_NOGUNBOB` | Yes | - | - | Yes | - |  |
| `DP_EF_NOSELFSHADOW` | - | - | - | Yes | - |  |
| `DP_EF_NOSHADOW` | Yes | Yes | - | Yes | - |  |
| `DP_EF_RED` | Yes | Yes | - | Yes | Yes |  |
| `DP_EF_RESTARTANIM_BIT` | - | - | - | Yes | - |  |
| `DP_EF_STARDUST` | - | - | - | Yes | - |  |
| `DP_EF_TELEPORT_BIT` | - | - | - | Yes | - |  |
| `DP_ENT_ALPHA` | Yes | Yes | - | Yes | Yes |  |
| `DP_ENT_COLORMOD` | Yes | Yes | - | Yes | Yes |  |
| `DP_ENT_CUSTOMCOLORMAP` | Yes | - | - | Yes | - |  |
| `DP_ENT_EXTERIORMODELTOCLIENT` | Yes | Yes | - | Yes | Yes |  |
| `DP_ENT_GLOW` | - | - | - | Yes | - |  |
| `DP_ENT_GLOWMOD` | - | - | - | Yes | - |  |
| `DP_ENT_LOWPRECISION` | - | - | - | Yes | - |  |
| `DP_ENT_SCALE` | Yes | Yes | - | Yes | Yes |  |
| `DP_ENT_TRAILEFFECTNUM` | Yes | Yes | - | Yes | Yes | self.traileffectnum=particleeffectnum("myeffectname"); can be used to attach a particle trail to the given server entity |
| `DP_ENT_VIEWMODEL` | Yes | Yes | - | Yes | Yes |  |
| `DP_FONT_VARIABLEWIDTH` | - | - | - | Yes | - |  |
| `DP_GECKO_SUPPORT` | Yes | - | - | - | - |  |
| `DP_GFX_EXTERNALTEXTURES` | - | - | - | Yes | - |  |
| `DP_GFX_EXTERNALTEXTURES_PERMAP` | - | - | - | Yes | - |  |
| `DP_GFX_FOG` | - | - | - | Yes | - |  |
| `DP_GFX_FONTS` | Yes | - | - | Yes | - |  |
| `DP_GFX_FONTS_FREETYPE` | - | - | - | Yes | - |  |
| `DP_GFX_MODEL_INTERPOLATION` | - | - | - | Yes | - |  |
| `DP_GFX_QUAKE3MODELTAGS` | Yes | - | - | Yes | - |  |
| `DP_GFX_SKINFILES` | Yes | - | - | Yes | - |  |
| `DP_GFX_SKYBOX` | Yes | - | - | Yes | - |  |
| `DP_HALFLIFE_MAP` | Yes | - | - | Yes | Yes |  |
| `DP_HALFLIFE_MAP_CVAR` | Yes | - | - | Yes | - |  |
| `DP_HALFLIFE_SPRITE` | - | - | - | Yes | - |  |
| `DP_INPUTBUTTONS` | Yes | Yes | - | Yes | Yes |  |
| `DP_LIGHTSTYLE_STATICVALUE` | Yes | - | - | Yes | - |  |
| `DP_LITSPRITES` | - | - | - | Yes | - |  |
| `DP_LITSUPPORT` | Yes | - | - | Yes | Yes |  |
| `DP_MENU_EXTRESPONSEPACKET` | - | - | - | Yes | - |  |
| `DP_MONSTERWALK` | Yes | - | - | Yes | Yes | MOVETYPE\_WALK is valid on non-player entities |
| `DP_MOVETYPEBOUNCEMISSILE` | Yes | - | - | Yes | Yes |  |
| `DP_MOVETYPEFLYWORLDONLY` | - | - | - | Yes | - |  |
| `DP_MOVETYPEFOLLOW` | Yes | - | - | Yes | Yes |  |
| `DP_NULL_MODEL` | - | - | - | Yes | - |  |
| `DP_PHYSICS_ODE` | - | - | - | Yes | - |  |
| `DP_QC_ASINACOSATANATAN2TAN` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_AUTOCVARS` | - | Yes | - | Yes | Yes |  |
| `DP_QC_CHANGEPITCH` | Yes | - | - | Yes | Yes |  |
| `DP_QC_CMD` | - | - | - | Yes | - |  |
| `DP_QC_COPYENTITY` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_CRC16` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_CVAR_DEFSTRING` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_CVAR_DESCRIPTION` | - | - | - | Yes | - |  |
| `DP_QC_CVAR_STRING` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_CVAR_TYPE` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_DIGEST` | - | - | - | Yes | - |  |
| `DP_QC_DIGEST_SHA256` | Yes | - | - | Yes | Yes |  |
| `DP_QC_EDICT_NUM` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_ENTITYDATA` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_ENTITYSTRING` | - | - | - | Yes | - |  |
| `DP_QC_ETOS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_EXTRESPONSEPACKET` | - | - | - | Yes | - |  |
| `DP_QC_FINDBOX` | - | - | - | Yes | - |  |
| `DP_QC_FINDCHAIN` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_FINDCHAINFLAGS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_FINDCHAINFLOAT` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_FINDCHAIN_TOFIELD` | - | - | - | Yes | Yes |  |
| `DP_QC_FINDFLAGS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_FINDFLOAT` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_FS_SEARCH` | Yes | - | - | Yes | Yes |  |
| `DP_QC_FS_SEARCH_PACKFILE` | Yes | - | - | Yes | Yes |  |
| `DP_QC_GETLIGHT` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_GETSURFACE` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_GETSURFACEPOINTATTRIBUTE` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_GETSURFACETRIANGLE` | - | Yes | - | Yes | Yes |  |
| `DP_QC_GETTAGINFO` | Yes | - | - | Yes | Yes |  |
| `DP_QC_GETTAGINFO_BONEPROPERTIES` | - | - | - | Yes | - |  |
| `DP_QC_GETTIME` | - | - | - | Yes | - |  |
| `DP_QC_GETTIME_CDTRACK` | - | - | - | Yes | - |  |
| `DP_QC_I18N` | Yes | - | - | Yes | - | Specifies that the engine uses $MODULE.dat.$LANG.po files that translates the dotranslate\_\* globals on load - these are |
| `DP_QC_LOG` | - | - | - | Yes | Yes |  |
| `DP_QC_MINMAXBOUND` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_MULTIPLETEMPSTRINGS` | Yes | Yes | - | Yes | Yes | Superseded by DP\_QC\_UNLIMITEDTEMPSTRINGS |
| `DP_QC_NUDGEOUTOFSOLID` | - | - | - | Yes | - |  |
| `DP_QC_NUM_FOR_EDICT` | - | - | - | Yes | Yes |  |
| `DP_QC_RANDOMVEC` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_RENDER_SCENE` | Yes | Yes | - | Yes | - | clearscene+addentity+setviewprop+renderscene+setmodel are available to menuqc |
| `DP_QC_SINCOSSQRTPOW` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_SPRINTF` | Yes | Yes | - | Yes | Yes | Provides the sprintf builtin, which allows for rich formatting along the lines of C's function with the same name |
| `DP_QC_STRFTIME` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_STRINGBUFFERS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_STRINGBUFFERS_CVARLIST` | - | - | - | Yes | Yes |  |
| `DP_QC_STRINGBUFFERS_EXT_WIP` | - | - | - | Yes | - |  |
| `DP_QC_STRINGCOLORFUNCTIONS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_STRING_CASE_FUNCTIONS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_STRREPLACE` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_TOKENIZEBYSEPARATOR` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_TOKENIZE_CONSOLE` | - | - | - | Yes | Yes |  |
| `DP_QC_TRACEBOX` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_TRACETOSS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_TRACE_MOVETYPES` | Yes | Yes | - | - | - |  |
| `DP_QC_TRACE_MOVETYPE_HITMODEL` | Yes | - | - | Yes | - |  |
| `DP_QC_TRACE_MOVETYPE_WORLDONLY` | Yes | - | - | Yes | Yes |  |
| `DP_QC_UNLIMITEDTEMPSTRINGS` | Yes | - | - | Yes | Yes | Supersedes DP\_QC\_MULTIPLETEMPSTRINGS, superseded by FTE\_QC\_PERSISTENTTEMPSTRINGS |
| `DP_QC_URI_ESCAPE` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_URI_GET` | Yes | - | - | Yes | - |  |
| `DP_QC_URI_POST` | Yes | - | - | Yes | - |  |
| `DP_QC_VECTOANGLES_WITH_ROLL` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_VECTORVECTORS` | Yes | Yes | - | Yes | Yes |  |
| `DP_QC_WHICHPACK` | Yes | Yes | - | Yes | Yes |  |
| `DP_QUAKE2_MODEL` | Yes | - | - | Yes | - |  |
| `DP_QUAKE2_SPRITE` | Yes | - | - | Yes | - |  |
| `DP_QUAKE3_MAP` | Yes | - | - | Yes | - |  |
| `DP_QUAKE3_MODEL` | Yes | - | - | Yes | Yes |  |
| `DP_REGISTERCVAR` | Yes | Yes | - | Yes | Yes |  |
| `DP_RM_CLIPGROUP` | - | - | - | Yes | - |  |
| `DP_SKELETONOBJECTS` | - | - | - | Yes | - |  |
| `DP_SND_DIRECTIONLESSATTNNONE` | - | - | - | Yes | - |  |
| `DP_SND_FAKETRACKS` | - | - | - | Yes | - |  |
| `DP_SND_GETSOUNDTIME` | - | - | - | Yes | - |  |
| `DP_SND_OGGVORBIS` | Yes | - | - | Yes | - |  |
| `DP_SND_SETPARAMS` | - | - | - | Yes | - |  |
| `DP_SND_SOUND7_WIP1` | - | - | - | Yes | - |  |
| `DP_SND_SOUND7_WIP2` | Yes | - | - | Yes | - |  |
| `DP_SND_STEREOWAV` | Yes | - | - | Yes | Yes |  |
| `DP_SOLIDCORPSE` | Yes | - | - | Yes | Yes |  |
| `DP_SPRITE32` | Yes | - | - | Yes | Yes |  |
| `DP_SV_BOTCLIENT` | Yes | Yes | - | Yes | Yes |  |
| `DP_SV_BOUNCEFACTOR` | - | - | - | Yes | - |  |
| `DP_SV_CLIENTCAMERA` | Yes | - | - | Yes | Yes | Works like svc\_setview except also handles pvs |
| `DP_SV_CLIENTCOLORS` | Yes | - | - | Yes | Yes | Provided only for compatibility with DP |
| `DP_SV_CLIENTNAME` | Yes | - | - | Yes | Yes | Provided only for compatibility with DP |
| `DP_SV_CMD` | - | - | - | Yes | - |  |
| `DP_SV_CUSTOMIZEENTITYFORCLIENT` | Yes | Yes | - | Yes | Yes | Deprecated feature for compat with DP |
| `DP_SV_DISABLECLIENTPREDICTION` | - | - | - | Yes | - |  |
| `DP_SV_DISCARDABLEDEMO` | - | - | - | Yes | - |  |
| `DP_SV_DRAWONLYTOCLIENT` | Yes | Yes | - | Yes | Yes |  |
| `DP_SV_DROPCLIENT` | Yes | Yes | - | Yes | Yes | Equivelent to quakeworld's stuffcmd(self,"disconnect "); hack |
| `DP_SV_EFFECT` | Yes | - | - | Yes | - |  |
| `DP_SV_ENTITYCONTENTSTRANSITION` | - | - | - | Yes | - |  |
| `DP_SV_MODELFLAGS_AS_EFFECTS` | - | - | - | Yes | - |  |
| `DP_SV_MOVETYPESTEP_LANDEVENT` | - | - | - | Yes | - |  |
| `DP_SV_NETADDRESS` | - | - | - | Yes | - |  |
| `DP_SV_NODRAWTOCLIENT` | Yes | Yes | - | Yes | Yes |  |
| `DP_SV_ONENTITYNOSPAWNFUNCTION` | - | - | - | Yes | Yes |  |
| `DP_SV_ONENTITYPREPOSTSPAWNFUNCTION` | - | - | - | Yes | Yes |  |
| `DP_SV_PING` | - | - | - | Yes | Yes |  |
| `DP_SV_PING_PACKETLOSS` | - | - | - | Yes | - |  |
| `DP_SV_PLAYERPHYSICS` | Yes | - | - | Yes | Yes | Allows reworking parts of NQ player physics |
| `DP_SV_POINTPARTICLES` | - | - | - | Yes | - |  |
| `DP_SV_POINTSOUND` | Yes | Yes | - | Yes | Yes |  |
| `DP_SV_PRECACHEANYTIME` | Yes | Yes | - | Yes | Yes | Specifies that the various precache builtins can be called at any time |
| `DP_SV_PRINT` | Yes | Yes | - | Yes | Yes | Says that the print builtin can be used from nqssqc (as well as just csqc), bypassing the developer cvar issues |
| `DP_SV_PUNCHVECTOR` | - | - | - | Yes | - |  |
| `DP_SV_QCSTATUS` | - | - | - | Yes | - |  |
| `DP_SV_ROTATINGBMODEL` | Yes | Yes | - | Yes | Yes | Engines that support this support avelocity on MOVETYPE\_PUSH entities, pushing entities out of the way as needed |
| `DP_SV_SETCOLOR` | Yes | Yes | - | Yes | Yes |  |
| `DP_SV_SHUTDOWN` | Yes | - | - | Yes | - |  |
| `DP_SV_SLOWMO` | - | - | - | Yes | - |  |
| `DP_SV_SPAWNFUNC_PREFIX` | Yes | Yes | - | Yes | Yes |  |
| `DP_SV_WRITEPICTURE` | Yes | - | - | Yes | - |  |
| `DP_SV_WRITEUNTERMINATEDSTRING` | Yes | Yes | - | Yes | Yes |  |
| `DP_TE_BLOOD` | Yes | - | - | Yes | Yes |  |
| `DP_TE_BLOODSHOWER` | - | - | - | Yes | Yes |  |
| `DP_TE_CUSTOMFLASH` | Yes | - | - | Yes | Yes |  |
| `DP_TE_EXPLOSIONRGB` | Yes | - | - | Yes | Yes |  |
| `DP_TE_FLAMEJET` | - | - | - | Yes | - |  |
| `DP_TE_PARTICLECUBE` | Yes | - | - | Yes | Yes |  |
| `DP_TE_PARTICLERAIN` | Yes | Yes | - | Yes | Yes |  |
| `DP_TE_PARTICLESNOW` | Yes | Yes | - | Yes | Yes |  |
| `DP_TE_PLASMABURN` | - | - | - | Yes | - |  |
| `DP_TE_QUADEFFECTS1` | - | - | - | Yes | - |  |
| `DP_TE_SMALLFLASH` | Yes | - | - | Yes | Yes |  |
| `DP_TE_SPARK` | Yes | - | - | Yes | Yes |  |
| `DP_TE_STANDARDEFFECTBUILTINS` | Yes | Yes | - | Yes | Yes |  |
| `DP_TRACE_HITCONTENTSMASK_SURFACEINFO` | - | - | - | Yes | - |  |
| `DP_USERMOVETYPES` | - | - | - | Yes | - |  |
| `DP_UTF8` | - | - | - | Yes | - |  |
| `DP_VIDEO_DPV` | - | - | - | Yes | - |  |
| `DP_VIDEO_SUBTITLES` | - | - | - | Yes | - |  |
| `DP_VIEWZOOM` | Yes | Yes | - | Yes | Yes |  |
| `EXT_BITSHIFT` | Yes | Yes | - | Yes | Yes |  |
| `EXT_CSQC` | Yes | Yes | - | - | Yes |  |
| `EXT_CSQC_SHARED` | Yes | - | - | - | - |  |
| `EXT_DIMENSION_GHOST` | Yes | - | - | - | Yes |  |
| `EXT_DIMENSION_PHYSICS` | Yes | - | - | - | Yes |  |
| `EXT_DIMENSION_VISIBILITY` | Yes | - | - | - | Yes |  |
| `EX_EXTENDED_EF` | - | Yes | - | - | - |  |
| `EX_MOVETYPE_GIB` | - | Yes | - | - | - |  |
| `EX_PROMPT` | Yes | - | - | - | Yes | Engine-driven alternative to centerprint menus |
| `FRIK_FILE` | Yes | Yes | - | Yes | Yes |  |
| `FTE_CALLTIMEOFDAY` | Yes | - | - | - | Yes | Replication of mvdsv functionality (call calltimeofday to cause 'timeofday' to be called, with arguments that can be saved off |
| `FTE_CSQC_ALTCONSOLES` | Yes | - | - | - | - | The engine tracks multiple consoles |
| `FTE_CSQC_BASEFRAME` | Yes | - | - | - | Yes | Specifies that .basebone, .baseframe2, .baselerpfrac, baseframe1time, etc exist in csqc |
| `FTE_CSQC_HALFLIFE_MODELS` | Yes | - | - | - | - |  |
| `FTE_CSQC_RAWIMAGES` | Yes | - | - | - | - | Provides raw rgba image access to csqc |
| `FTE_CSQC_RENDERTARGETS` | Yes | - | - | - | - | VF\_RT\_DESTCOLOUR exists and can be used to redirect any rendering to a texture instead of the screen |
| `FTE_CSQC_REVERB` | Yes | - | - | - | - | Specifies that the mod can create custom reverb effects |
| `FTE_CSQC_SERVERBROWSER` | Yes | Yes | - | - | - | Provides builtins to query the engine's serverbrowser servers list from ssqc |
| `FTE_CSQC_SKELETONOBJECTS` | Yes | - | - | Yes | Yes | Provides container objects for skeletal bone data, which can be modified on a per bone basis if needed |
| `FTE_CSQC_WINDOWCAPTION` | Yes | - | - | - | - | Provides csqc with the ability to change the window caption as displayed when running windowed or in the task bar when |
| `FTE_ENT_SKIN_CONTENTS` | Yes | Yes | - | - | Yes | self.skin = CONTENTS\_WATER; makes a brush entity into water |
| `FTE_ENT_UNIQUESPAWNID` | Yes | - | - | - | - |  |
| `FTE_EXTENDEDTEXTCODES` | Yes | - | - | - | - |  |
| `FTE_FORCEINFOKEY` | Yes | - | - | - | Yes | Provides an easy way to change a user's userinfo from the server |
| `FTE_FORCESHADER` | Yes | - | - | - | - | Allows csqc to override shaders on models with an explicitly named replacement |
| `FTE_GFX_IQM_HITMESH` | Yes | - | - | - | - | Supports hitmesh iqm extensions |
| `FTE_GFX_MODELEVENTS` | Yes | - | - | - | - | Provides a query for per-animation events in model files, including from progs/foo.mdl.events files |
| `FTE_GFX_QUAKE3SHADERS` | Yes | - | - | - | - | specifies that the engine has full support for vanilla quake3 shaders |
| `FTE_GFX_REMAPSHADER` | Yes | - | - | - | - | With the raw power of stuffcmds, the r\_remapshader console command is exposed! |
| `FTE_HEXEN2` | Yes | - | - | - | - |  |
| `FTE_INFOBLOBS` | Yes | - | - | - | - | Removes the length limits on user/server/local info strings, and allows embedded nulls and other otherwise-reserved characters |
| `FTE_ISBACKBUFFERED` | Yes | - | - | - | - | Allows you to check if a client has too many reliable messages pending |
| `FTE_MEDIA_AVI` | Yes | - | - | - | - | playfilm command supports avi files |
| `FTE_MEDIA_CIN` | Yes | - | - | - | - | playfilm command supports q2 cin files |
| `FTE_MEDIA_ROQ` | Yes | - | - | - | - | playfilm command supports q3 roq files |
| `FTE_MEMALLOC` | Yes | - | - | - | Yes | Allows dynamically allocating memory |
| `FTE_MULTIPROGS` | Yes | - | - | - | - | Multiple progs.dat files can be loaded inside the same qcvm |
| `FTE_MULTITHREADED` | Yes | - | - | - | - | Faux multithreading, allowing multiple contexts to run in sequence |
| `FTE_MVD_PLAYBACK` | Yes | - | - | - | - |  |
| `FTE_MVD_PLAYERSTATS` | Yes | - | - | - | - | In csqc, getplayerstat can be used to query any player's stats when playing back MVDs |
| `FTE_PART_NAMESPACES` | Yes | Yes | - | - | - | Specifies that the engine can use foo.bar to load effect foo from particle description bar |
| `FTE_PART_NAMESPACE_EFFECTINFO` | Yes | Yes | - | - | - | Specifies that effectinfo.bar can load effects from effectinfo.txt for DP compatibility |
| `FTE_PART_SCRIPT` | Yes | Yes | - | - | - | Specifies that the r\_particledesc cvar can be used to select a list of particle effects to load from particles/foo.cfg, the |
| `FTE_PEXT_256PACKETENTITIES` | Yes | - | - | - | - | Specifies that the client is not limited to vanilla's limit of only 64 ents visible at once |
| `FTE_PEXT_CUSTOMTENTS` | Yes | - | - | - | - |  |
| `FTE_PEXT_FATNESS` | Yes | - | - | - | - |  |
| `FTE_PEXT_FLOATCOORDS` | Yes | - | - | - | - |  |
| `FTE_PEXT_LIGHTSTYLECOL` | Yes | - | - | - | - |  |
| `FTE_PEXT_Q2BSP` | Yes | - | - | - | - | Specifies that the client supports q2bsps |
| `FTE_PEXT_Q3BSP` | Yes | - | - | - | - | Specifies that the client supports q3bsps |
| `FTE_PEXT_SETVIEW` | Yes | - | - | - | - | NQ's svc\_setview works correctly even in quakeworld |
| `FTE_PEXT_SPAWNSTATIC` | Yes | - | - | - | - |  |
| `FTE_PEXT_TE_BULLET` | Yes | - | - | - | - |  |
| `FTE_PEXT_VIEW2` | Yes | - | - | - | - |  |
| `FTE_QC_BASEFRAME` | Yes | - | - | - | - | Specifies that .basebone and .baseframe exist in ssqc |
| `FTE_QC_CHANGELEVEL_HUB` | Yes | - | - | - | - | Adds an extra argument to changelevel which is carried over to the next map in the 'startspot' global |
| `FTE_QC_CHECKCOMMAND` | Yes | Yes | Yes | - | Yes | Provides a way to test if a console command exists, and whether its a command/alias/cvar |
| `FTE_QC_CHECKPVS` | Yes | - | - | Yes | Yes |  |
| `FTE_QC_CROSSPRODUCT` | Yes | Yes | - | - | Yes |  |
| `FTE_QC_CUSTOMSKINS` | Yes | - | - | - | - | The engine supports the use of q3 skins, as well as the use of such skin 'files' to specify rich top+bottom colours, qw skins, |
| `FTE_QC_DIGEST_SHA1` | Yes | - | - | - | Yes |  |
| `FTE_QC_DIGEST_SHA224` | Yes | - | - | - | - |  |
| `FTE_QC_DIGEST_SHA384` | Yes | - | - | - | Yes |  |
| `FTE_QC_DIGEST_SHA512` | Yes | - | - | - | Yes |  |
| `FTE_QC_FILE_BINARY` | Yes | - | - | - | Yes | Extends FRIK\_FILE with binary read+write, as well as allowing seeking |
| `FTE_QC_FS_SEARCH_SIZEMTIME` | Yes | - | - | - | Yes |  |
| `FTE_QC_HARDWARECURSORS` | Yes | Yes | - | - | - | setcursormode exists in both csqc+menuqc, and accepts additional arguments to specify a cursor image to use when this module |
| `FTE_QC_HASHTABLES` | Yes | - | - | - | Yes | Provides efficient string-based lookups |
| `FTE_QC_INFOKEY` | Yes | Yes | - | - | Yes | QuakeWorld's infokey builtin works, and reports at least name+topcolor+bottomcolor+ping(in ms)+ip(unmasked, but not always |
| `FTE_QC_INTCONV` | Yes | Yes | - | - | Yes | Provides string&lt;>int conversions, including hex representations |
| `FTE_QC_MATCHCLIENTNAME` | Yes | - | - | - | Yes |  |
| `FTE_QC_MULTICAST` | Yes | Yes | - | - | Yes | QuakeWorld's multicast builtin works along with MSG\_MULTICAST, but also with unicast support |
| `FTE_QC_NPCCHAT` | Yes | - | - | - | - |  |
| `FTE_QC_PAUSED` | Yes | - | - | - | - |  |
| `FTE_QC_PERSISTENTTEMPSTRINGS` | Yes | - | - | - | Yes |  |
| `FTE_QC_RAGDOLL_WIP` | Yes | - | - | - | - |  |
| `FTE_QC_SENDPACKET` | Yes | - | - | - | - | Allows the use of out-of-band udp packets to/from other hosts |
| `FTE_QC_STUFFCMDFLAGS` | Yes | - | - | - | - | Variation on regular stuffcmd that gives control over how spectators/mvds should be treated |
| `FTE_QC_TRACETRIGGER` | Yes | - | - | - | - |  |
| `FTE_QUAKE2_CLIENT` | Yes | - | - | - | - | This engine is able to act as a quake2 client |
| `FTE_QUAKE2_SERVER` | Yes | - | - | - | - | This engine is able to act as a quake2 server |
| `FTE_QUAKE3_CLIENT` | Yes | - | - | - | - | This engine is able to act as a quake3 client |
| `FTE_QUAKE3_SERVER` | Yes | - | - | - | - | This engine is able to act as a quake3 server |
| `FTE_RAW_MAP` | Yes | - | - | - | - | This engine supports directly loading .map files, as well as realtime editing of the various brushes |
| `FTE_SOLID_BSPTRIGGER` | Yes | Yes | - | - | Yes |  |
| `FTE_SOLID_LADDER` | Yes | - | - | - | - |  |
| `FTE_SPLITSCREEN` | Yes | - | - | - | - |  |
| `FTE_SQL` | Yes | - | - | - | - | Provides sql\* builtins which can be used for sql database access |
| `FTE_SQL_MYSQL` | Yes | - | - | - | - | SQL functionality is able to utilise mysql |
| `FTE_SQL_SQLITE` | Yes | - | - | - | - | SQL functionality is able to utilise sqlite databases |
| `FTE_STRINGS` | Yes | Yes | - | Yes | Yes | Extra builtins (and additional behaviour) to make string manipulation easier |
| `FTE_SV_POINTPARTICLES` | Yes | Yes | - | - | Yes | Specifies that particleeffectnum, pointparticles, and trailparticles exist in ssqc as well as csqc |
| `FTE_SV_REENTER` | Yes | - | - | - | - |  |
| `FTE_TERRAIN_MAP` | Yes | - | - | - | - | This engine supports .hmp files, as well as terrain embedded within bsp files |
| `FTE_TE_STANDARDEFFECTBUILTINS` | Yes | - | - | - | Yes | Provides builtins to replace writebytes, with a QW compatible twist |
| `FTE_VRINPUTS` | Yes | - | - | - | - | input\_weapon, input\_left\_\*, input\_right\_\*, input\_head\_\* work, both in csqc (as inputs with suitable plugin/hardware support) |
| `KRIMZON_SV_PARSECLIENTCOMMAND` | Yes | Yes | - | Yes | Yes | SSQC's SV\_ParseClientCommand function is able to handle client 'cmd' commands |
| `NEH_CMD_PLAY2` | Yes | - | - | Yes | - |  |
| `NEH_RESTOREGAME` | Yes | - | - | Yes | Yes |  |
| `NEXUIZ_PLAYERMODEL` | - | - | - | Yes | - |  |
| `NXQ_GFX_LETTERBOX` | - | - | - | Yes | - |  |
| `PRYDON_CLIENTCURSOR` | - | - | - | Yes | - |  |
| `QSG_CVARSTRING` | Yes | - | - | - | Yes |  |
| `QWE_MVD_RECORD` | Yes | - | - | - | - |  |
| `QW_ENGINE` | Yes | - | - | - | - |  |
| `RegisterTempEnt` | Yes | - | - | - | - |  |
| `TEI_MD3_MODEL` | Yes | - | - | - | Yes |  |
| `TEI_SHOWLMP2` | Yes | - | - | - | - |  |
| `TENEBRAE_GFX_DLIGHTS` | Yes | - | - | Yes | - | Allows ssqc to attach rtlights to entities with various special properties |
| `TW_SV_STEPCONTROL` | - | - | - | Yes | - |  |
| `WritePicture` | Yes | - | - | - | - |  |
| `WriteUnterminatedString` | Yes | - | - | - | - |  |
| `ZQ_MOVETYPE_FLY` | Yes | - | - | - | Yes |  |
| `ZQ_MOVETYPE_NOCLIP` | Yes | - | - | - | Yes |  |
| `ZQ_MOVETYPE_NONE` | Yes | - | - | - | Yes |  |
| `ZQ_PAUSE` | - | - | - | Yes | Yes |  |
| `ZQ_QC_STRINGS` | Yes | Yes | - | - | Yes | The strings-only subset of FRIK\_FILE is supported |
| `ZQ_VWEP` | Yes | - | - | - | - |  |
