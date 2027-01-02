[All pages](../README.md) / Modding

# Draw a status line of your own

How to write a second program for a mod, `csprogs.dat`, which draws on the player's screen. It begins with one word in a corner, and ends with a line that shows health, armour and ammunition, and a script that tests it.

A mod's `progs.dat` has the rules of the game, and runs where the game runs, which may be a server. `csprogs.dat` runs at each player. It can't change the game, but it can ask about it and draw. Both are in QuakeC.

You need [the tools and the game](../install.md), and [the repository](../building.md), but no Quake. The commands begin with `./`, as if the programs were in the folder that you're in, which is the root of the repository. [Get the programs](../install.md#start-the-game-with-a-command) says what to write if they aren't. This makes the folder `horde`, [a whole game](../../examples/horde/README.md) to draw over:

```bash
sh examples/horde/make.sh
```

## 1. One word

Write this into a file `bar.qc`:

```c
void(vector corner, string text, vector size, vector colour, float alpha, float flag) drawstring = #326;

void(vector page, float shows_scores) CSQC_DrawHud =
{
	drawstring('8 8', "Hello", '16 16', '1 1 1', 1, 0);
};
```

The first line says that the engine has a function with the number 326, and what it takes. We call it `drawstring`. The engine calls `CSQC_DrawHud` for every picture, once it has drawn the level. Our word begins 8 units from the left and 8 from the top, in letters of 16 by 16. It's white, as its red, green and blue are all 1, and the next 1 hides what's behind it.

Compile it to where the engine looks, beside the game's `progs.dat`. It takes the place of horde's own, which shows the waves, until you run `make.sh` again:

```bash
./bqcc bar.qc -o horde/csprogs.dat
```

## 2. Look at it

```bash
./bqplay horde/maps/start.bsp
```

The word is in the upper left corner, and horde's status bar is gone: a program with `CSQC_DrawHud` draws that itself.

[bqagent](../reference/bqagent.md) shows it without a window. Start it, and type `drawn`, and then `picture hello.png`:

```bash
./bqagent horde/maps/start.bsp
```

```text
> drawn
tick 0, start: health 100, armour 0, Shotgun 50, at 400 -760 29, facing 90
drawn
  "Hello" at 8 8
> picture hello.png
tick 0, start: health 100, armour 0, Shotgun 50, at 400 -760 29, facing 90
hello.png: 800 by 600, 18 of 100 bright
```

`drawn` lists the text with its place, and `hello.png` is what the player sees.

## 3. A number

`getstatf` asks for a number that the engine knows about the player. Change `bar.qc` to this, and compile it again:

```c
string(float number) ftos = #26;
string(string first, ...) strcat = #115;
void(vector corner, string text, vector size, vector colour, float alpha, float flag) drawstring = #326;
float(float number) getstatf = #331;

const float STAT_HEALTH = 0;

void(vector page, float shows_scores) CSQC_DrawHud =
{
	drawstring([16, page_y - 24], strcat("Health ", ftos(getstatf(STAT_HEALTH))), '16 16', '1 1 1', 1, 0);
};
```

`ftos` makes text of a number, and `strcat` puts texts together. `page` is how large the picture is, in units, so `page_y - 24` is near the bottom in every window. Now `drawn` says:

```text
drawn
  "Health 100" at 16 576
```

These are some of the numbers to ask for:

| | |
|---|---|
| 0 | Health |
| 3 | Ammunition of the weapon in hand |
| 4 | Armour |
| 6, 7, 8, 9 | Shells, nails, rockets and cells |
| 11, 12 | Secrets and monsters in the level |
| 13, 14 | Secrets found, and monsters killed |

## 4. The whole line

[examples/bar/bar.qc](../../examples/bar/bar.qc) has all three numbers on a dark ground, and health in red if there's little left. Copy it over yours, and compile that:

```bash
cp examples/bar/bar.qc bar.qc
```

```bash
./bqcc bar.qc -o horde/csprogs.dat
```

This is new in it:

- **`drawfill`** draws a box of one colour. It comes first, as what's drawn later lies over what's there. Its last number is 0.5, so half of the level shows through.
- **`show`** is a function of its own, which writes a name with its number. So the size of the letters is said once.
- **`colour`** is white, and red if `health < LOW`.
- **`#pragma PROGS_DAT`** names the file that comes of it, for those who compile it without `-o`.

## 5. Change it while you play

```bash
./bqplay horde/maps/start.bsp --live bar.qc
```

Change `'0 0 0', 0.5` to `'0.4 0.2 0', 0.5` in your editor and save. The ground of the line turns brown, and the game goes on. A mistake shows in a corner with its line, until it's gone. [Change a game while it runs](live.md) has more about it. When you're done, compile the program again, as this writes no file.

## 6. Test it

A script for bqagent can read what the program draws. This one is [examples/bar/bar.txt](../../examples/bar/bar.txt):

```text
// Tests the status line in the game of horde, for bqagent, which stops at the first line that isn't so.
expect drawn Health 100
expect drawn Armour 0

// A shot takes a shell.
expect drawn Ammo 50
wait 72 +attack until drawn Ammo 49

// This sets the health, as it does in the console. The program hears of it with the next tick.
do give h 20
wait 72 until drawn Health 20
```

`expect` checks that the text is there now. `wait` has the game go on until it is, but for no more than 72 ticks, which is a second. Run it:

```bash
./bqagent horde/maps/start.bsp --script examples/bar/bar.txt
```

It ends like this, with exit status 0:

```text
> do give h 20
tick 1, start: health 20, armour 0, Shotgun 49, at 400 -760 29, facing 90, moving at 11
> wait 72 until drawn Health 20
tick 2, start: health 20, armour 0, Shotgun 49, at 400 -760 29, facing 90, moving at 22
  2: hurt by 80
ok: "Health 20" is drawn
```

Now make a mistake, such as `STAT_ARMOUR` in place of `STAT_AMMO` in the last `show` of `bar.qc`, and compile it. The same script ends with exit status 4, and says what's wrong:

```text
bqagent: examples/bar/bar.txt:6: wanted "Ammo 50" to be drawn, but what's drawn is "Health 100", "Armour 0", "Ammo 0"
```

So [GitHub can test it](testing-on-github.md) each time you push.

## 7. In your own mod

`csprogs.dat` goes beside your mod's `progs.dat`, and into the same PAK when you [hand it out](first-mod.md#5-hand-it-out).

It also works alone, as a mod that changes nothing but the status bar. If your Quake is in `~/quake`, with `id1` in it:

```bash
mkdir ~/quake/bar
```

```bash
./bqcc bar.qc -o ~/quake/bar/csprogs.dat
```

```bash
./bqplay -basedir ~/quake -game bar +map start
```

Other engines run such programs too. `./bqcc --engines bar.qc` says which ones have all that yours calls:

```text
FTEQW       has all that this mod calls
QSS         doesn't load this: it doesn't know the program's number, 18192
Ironwail    doesn't load this: it doesn't know the program's number, 18192
DarkPlaces  has all that this mod calls
bqtools     has all that this mod calls
```

The number comes from what a program defines first. With Quake's own definitions before yours, all five load it: that's the file `defs.qc` of [id's code](first-mod.md#3-game-code), as in `./bqcc --engines defs.qc bar.qc`. bqcc knows this from the engines' code. We only ran the line in our own.

## Go on

- [qcclient](../../pkg/qcclient/README.md#what-works) lists what such a program can have, ask, draw and hear of. With `CSQC_UpdateView` it draws all of the picture, the level included.
- [Echo](../../examples/echo/README.md) is a whole game in a `csprogs.dat`, with a font, sounds and a menu of its own.
- [What a csprogs.dat draws](../reference/bqagent.md#what-a-csprogsdat-draws) has the rules for `drawn` and for pictures.
