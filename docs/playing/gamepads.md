[All pages](../README.md) / Playing

# Gamepads

Plug one in and play. The menu changes its buttons like keys. [gamepad](../../pkg/gamepad/README.md#the-buttons) has all their names.

## The buttons

| Button | What it does |
|---|---|
| Left stick, right stick | Walk, and look around |
| `GP_RTRIGGER` | Fire |
| `GP_LTRIGGER`, `GP_A` | Jump, or swim up |
| `GP_B` | Swim down |
| `GP_RSHOULDER` | The next weapon |
| `GP_LSHOULDER` | The wheel of weapons while it's down. A tap takes the weapon before |
| `GP_DPAD_UP`, `_RIGHT`, `_DOWN`, `_LEFT` | The rocket launcher, the lightning gun, the super nailgun and the double-barrelled shotgun |
| `GP_LTHUMB` | Walk instead of running while it's down |
| `GP_RTHUMB` | Look straight ahead |
| `GP_VIEW` | Show the monsters, the secrets and the time |
| `GP_MENU` | Open the menu. This one can't be changed |

In the menu, `GP_A` is Enter, `GP_B` goes back, and `GP_X` takes the keys from a line.

## The wheel of weapons

It shows what you have in a ring. Point at a weapon with the right stick and let go. The game goes on meanwhile. It works with the mouse too, once a key has it: `bind MOUSE3 +weaponwheel`. A mod says what's on its wheel in `wwheel.txt`, as the 2021 re-release does. Hexen II has no wheel.

## Settings

| Setting | Default | |
|---|---|---|
| `joy_sensitivity_yaw`, `joy_sensitivity_pitch` | 240, 130 | How fast a stick turns you at the most, in degrees a second |
| `joy_deadzone_look`, `joy_deadzone_move` | 0.175 | How far a stick moves before it counts, from 0 to 1 |
| `joy_exponent`, `joy_exponent_move` | 2 | How slow the stick is near its middle, to look and to walk. At 1 it's even all the way |
| `joy_invert` | 0 | 1 turns up and down round |
| `joy_swapmovelook` | 0 | 1 swaps the two sticks |
| `joy_rumble` | 0.5 | How strongly the gamepad shakes, from 0 to 1. It only does if you used it last |

Several players can [share a screen](hosting.md#several-at-one-screen), each with a gamepad. On Linux, a gamepad is read from `/dev/input`, if [the system lets you](../../pkg/gamepad/README.md).

We tried this with one PlayStation 5 controller: over Bluetooth on a Mac, where it also shook, and by cable and Bluetooth on Windows. Nobody has tried another gamepad, or one on Linux.
