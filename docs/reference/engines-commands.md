[All pages](../README.md) / Reference

# Commands in five engines

Which console commands each of the five engines knows.

This is a snapshot: FTEQW at commit `f09ac7c`, Quakespasm-Spiked (QSS) at `4c0c55f`, Ironwail at `d5979e2`, DarkPlaces at `d93f9c4` of [Xonotic's copy](https://github.com/xonotic/darkplaces), and bqtools as it is here. The others were read from their sources and not from running them, and [a test](../../apps/bqplay/pages_tests.blood) holds the column of bqtools against the program. [Settings](engines-settings.md) are on a page of their own, and [the console](console.md) says how to use those of bqtools. Many of the descriptions are what the engines say of theirs: see [COPYRIGHT](../../COPYRIGHT).

FTEQW has 580 of these, QSS 176, Ironwail 170, DarkPlaces 274 and bqtools 199. A command with `+` has one with `-` too, for when the key comes up. "Server" is a command of `bqserver` alone. "Not built" is code that FTEQW's usual build leaves out. Commands that only programs send each other aren't here, nor are those that a mod adds.

## Commands of two or more engines

| Command | FTEQW | QSS | Ironwail | DarkPlaces | bqtools | |
|---|---|---|---|---|---|---|
| `alias` | Yes | Yes | Yes | Yes | Yes | Make a command of others |
| `apropos` | Yes | Yes | Yes | Yes | Yes | Find commands and settings by a word |
| `+attack` | Yes | Yes | Yes | Yes | Yes | Fire |
| `+back` | Yes | Yes | Yes | Yes | Yes | Walk back |
| `ban` | Yes | Yes | Yes | - | Server | Keep an address out |
| `bestweapon` | Yes | - | - | Yes | Yes | Take the first weapon that has ammunition |
| `bf` | Yes | Yes | Yes | Yes | Yes | Flash the view |
| `bind` | Yes | Yes | Yes | Yes | Yes | Give a key a command |
| `bindlist` | - | Yes | Yes | Yes | Yes | List the keys and their commands |
| `+button10` | Yes | - | - | Yes | - | activate button10 (behavior depends on mod) |
| `+button11` | Yes | - | - | Yes | - | activate button11 (behavior depends on mod) |
| `+button12` | Yes | - | - | Yes | - | activate button12 (behavior depends on mod) |
| `+button13` | Yes | - | - | Yes | - | activate button13 (behavior depends on mod) |
| `+button14` | Yes | - | - | Yes | - | activate button14 (behavior depends on mod) |
| `+button15` | Yes | - | - | Yes | - | activate button15 (behavior depends on mod) |
| `+button16` | Yes | - | - | Yes | - | activate button16 (behavior depends on mod) |
| `+button3` | Yes | Yes | - | Yes | Yes | What the mod makes of it |
| `+button4` | Yes | Yes | - | Yes | Yes | What the mod makes of it |
| `+button5` | Yes | Yes | - | Yes | Yes | What the mod makes of it |
| `+button6` | Yes | Yes | - | Yes | Yes | What the mod makes of it |
| `+button7` | Yes | Yes | - | Yes | Yes | What the mod makes of it |
| `+button8` | Yes | Yes | - | Yes | Yes | What the mod makes of it |
| `+button9` | Yes | - | - | Yes | - | activate button9 (behavior depends on mod) |
| `cd` | Yes | Yes | - | Yes | Yes | Control music as if from a CD |
| `centerview` | Yes | Yes | Yes | Yes | Yes | Look straight ahead |
| `changelevel` | Yes | Yes | Yes | Yes | Yes | Go to a level with what you carry |
| `changing` | Yes | - | - | Yes | - | Part of network protocols |
| `cl_cmd` | Yes | - | - | Yes | - | Calls the csqc's GameCommand function |
| `clear` | Yes | Yes | Yes | Yes | Yes | Clear the console |
| `closemenu` | Yes | - | - | - | Yes | Close the menu |
| `cmd` | Yes | Yes | Yes | Yes | Yes | Send a command to the server |
| `cmdlist` | Yes | Yes | Yes | Yes | Yes | List the commands |
| `color` | Yes | Yes | Yes | Yes | Yes | Your colours |
| `condump` | Yes | Yes | Yes | Yes | Yes | Write what the console says to a file |
| `connect` | Yes | Yes | Yes | Yes | Yes | Join a server |
| `cprint` | Yes | - | - | Yes | - | print something at the screen center |
| `ctfscores` | Yes | - | - | - | Yes | The captures of teams, from Capture the Flag |
| `curl` | Yes | - | - | Yes | - | For use by xonotic |
| `cvar_lockdefaults` | Yes | - | - | Yes | - | stores the current values of all cvars into their default values, only used once during startup after parsing default.cfg |
| `cvar_resettodefaults_all` | Yes | - | - | Yes | - | Resets all cvars to the mod's default value |
| `cvar_resettodefaults_nosaveonly` | Yes | - | - | Yes | - | Resets all unsaved cvars to the mod's default value |
| `cvar_resettodefaults_saveonly` | Yes | - | - | Yes | - | Resets all saved cvars to the mod's default value (without changing unsaved cvars) |
| `cvarlist` | Yes | Yes | Yes | Yes | Yes | List the settings |
| `cycle` | - | Yes | Yes | - | Yes | Change a setting to the next of several values |
| `defer` | Yes | - | - | Yes | Yes | Run a command after some seconds |
| `deletedemo` | - | - | - | - | Yes | Delete a recording of yours |
| `deletesave` | - | - | - | - | Yes | Delete a saved game |
| `demo_jump` | Yes | - | - | - | Yes | Go to a time in a recording |
| `demo_setspeed` | Yes | - | - | - | Yes | How fast a recording plays |
| `demos` | Yes | Yes | Yes | Yes | Yes | List the recordings |
| `df` | Yes | - | - | - | Yes | Flash the view black, as a hydra does in Hexen II |
| `dir` | Yes | Yes | - | Yes | - | Displays filesystem listings |
| `disconnect` | Yes | Yes | Yes | Yes | Yes | Leave the server |
| `echo` | Yes | Yes | Yes | Yes | Yes | Say something in the console |
| `edict` | - | Yes | Yes | - | Yes | Print an entity |
| `edictcount` | - | Yes | Yes | - | - | Count the entities |
| `edicts` | - | Yes | Yes | - | Yes | Print all entities |
| `entities` | - | Yes | Yes | Yes | Yes | Print the entities that the client shows |
| `envmap` | Yes | - | - | Yes | - | Legacy name for the screenshot\_cubemap command |
| `exec` | Yes | Yes | Yes | Yes | Yes | Run a file of commands |
| `find` | Yes | Yes | Yes | Yes | Yes | Find commands and settings by a word |
| `flocate` | Yes | Yes | - | - | - | Searches for a named file, and displays where it can be found in the OS's filesystem |
| `flush` | Yes | Yes | Yes | - | - | Free the models that are kept in memory |
| `fly` | Yes | Yes | Yes | Yes | Yes | Cheat: fly |
| `fog` | Yes | Yes | Yes | Yes | Yes | Set or print the fog |
| `force_centerview` | Yes | - | - | Yes | - | Look straight ahead |
| `+forward` | Yes | Yes | Yes | Yes | Yes | Walk forward |
| `fullinfo` | Yes | - | - | Yes | - | allows client to modify their userinfo |
| `game` | - | Yes | Yes | Yes | Yes | Change the mod |
| `gamedir` | Yes | Yes | - | Yes | Yes | Change the mod |
| `games` | - | Yes | Yes | - | - | List the mods |
| `give` | Yes | Yes | Yes | Yes | Yes | Cheat: get a weapon, ammunition or health |
| `gl_describetexturemodes` | - | Yes | Yes | - | - | List the texture filters |
| `gl_info` | - | Yes | Yes | - | - | Say what the card can do |
| `god` | Yes | Yes | Yes | Yes | Yes | Cheat: nothing hurts you |
| `heartbeat` | Yes | - | - | Yes | - | Sends an update or ping to the master server so the current server can remain listed |
| `help` | Yes | - | Yes | Yes | Yes | Show help |
| `hunk_print` | - | Yes | Yes | - | - | What is in memory |
| `if` | Yes | - | - | - | Yes | Run a command if something is so |
| `ignore` | Yes | - | - | - | Yes | Don't hear a player |
| `imagedump` | - | Yes | Yes | - | - | Write the textures to files |
| `imagelist` | - | Yes | Yes | - | - | List the textures |
| `impulse` | Yes | Yes | Yes | Yes | Yes | Send a number to the mod |
| `in` | Yes | - | - | - | Yes | Run a command after some seconds |
| `in_bind` | Yes | Yes | - | Yes | - | Binds in several layers |
| `in_unbind` | - | Yes | - | Yes | - | Binds in several layers |
| `inc` | Yes | Yes | Yes | - | Yes | Add to a setting |
| `+infoplaque` | Yes | - | - | - | Yes | The tasks, in Hexen II's mission pack |
| `invleft` | Yes | - | - | - | Yes | Choose the artifact to the left, in Hexen II |
| `invright` | Yes | - | - | - | Yes | Choose the artifact to the right, in Hexen II |
| `invuse` | Yes | - | - | - | Yes | Use the chosen artifact, in Hexen II |
| `+jump` | Yes | Yes | Yes | Yes | Yes | Jump |
| `kick` | Yes | Yes | Yes | Yes | Yes | Put a player out |
| `kill` | Yes | Yes | Yes | Yes | Yes | Start again from the beginning |
| `+klook` | Yes | Yes | Yes | Yes | Yes | The walking keys look up and down |
| `+left` | Yes | Yes | Yes | Yes | Yes | Turn left |
| `listen` | - | Yes | Yes | - | Yes | Let others join |
| `load` | Yes | Yes | Yes | Yes | Yes | Load a saved game |
| `loadfont` | Yes | - | - | Yes | - | Load a font |
| `loadsky` | Yes | - | - | Yes | - | For compat with DarkPlaces, please use r\_skybox |
| `localinfo` | Yes | - | - | - | Yes | The server's details that only it sees |
| `+lookdown` | Yes | Yes | Yes | Yes | Yes | Look down |
| `+lookup` | Yes | Yes | Yes | Yes | Yes | Look up |
| `ls` | Yes | Yes | - | Yes | - | Displays filesystem listings |
| `map` | Yes | Yes | Yes | Yes | Yes | Start a level |
| `mapname` | - | Yes | Yes | - | - | Which level this is |
| `maps` | Yes | Yes | Yes | Yes | Yes | List the levels |
| `maxplayers` | - | Yes | Yes | Yes | Yes | How many can play |
| `mcache` | - | Yes | Yes | - | - | Which models are in memory |
| `menu_cmd` | Yes | Yes | - | Yes | - | calls the menu QC function GameCommand with the supplied string as argument |
| `menu_credits` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_keys` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_load` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_main` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_maps` | - | - | Yes | - | Yes | Open that page of the menu |
| `menu_mods` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_multiplayer` | - | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_options` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_quit` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_recordings` | - | - | - | - | Yes | Open that page of the menu |
| `menu_restart` | Yes | Yes | - | Yes | - | restart menu system (reloads menu.dat) |
| `menu_save` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_setup` | Yes | - | Yes | Yes | Yes | Open that page of the menu |
| `menu_single` | Yes | - | - | - | Yes | Open that page of the menu |
| `menu_singleplayer` | - | - | Yes | Yes | - | open the singleplayer menu |
| `menu_video` | Yes | - | Yes | Yes | - | Open that page of the menu |
| `messagemode` | Yes | Yes | Yes | Yes | Yes | Type something to say to all |
| `messagemode2` | Yes | Yes | Yes | Yes | Yes | Type something to say to your team |
| `+mlook` | Yes | Yes | Yes | Yes | Yes | The mouse looks up and down |
| `mod` | Yes | - | - | - | Yes | Send a command to the mod |
| `mods` | - | Yes | Yes | - | Yes | List the mods |
| `+movedown` | Yes | Yes | Yes | Yes | Yes | Swim down |
| `+moveleft` | Yes | Yes | Yes | Yes | Yes | Step left |
| `+moveright` | Yes | Yes | Yes | Yes | Yes | Step right |
| `+moveup` | Yes | Yes | Yes | Yes | Yes | Swim up |
| `music` | Yes | Yes | Yes | - | Yes | Play music |
| `music_jump` | - | Yes | Yes | - | - | Go to a place in a tracker song |
| `music_loop` | - | Yes | Yes | - | - | Repeat music |
| `music_pause` | - | Yes | Yes | - | Yes | Pause music |
| `music_resume` | - | Yes | Yes | - | Yes | Go on with music |
| `music_stop` | - | Yes | Yes | - | - | Stop music |
| `name` | - | Yes | Yes | Yes | Yes | Your name |
| `net_ice_show` | Yes | Yes | - | - | - |  |
| `net_stats` | - | Yes | Yes | Yes | - | Counts from the network |
| `nextul` | Yes | - | - | Yes | - | For internal use |
| `noclip` | Yes | Yes | Yes | Yes | Yes | Cheat: go through walls |
| `notarget` | Yes | Yes | Yes | Yes | Yes | Cheat: monsters don't notice you |
| `p1` | Yes | - | - | - | Yes | A command for one of the players at this screen |
| `p2` | Yes | - | - | - | Yes | A command for one of the players at this screen |
| `p3` | Yes | - | - | - | Yes | A command for one of the players at this screen |
| `p4` | Yes | - | - | - | Yes | A command for one of the players at this screen |
| `packet` | Yes | - | - | Yes | - | send a packet to the specified address:port containing a text string |
| `path` | Yes | Yes | Yes | Yes | Yes | Where files are looked for |
| `pause` | Yes | Yes | Yes | Yes | Yes | Pause |
| `ping` | - | Yes | Yes | Yes | - | Everyone's delay |
| `play` | Yes | Yes | Yes | Yes | Yes | Play a sound |
| `play2` | Yes | Yes | - | Yes | - | does nothing because -nosound was specified |
| `playdemo` | Yes | Yes | Yes | Yes | Yes | Play a recording, or in bqtools a replay |
| `playvideo` | Yes | - | - | Yes | - | Play a film |
| `playvol` | Yes | Yes | Yes | Yes | - | Play a sound, so loud |
| `pointfile` | Yes | Yes | Yes | Yes | Yes | Show where a level leaks |
| `port` | - | Yes | Yes | - | Yes | The port to listen on |
| `pr_dumpplatform` | Yes | Yes | - | - | - |  |
| `profile` | - | Yes | Yes | - | Yes | How long the mod's functions take |
| `quit` | Yes | Yes | Yes | Yes | Yes | Quit |
| `r_beaminfo` | Yes | Yes | - | - | - |  |
| `r_editlights_copyinfo` | Yes | - | - | Yes | - | store a copy of all properties (except origin) of the selected light |
| `r_editlights_edit` | Yes | - | - | Yes | - | Changes named properties on the current light |
| `r_editlights_editall` | Yes | - | - | Yes | - | Like r\_editlights\_edit, but affects all lights instead of just the selected one |
| `r_editlights_lock` | Yes | - | - | Yes | - | Blocks changing the current light according the crosshair |
| `r_editlights_pasteinfo` | Yes | - | - | Yes | - | apply the stored properties onto the selected light (making it exactly identical except for origin) |
| `r_editlights_reload` | Yes | - | - | Yes | - | Reload static rtlights |
| `r_editlights_remove` | Yes | - | - | Yes | - | Removes the current light |
| `r_editlights_save` | Yes | - | - | Yes | - | Saves rtlights to maps/FOO.rtlights |
| `r_editlights_spawn` | Yes | - | - | Yes | - | Spawn a new light with default properties |
| `r_editlights_togglecorona` | Yes | - | - | Yes | - | Toggles the current light's corona field |
| `r_editlights_toggleshadow` | Yes | - | - | Yes | - | Toggles the shadow flag on the current light |
| `r_partinfo` | Yes | Yes | - | - | - |  |
| `r_partredirect` | Yes | Yes | - | - | - |  |
| `randmap` | - | Yes | Yes | - | Yes | Start any level |
| `rcon` | Yes | Yes | - | Yes | Yes | Send a command to a server from afar |
| `reconnect` | Yes | Yes | Yes | Yes | Yes | Join the last server again |
| `record` | Yes | Yes | Yes | Yes | Yes | Record a game |
| `register_bestweapon` | Yes | - | - | Yes | - | Normally set via a mod's default.cfg file |
| `reset` | - | Yes | Yes | - | Yes | Put a setting back |
| `resetall` | - | Yes | Yes | - | - | Put all settings back |
| `resetcfg` | Yes | Yes | Yes | - | - | Put all saved settings back |
| `restart` | - | Yes | Yes | Yes | Yes | Start this level again |
| `+rewind` | - | - | - | - | Yes | Go back in time |
| `+right` | Yes | Yes | Yes | Yes | Yes | Turn right |
| `save` | Yes | Yes | Yes | Yes | Yes | Save the game |
| `saveconfig` | Yes | - | - | Yes | Yes | Keep settings and keys in a file |
| `savereplay` | - | - | - | - | Yes | Keep all that you did on this level, to watch it and to play on from it |
| `say` | Yes | Yes | Yes | Yes | Yes | Say something to all |
| `say_team` | Yes | Yes | Yes | Yes | Yes | Say something to your team |
| `screenshot` | Yes | Yes | Yes | Yes | Yes | Keep a picture |
| `sendcvar` | Yes | - | - | Yes | - | sends the value of a cvar to the server as a sentcvar command, for use by QuakeC |
| `serverinfo` | Yes | Yes | - | - | Yes | The server's details that all see |
| `set` | Yes | Yes | - | Yes | Yes | Change a setting, or make one |
| `seta` | Yes | Yes | - | Yes | Yes | The same, and keep it |
| `setfl` | Yes | Yes | - | - | - | Changes the current value of the named cvar, creating it if it doesn't yet exist |
| `setinfo` | Yes | Yes | - | Yes | Yes | A detail of yours that others see |
| `setpos` | Yes | Yes | Yes | - | Yes | Cheat: go to a place |
| `+showdm` | Yes | - | - | - | Yes | The puzzle pieces, in Hexen II |
| `+showinfo` | Yes | - | - | - | Yes | The character's traits, in Hexen II |
| `+showscores` | Yes | Yes | Yes | Yes | Yes | Show the counts of all players |
| `sizedown` | Yes | Yes | Yes | Yes | Yes | A smaller view |
| `sizeup` | Yes | Yes | Yes | Yes | Yes | A larger view |
| `skins` | Yes | - | - | Yes | - | downloads missing qw skins from server |
| `sky` | Yes | Yes | Yes | - | Yes | Load a skybox |
| `slist` | - | Yes | Yes | - | Yes | List servers near you |
| `snd_restart` | Yes | Yes | - | Yes | - | restart sound system |
| `soundinfo` | Yes | Yes | Yes | Yes | - | Say how sound is set up |
| `soundlist` | Yes | Yes | Yes | Yes | Yes | List the loaded sounds |
| `+speed` | Yes | Yes | Yes | Yes | Yes | Run, or walk if you always run |
| `startdemos` | Yes | Yes | Yes | Yes | Yes | Play several recordings in turn |
| `status` | Yes | Yes | Yes | Yes | Yes | Who is on the server |
| `stop` | Yes | Yes | Yes | Yes | Yes | Stop recording |
| `stopdemo` | Yes | Yes | Yes | Yes | Yes | Stop playing a recording |
| `stopdownload` | - | Yes | - | Yes | - | terminates a download |
| `stopmusic` | Yes | - | - | - | Yes | Stop music |
| `stopsound` | Yes | Yes | Yes | Yes | Yes | Stop all sounds |
| `stopul` | Yes | - | - | Yes | - | For internal use |
| `+strafe` | Yes | Yes | Yes | Yes | Yes | The mouse and the turning keys step to the side |
| `stuffcmds` | - | Yes | Yes | Yes | - | Run the commands of the command line |
| `sv` | Yes | - | - | - | Yes | Send a command to the mod |
| `sv_cmd` | - | - | - | Yes | Yes | Send a command to the mod |
| `sv_protocol` | - | Yes | Yes | - | - | The protocol to speak |
| `sv_saveentfile` | Yes | - | - | Yes | - | Dumps a copy of the map's entities to disk, so that it can be edited and used as a replacement for slightly customised maps |
| `tell` | Yes | Yes | Yes | Yes | Yes | Say something to one player |
| `test` | - | Yes | Yes | - | - | Ask a server for its players |
| `test2` | - | Yes | Yes | - | - | Ask a server for its settings |
| `timedemo` | Yes | Yes | Yes | Yes | Yes | Play a recording as fast as it goes, and say how fast that was |
| `timerefresh` | Yes | Yes | Yes | Yes | - | turn quickly and print rendering statistcs |
| `toggle` | Yes | Yes | Yes | Yes | Yes | Change a setting between 0 and 1, or two values |
| `toggleconsole` | Yes | Yes | Yes | Yes | Yes | Open or close the console |
| `togglemap` | - | - | - | - | Yes | Show the level from above: over the view, in its corner, or not |
| `togglemenu` | Yes | Yes | Yes | Yes | Yes | Open or close the menu |
| `togglezoom` | - | - | Yes | - | Yes | Look closer until the next time |
| `tracepos` | - | Yes | Yes | - | - | Print the place you look at |
| `track` | Yes | - | - | - | Yes | Which player to watch |
| `unalias` | - | Yes | Yes | Yes | Yes | Remove an alias |
| `unaliasall` | - | Yes | Yes | - | - | Remove all aliases |
| `unban` | Yes | - | - | - | Server | Let an address in again |
| `unbind` | Yes | Yes | Yes | Yes | Yes | Take a key's command away |
| `unbindall` | Yes | Yes | Yes | Yes | Yes | Take the commands of all keys away |
| `unignore` | Yes | - | - | - | Yes | Hear a player again |
| `+use` | Yes | Yes | Yes | Yes | Yes | What the mod makes of it |
| `user` | Yes | Yes | - | Yes | - | prints additional information about a player number or name on the scoreboard |
| `users` | Yes | - | - | Yes | - | prints additional information about all players on the scoreboard |
| `v_cshift` | Yes | Yes | Yes | Yes | Yes | Tint the view |
| `version` | Yes | Yes | Yes | Yes | Yes | The program's version |
| `vid_describecurrentmode` | - | Yes | Yes | - | - | Say the screen mode |
| `vid_describemodes` | - | Yes | Yes | - | - | List the screen modes |
| `vid_restart` | Yes | Yes | Yes | Yes | - | Take up new settings of the screen |
| `vid_test` | - | Yes | Yes | - | - | Try a screen mode for a few seconds |
| `vid_unlock` | - | Yes | Yes | - | - | Let the settings of the screen change again |
| `viewframe` | - | Yes | Yes | Yes | - | Which frame a `viewthing` shows |
| `viewmodel` | - | Yes | Yes | Yes | - | Which model a `viewthing` shows |
| `viewnext` | - | Yes | Yes | Yes | - | The next frame of a `viewthing` |
| `viewpos` | - | Yes | Yes | - | Yes | Print where you are |
| `viewprev` | - | Yes | Yes | Yes | - | The frame before, of a `viewthing` |
| `+voip` | Yes | Yes | - | - | - | Talk |
| `voip` | Yes | Yes | - | - | - |  |
| `vstr` | Yes | - | - | - | Yes | Run a setting's text as commands |
| `wait` | Yes | Yes | Yes | Yes | Yes | Wait a frame |
| `+weaponwheel` | Yes | - | - | - | Yes | Choose a weapon from a wheel |
| `wf` | Yes | - | - | - | Yes | Flash the view white, as when a rider goes in Hexen II |
| `which` | Yes | Yes | - | Yes | - | Searches for a named file, and displays where it can be found in the OS's filesystem |
| `writeconfig` | - | - | Yes | - | Yes | Keep settings and keys in a file |
| `+zoom` | - | - | Yes | - | Yes | Look closer |

## Only in FTEQW

| Command | |
|---|---|
| `6dof` |  |
| `addip` | Bans, or the server's ranking |
| `adduser` | Bans, or the server's ranking |
| `aliasedit` |  |
| `aliaslevel` |  |
| `aliaslist` |  |
| `allskins` |  |
| `applycompile` | Compile or decompile QuakeC |
| `autotrack` |  |
| `banlist` | Displays a list of every banned player on the server |
| `banname` | Legacy compat, please use ban |
| `bindlevel` |  |
| `breakpoint` | Stop a mod's code at a line, or when a value changes |
| `breakpoint_csqc` | Stop a mod's code at a line, or when a value changes |
| `breakpoint_menuqc` | Stop a mod's code at a line, or when a value changes |
| `+button17` |  |
| `+button18` |  |
| `+button19` |  |
| `cancel` |  |
| `capture` | Captures realtime action to a named video file |
| `capturedemo` | capturedemo foo.dem foo.avi - Captures a named demo to a named video file |
| `capturepause` | Pauses the video capture, allowing you to avoid capturing uninteresting parts |
| `capturestop` | Aborts the current video capture |
| `cfg_load` |  |
| `cfg_reset` |  |
| `cfg_save` |  |
| `cfg_save_ifmodified` |  |
| `check_maps` | Obsolete, specific to ktpro |
| `cinematic` | Play a film |
| `cl_addport` |  |
| `cl_status` |  |
| `cl_transfer` | Connect to a different server, disconnecting from the current server only when the new server replies |
| `cl_voip_mute` |  |
| `cl_voip_unmute` |  |
| `cl_weapnext` | Select the next weapon |
| `cl_weapprev` | Select the previous weapon |
| `clientkick` |  |
| `colorize` |  |
| `colourise` |  |
| `com_reloadfilter` |  |
| `compile` | Compile or decompile QuakeC |
| `conactivate` | Brings focus to the named console |
| `conclear` | Clears a named console (instead of just the main one) |
| `conclose` | Destroys a named console |
| `conecho` | conecho consolename The Text To Echo Echos text to a named console instead of just the main one |
| `conecho_center` | conecho\_center consolename The Text To Echo Use "" for the main console |
| `conmenu` | conmenu &lt;callback> Creates a new (built-in) scripted menu |
| `connectbr` | connect address:port Connect to a qw server using the best route we can detect |
| `connectirc` | Not built. |
| `connectnq` | `"Connects to the specified server, defaulting to port "STRINGIFY(PORT\_NQSERVER)" |
| `connectq2e` | `"Connects to the specified server, defaulting to port "STRINGIFY(PORT\_Q2EXSERVER)"."` |
| `connectqe` | `"Connects to the specified server, defaulting to port "STRINGIFY(PORT\_NQSERVER)" |
| `connecttcp` | Connect to a server using the tcp:// prefix |
| `coredump_csqc` |  |
| `coredump_menuqc` |  |
| `coredump_ssqc` |  |
| `crashme` |  |
| `crashme_endgame` |  |
| `crashme_error` |  |
| `cripple` | Block the player's ability to move |
| `cuff` | Slap handcuffs on the player, preventing them from being able to attack |
| `cvar_purgedefaults` | Resets all cvar defaults to back to the engine's default |
| `cvarreset` | Resets the named cvar to its default value |
| `cvarwatch` | Prints a notification when the named cvar is changed |
| `decompile` | Compile or decompile QuakeC |
| `demo_jump_end` | Jump to the next intermission message |
| `demo_jump_mark` | Jump to the next '//demomark' marker |
| `demo_nudge` | Nudge the demo by one frame |
| `demolist` | List the recordings |
| `devmap` | Loads a map in developer mode (sv\_cheats 1), for Quake III compat |
| `dlsize` | For internal use |
| `download` | Get a file from the server |
| `download_map_url` | Redundant - individual maps will probably download faster than the user can open a browser at the given url |
| `dtls_importtrust` |  |
| `dtls_untrustall` |  |
| `easyrecord` | Record all players on the server |
| `edit` |  |
| `errorme` |  |
| `extensionlist_csqc` | List the extensions a mod finds |
| `extensionlist_ssqc` | List the extensions a mod finds |
| `filter` |  |
| `finishdl` |  |
| `+fire` | '+fire 8 7' will fire lg if you have it and fall back on rl if you don't, and just fire your current weapon if neither are held |
| `floodprot` |  |
| `fps_preset` | Apply a preset |
| `fraglogfile` |  |
| `freespace` |  |
| `fs_changegame` | Switch between different manifests (or registered games) |
| `fs_changemod` | Provides the backend functionality of a transient online installer |
| `fs_flush` |  |
| `fs_hash` | Computes a hash of the specified file |
| `fs_restart` |  |
| `fs_showmanifest` |  |
| `ftp` |  |
| `gamealias` | Not built. Set up alternative protocol names that should be considered part of a single game |
| `gamelevelshotsurl` | Not built. Registers a per-game base url to use to form a prefix for where browsers should get their map images from |
| `gamemap` |  |
| `globalservers` |  |
| `hide` |  |
| `hunkprint` |  |
| `identify` | Looks up a player's ip to see if they're using a different name |
| `ignore_id` |  |
| `ignore_team` |  |
| `ignorelist` |  |
| `in_deviceids` |  |
| `in_restart` |  |
| `invnext` |  |
| `invprev` |  |
| `ipdump` |  |
| `ipmerge` |  |
| `join` | Switches away from spectator mode, optionally connecting to a different server |
| `killserver` |  |
| `listconfigs` | Displays a list of every installed config file |
| `listfonts` | Displays a list of every installed font |
| `listip` | Displays a list of ever player the server has penalties for |
| `listmaps` | Displays a list of installed maps |
| `listskins` | Displays a list of every installed or downloaded QuakeWorld player skin |
| `listskyboxes` | Displays a list of available custom skyboxes that can be set with r\_skybox, type or click an entry |
| `loadgame` | Loads an existing saved game |
| `loadloc` |  |
| `localservers` |  |
| `logfile` |  |
| `logplayers` |  |
| `logrcon` |  |
| `loopme` |  |
| `macrolist` | Lists all available $macro expansions |
| `map_restart` | Restarts the server and reloads the map while flushing level cache, for general use and Quake III compat |
| `mapcluster` | Sets this server up as a cluster-server gateway |
| `mapedit` | Loads the named map without any gamecode active |
| `maplist` | Displays a list of installed maps |
| `me` |  |
| `media_add` |  |
| `media_next` |  |
| `media_remove` |  |
| `menu_audio` |  |
| `menu_demo` |  |
| `menu_download` |  |
| `menu_fps` |  |
| `menu_lighting` |  |
| `menu_loadgame` |  |
| `menu_media` |  |
| `menu_mediafiles` |  |
| `menu_multi` |  |
| `menu_network` |  |
| `menu_newmulti` |  |
| `menu_particles` |  |
| `menu_render` |  |
| `menu_servers` |  |
| `menu_slist` |  |
| `menu_spcheats` |  |
| `menu_speakers` |  |
| `menu_teamplay` |  |
| `menu_teamplay_ammo_health` |  |
| `menu_teamplay_armor` |  |
| `menu_teamplay_items` |  |
| `menu_teamplay_locations` |  |
| `menu_teamplay_needs` |  |
| `menu_teamplay_powerups` |  |
| `menu_teamplay_status_location_misc` |  |
| `menu_teamplay_team_fortress` |  |
| `menu_teamplay_weapons` |  |
| `menu_textures` |  |
| `menubind` | x y caption bindcommand |
| `menubox` | x y width height |
| `menucallback` | Explicitly invoke the active script menu's callback function with the given option set |
| `menucheck` | x y caption cvarname bitmask |
| `menuclear` | Pop the currently scripted menu |
| `menucomboi` | x y caption cvarname [caption0] [caption1] |
| `menucombos` | x y caption cvarname [caption0] [value0] [caption1] [value1] |
| `menuedit` | x y caption cvarname |
| `menueditpriv` | x y caption def |
| `menupic` | x y picname |
| `menupop` | Go back in the menu |
| `menuslider` | x y caption cvarname min max |
| `menutext` | x y caption cbcommand |
| `menutextbig` | x y caption cbcommand |
| `mod_batchlist` |  |
| `mod_bspx_injest` | `"Injests supplemental files (like .lits) into a new bspx file |
| `mod_bspx_list` | Lists all lumps (and their sizes) in the specified bsp |
| `mod_bspx_strip` | Strips a named extension lump from a bsp file |
| `mod_buildcubemaps` | Automatically builds cubemaps for each env\_cubemap present in the map |
| `mod_findcubemaps` | Scans the entities of a map to find reflection env\_cubemap sites and determines the nearest one to each surface |
| `mod_memlist` |  |
| `mod_realign` | Reads the named bsp and writes it back out with only alignment changes |
| `mod_showent` | Allows you to quickly search through a map's entities |
| `mod_terrain_convert` | mod\_terrain\_convert [mapname] [texkill] Convert a terrain to the current format |
| `mod_terrain_create` | Terrain |
| `mod_terrain_reload` | Terrain |
| `mod_terrain_save` | Terrain |
| `mod_texturelist` |  |
| `mod_usetexture` |  |
| `modelviewer` | View a model |
| `msg_trigger` |  |
| `music_fforward` |  |
| `music_next` |  |
| `music_rewind` |  |
| `mute` | Mutes the player (no voice or chat), shaming them |
| `mvdcancel` | Record all players on the server |
| `mvdlist` | Record all players on the server |
| `mvdplay` |  |
| `mvdplaynum` |  |
| `mvdrecord` | Record all players on the server |
| `mvdstop` | Record all players on the server |
| `newalias` |  |
| `observe` | Switches to spectator mode, optionally connecting to a different server |
| `openroute` |  |
| `+p` |  |
| `p` |  |
| `+p1` | A held command for one of the players at this screen |
| `+p2` | A held command for one of the players at this screen |
| `+p3` | A held command for one of the players at this screen |
| `+p4` | A held command for one of the players at this screen |
| `pin_add` |  |
| `pin_delete` |  |
| `pin_reload` |  |
| `pin_save` |  |
| `pkg` | Provides a way to install / list / disable / purge packages via the console |
| `playclip` | Play a film |
| `playfilm` | Play a film |
| `playmvd` |  |
| `plug_close` | Plugins |
| `plug_closeall` | Plugins |
| `plug_list` | Plugins |
| `plug_load` | Plugins |
| `poke_csqc` | Allows you to inspect/debug |
| `poke_menuqc` |  |
| `poke_ssqc` |  |
| `precaches` | Displays a list of current server precaches |
| `profile_csqc` | How long the mod's functions take |
| `profile_menuqc` | How long the mod's functions take |
| `profile_ssqc` | Displays how much time has been spent in various QC functions since this command was last used |
| `qterm` | Not built. |
| `qtvdemos` | Watch through QTV |
| `qtvlist` | Watch through QTV |
| `qtvplay` | Watch through QTV |
| `qtvreverse` |  |
| `quickconnect` |  |
| `qwurl` | For compat with ezquake |
| `r_converteffectinfo` | Attempt to convert particle effects made for a certain other engine |
| `r_dumpshaders` | Write out, show or swap shaders |
| `r_editlights_clone` | Duplicate the current light (with a new origin) |
| `r_effect` |  |
| `r_exportalleffects` |  |
| `r_exportbuiltinparticles` |  |
| `r_imageformats` | Prints out a list of the usable hardware pixel formats |
| `r_imagelist` | Prints out a list of the currently-known textures |
| `r_imagelist_wad` | displays the available wad images |
| `r_part` | Particle scripts |
| `r_remapshader` | Write out, show or swap shaders |
| `r_shaderlist` | Prints out a list of the currently-loaded shaders |
| `r_showbatches` |  |
| `r_showshader` | Write out, show or swap shaders |
| `r_trail` |  |
| `rankadd` | Bans, or the server's ranking |
| `rankfind` | Bans, or the server's ranking |
| `ranklist` | Bans, or the server's ranking |
| `rankrconlevel` |  |
| `rankrefresh` |  |
| `rankremove` | Bans, or the server's ranking |
| `ranktopten` | Bans, or the server's ranking |
| `removeip` | Removes an IP Address from the penality list |
| `renameclient` |  |
| `rerecord` | Reconnects to the previous/current server, but starts recording a clean demo |
| `restrict` |  |
| `rmdemo` |  |
| `rmdemonum` |  |
| `+rollleft` |  |
| `+rollright` |  |
| `rotate` |  |
| `route_reload` |  |
| `route_visualise` |  |
| `savegame` | Saves the game to the named location |
| `savegame_legacy` | Saves the game in a format compatible with vanilla Quake |
| `sayone` |  |
| `screenshot_360` | screenshot\_360 &lt;name> [width] [height] Takes an equirectangular screenshot |
| `screenshot_cubemap` | screenshot\_cubemap &lt;name> [size] Takes 6 screenshots forming a single cubemap |
| `screenshot_mega` | screenshot\_mega &lt;name> [width] [height] Takes a screenshot with explicit sizes that are not tied to the size of your monitor, |
| `screenshot_stereo` | screenshot\_stereo &lt;name> [width] [height] Takes a simple stereo screenshot |
| `screenshot_vr` | screenshot\_vr &lt;name> [width] Takes a spherical stereoscopic panorama image, for viewing with VR displays |
| `serverinfoblob` |  |
| `set_calc` | Sets the named cvar to the result of a (complex) expression |
| `set_tp` | Identical to set |
| `seta_calc` | Sets the named cvar to the result of a (complex) expression |
| `setinfoblob` |  |
| `setmaster` |  |
| `setpass` |  |
| `setrenderer` | Change the renderer |
| `showalias` |  |
| `showpic` | showpic &lt;imagename> &lt;placename> &lt;x> &lt;y> &lt;zone> [width] [height] [touchcommand] Displays an image onscreen, that potentially |
| `showpic_removeall` | removes any pictures inserted with the showpic command |
| `+showteamscores` | Show the counts of teams |
| `skel_generateragdoll` |  |
| `skel_info` |  |
| `skipdl` |  |
| `skygroup` | Provides a way to associate a skybox name with a series of maps, so that the requested skybox will override on a per-map basis |
| `skyroomfog` | skyroomfog &lt;density> &lt;red> &lt;green> &lt;blue> &lt;alpha> &lt;depthbias> |
| `snap` |  |
| `snapall` |  |
| `soundcontrol` |  |
| `spdevmap` | Loads a map in single-player developer mode (sv\_cheats 1), for Quake III compat |
| `spiderpig` |  |
| `spmap` | Loads a map in single-player mode, for Quake III compat |
| `sqlkill` | The mod's database connections |
| `sqlkillall` | The mod's database connections |
| `sqlstatus` | The mod's database connections |
| `ssv` |  |
| `ssv_all` |  |
| `stealthmute` | Mutes the player, without telling them, while pretending that their messages are still being broadcast |
| `stt` |  |
| `stuffcmd` |  |
| `sv_addport` |  |
| `sv_democancel` | Record all players on the server |
| `sv_demoeasyrecord` | Record all players on the server |
| `sv_demoinfo` |  |
| `sv_demoinfoadd` |  |
| `sv_demoinforemove` |  |
| `sv_demolist` | Record all players on the server |
| `sv_demonumremove` |  |
| `sv_demorecord` | Record all players on the server |
| `sv_demoremove` |  |
| `sv_demostop` | Record all players on the server |
| `sv_downloadchunksperframe` | Flawed - downloads instead proceed at the client's drate (or rate) setting instead of ignoring it entirely |
| `sv_enableprofile` | Debug setting that is not implemented |
| `sv_gamedir` | Change the gamedir reported to clients, without changing any actual paths on the server |
| `sv_impulse` |  |
| `sv_lightstyle` | Overrides lightstyles from the server's console, mostly for debug use |
| `sv_meminfo` |  |
| `sv_progsname` | Use sv\_progs instead |
| `sv_progtype` | Use sv\_progs instead |
| `sv_settimer` |  |
| `sv_speedcheck` | Obsolete - movetime is instead metered over time, instead of randomly kicking everyone due to dodgy timer hardware on the server |
| `svplay` |  |
| `svrecord` |  |
| `sys_browserredirect` | Navigates the browser to a different url |
| `sys_openfile` | Select a file to open/install/etc |
| `sys_register_file_associations` | Register FTE as the default handler for various file+protocol types, using FreeDesktop standards |
| `sys_select_timeout` | Redundant - server will throttle according to tick rates instead |
| `tcpconnect` | Connect to a server using the tcp:// prefix |
| `tls_provider_test` |  |
| `topten` |  |
| `tp_pickup` |  |
| `tp_point` |  |
| `tp_took` |  |
| `track1` |  |
| `track2` |  |
| `track3` |  |
| `track4` |  |
| `tts` |  |
| `unignore_id` |  |
| `unignore_team` |  |
| `unignoreall` |  |
| `unignoreall_team` |  |
| `unsavegame` | Wipes an existing saved game from disk |
| `version_modelformats` |  |
| `vid_recenter` |  |
| `vid_reload` |  |
| `vid_toggle` | Change between a window and the full screen |
| `watchpoint` | Stop a mod's code at a line, or when a value changes |
| `watchpoint_csqc` | Stop a mod's code at a line, or when a value changes |
| `watchpoint_menuqc` | Stop a mod's code at a line, or when a value changes |
| `watchpoint_ssqc` | Stop a mod's code at a line, or when a value changes |
| `waterfog` | waterfog &lt;density> &lt;red> &lt;green> &lt;blue> &lt;alpha> &lt;depthbias> |
| `weapon` | Configures weapon priorities for the next +attack as an alternative for the impulse command |
| `+wheel` | Quickly select a weapon without needing too many extra keybinds |
| `+wheel2` | Quickly use a powerup without needing too many extra keybinds |
| `windows` |  |
| `worker_status` |  |
| `worker_test` |  |
| `writeip` |  |
| `xr_end` | VR |
| `xr_info` | VR |
| `xr_start` | VR |
| `xr_start_ar` |  |
| `xr_start_inline` |  |
| `xr_start_vr` |  |
| `xr_toggle` | VR |
| `zonegroups` |  |

## Only in QSS

| Command | |
|---|---|
| `_cl_color` | Your colours |
| `cl_voip_codecs` |  |
| `skyroom` | Set the place that the sky shows |

## Only in Ironwail

| Command | |
|---|---|
| `+altmodifier` | The gamepad's buttons do something else while this is held |
| `cycleback` | Step a setting back through a list of values |
| `+gyroaction` | Turn the gyro on or off while held, as `gyro_mode` says |
| `menu_gamepad` | Open that page of the menu |
| `r_showbboxes_filter` | Show boxes only of things of these classes |
| `r_showbboxes_filter_clear` | Show boxes of all things again |
| `scr_autoscale` | Fit the size of the bar, menu and console to the screen |
| `skies` | List the skyboxes |
| `skywind` | Move the skybox like clouds |
| `skywind_load` | Read the skybox's wind from its file |
| `skywind_lookdir` | Set the wind by where you look |
| `skywind_rotate` | Turn the wind |
| `skywind_save` | Keep the skybox's wind in a file |

## Only in DarkPlaces

| Command | |
|---|---|
| `cl_areastats` | prints statistics on entity culling during collision traces |
| `cl_modelindexlist` | list information on all models in the client modelindex |
| `cl_particles_reloadeffects` | reloads effectinfo.txt and maps/levelname\_effectinfo.txt (where levelname is the current map) if parameter is given, loads |
| `cl_soundindexlist` | list all sounds in the client soundindex |
| `commandmode` | input a console command |
| `crypto_hostkey_clear` | clears a cached host key |
| `crypto_hostkeys` | lists the cached host keys |
| `crypto_keygen` | generates and saves a cryptographic key |
| `crypto_keys` | lists the loaded keys |
| `crypto_reload` | reloads cryptographic keys |
| `em_ls` | Lists Files in specified directory defaulting to the current working directory (Emscripten Only) |
| `em_mkdir` | Make a directory in game Filesystem (Emscripten Only) |
| `em_mv` | Rename or Move an item in game Filesystem (Emscripten only) |
| `em_rm` | Remove a file from game Filesystem (Emscripten Only) |
| `em_rmdir` | Remove a directory from game Filesystem (Emscripten Only) |
| `em_save` | Save file changes to browser (Emscripten Only) |
| `em_upload` | Upload file to specified directory defaulting to basedir (Emscripten Only) |
| `em_wss` | Set Websocket URL and Protocol (Emscripten Only) |
| `ent_create` | Creates an entity at the specified coordinate, of the specified classname |
| `ent_remove` | Removes an entity by number, or the entity you're aiming at |
| `ent_remove_all` | Removes all entities of the specified classname |
| `fillallcvarswithrubbish` | fill all cvars with a specified number of characters to provoke buffer overruns |
| `fixtrans` | change alpha-zero pixels in an image file to sensible values, and write out a new TGA (warning |
| `fog_heighttexture` | set global fog parameters (density red green blue alpha mindist maxdist top depth textures/mapname/fogheight.tga) |
| `fs_rescan` | rescans filesystem for new pack archives and any other changes |
| `gl_texturemode` | set texture filtering mode (GL\_NEAREST, GL\_LINEAR, GL\_LINEAR\_MIPMAP\_LINEAR, etc); an additional argument 'force' forces the |
| `gl_vbostats` | prints a list of all buffer objects (vertex data and triangle elements) and total video memory used by them |
| `history` | prints the history of executed commands (history X prints the last X entries, history -c clears the whole history) |
| `in_bindlist` | bindlist: displays bound keys for all bindmaps, or the given bindmap |
| `in_bindmap` | selects active foreground and background (used only if a key is not bound in the foreground) bindmaps for typing |
| `in_releaseall` | releases all currently pressed keys (debug command) |
| `infobar` | display a text in the infobar (usage |
| `iplog_list` | lists names of players whose IP address begins with the supplied text (example |
| `loadconfig` | reset everything and reload configs |
| `locs_add` | add a point or box location (usage |
| `locs_clear` | remove all loc points/boxes |
| `locs_reload` | reload .loc file for this map |
| `locs_removenearest` | remove the nearest point or box (note |
| `locs_save` | save .loc file for this map containing currently defined points and boxes |
| `memlist` | prints memory pool information (or if used as memlist 5 lists individual allocations of 5K or larger, 0 lists all allocations) |
| `memstats` | prints memory system statistics |
| `menu_options_colorcontrol` | open the color control menu |
| `menu_options_effects` | open the effects options menu |
| `menu_options_graphics` | open the graphics options menu |
| `menu_reset` | open the reset to defaults menu |
| `menu_transfusion_episode` | open the transfusion episode select menu |
| `menu_transfusion_skill` | open the transfusion skill select menu |
| `mod_generatelightmaps` | rebuilds lighting on current worldmodel |
| `modeldecompile` | exports a model in several formats for editing purposes |
| `modellist` | prints a list of loaded models |
| `modelprecache` | load a model |
| `net_refresh` | query dp master servers and refresh all server information |
| `net_slist` | query dp master servers and print all server information |
| `net_slistqw` | query qw master servers and print all server information |
| `pausedemo` | pause demo playback (can also safely pause demo recording if using QUAKE, QUAKEDP or NEHAHRAMOVIE protocol, useful for making |
| `pausesound` | temporary silence |
| `playermodel` | change your player model |
| `playerskin` | change your player skin number |
| `pmodel` | (Nehahra-only) change your player model choice |
| `pqrcon` | sends a command to a proquake server console (if your rcon\_password matches the server's rcon\_password), or to the address |
| `prvm_breakpoint` | marks a statement or function as breakpoint (when this is executed, a stack trace is printed); to actually halt and |
| `prvm_callprofile` | prints execution statistics about the most time consuming QuakeC calls from the engine in the selected VM (server, client, menu) |
| `prvm_childprofile` | prints execution statistics about the most used QuakeC functions in the selected VM (server, client, menu), sorted by time |
| `prvm_edict` | print all data about an entity number in the selected VM (server, client, menu) |
| `prvm_edictcount` | prints number of active entities in the selected VM (server, client, menu) |
| `prvm_edictget` | retrieves the value of a specified property of a specified entity in the selected VM (server, client menu) into a cvar or to |
| `prvm_edicts` | prints all data about all entities in the selected VM (server, client, menu) |
| `prvm_edictset` | changes value of a specified property of a specified entity in the selected VM (server, client, menu) |
| `prvm_edictwatchpoint` | marks an entity field as watchpoint (when this is executed, a stack trace is printed); to actually halt and investigate state, |
| `prvm_fields` | prints usage statistics on properties (how many entities have non-zero values) in the selected VM (server, client, menu) |
| `prvm_global` | prints value of a specified global variable in the selected VM (server, client, menu) |
| `prvm_globalget` | retrieves the value of a specified global variable in the selected VM (server, client menu) into a cvar or to the console |
| `prvm_globals` | prints all global variables in the selected VM (server, client, menu) |
| `prvm_globalset` | sets value of a specified global variable in the selected VM (server, client, menu) |
| `prvm_globalwatchpoint` | marks a global as watchpoint (when this is executed, a stack trace is printed); to actually halt and investigate state, |
| `prvm_printfunction` | prints a disassembly (QuakeC instructions) of the specified function in the selected VM (server, client, menu) |
| `prvm_profile` | prints execution statistics about the most used QuakeC functions in the selected VM (server, client, menu) |
| `r_editlights_clear` | removes all world lights (let there be darkness!) |
| `r_editlights_help` | prints documentation on console commands and variables in rtlight editing system |
| `r_editlights_importlightentitiesfrommap` | load lights from .ent file or map entities (ignoring .rtlights or .lights file) |
| `r_editlights_importlightsfile` | load lights from .lights file (ignoring .rtlights or .ent files and map entities) |
| `r_glsl_dumpshader` | dumps the engine internal default.glsl shader into glsl/default.glsl |
| `r_glsl_restart` | unloads GLSL shaders, they will then be reloaded as needed |
| `r_listmaptextures` | list all textures used by the current map |
| `r_replacemaptexture` | override a map texture for testing purposes |
| `r_restart` | restarts renderer |
| `r_texturestats` | print information about all loaded textures and some statistics |
| `rate` | change your network connection speed |
| `rate_burstsize` | change your network connection speed |
| `snd_unloadallsounds` | unload all sound files |
| `srcon` | sends a command to the server console (if your rcon\_password matches the server's rcon\_password), or to the address specified |
| `stopvideo` | stop playing a .dpv video file |
| `sv_areastats` | prints statistics on entity culling during collision traces |
| `unset` | delete a cvar (does not work for static ones like \_cl\_name, or read-only ones) |

## Only in bqtools

| Command | |
|---|---|
| `basedir` | Where the games' files are |
| `bottomcolor` | The colour of your trousers |
| `+crouch` | Crouch, in Hexen II |
| `invdrop` | Drop the chosen artifact, in Hexen II |
| `invoff` | Put the artifacts away, in Hexen II |
| `leave` | Give up a place at this screen |
| `live` | Go on with changed QuakeC or a changed map in the game under way |
| `menu_back` | Go back in the menu |
| `menu_host` | Open that page of the menu |
| `menu_host_levels` | Open that page of the menu |
| `menu_join` | Open that page of the menu |
| `menu_newgame` | Open that page of the menu |
| `menu_search` | Open that page of the menu |
| `menu_skill` | Open that page of the menu |
| `newgame` | Start a new game |
| `password` | The password to join |
| `play_horde` | Play the rerelease's Horde |
| `playalong` | Take a second player in at this screen |
| `playerclass` | Your class, in Hexen II |
| `rcon_password` | The password for commands from afar |
| `rescan` | Look for new files |
| `resetdefaults` | Put all settings and keys back |
| `skin` | Your skin |
| `spectator_password` | Server. The password to watch |
| `team` | Your team |
| `topcolor` | The colour of your shirt |
| `userinfo` | All your details that others see |

## FTEQW's plugins

| Command | Plugin | |
|---|---|---|
| `cef` | cef | Open a web page! |
| `exportiqm` | models |  |
| `namemaker` | namemaker | Provides a simple way to select from quake's glyphs |
| `qi` | qi | Select or install maps or mods from Quaddicted's database |
| `quaddicted` | qi | Select or install maps or mods from Quaddicted's database |
| `ui_restart` | quake3 | Reload the Q3-based User Interface module |
| `winamp_channelpanning` | winamp |  |
| `winamp_fastforward5seconds` | winamp |  |
| `winamp_gotoplaylistposition` | winamp |  |
| `winamp_jumpto` | winamp |  |
| `winamp_play` | winamp |  |
| `winamp_playlistlength` | winamp |  |
| `winamp_playlistposition` | winamp |  |
| `winamp_repeat` | winamp |  |
| `winamp_restart` | winamp |  |
| `winamp_rewind5seconds` | winamp |  |
| `winamp_shuffle` | winamp |  |
| `winamp_songinfo` | winamp |  |
| `winamp_timeleft` | winamp |  |
| `winamp_version` | winamp |  |
| `winamp_volume` | winamp |  |
| `winamp_volumedown` | winamp |  |
| `winamp_volumeup` | winamp |  |
| `startx` | xsv |  |
