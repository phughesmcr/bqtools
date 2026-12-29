# Shots

Scenes of games, each played by a script, for [the trailer](../README.md). A [shot](shot.blood) is a text of a few lines: which level, what the player does at which second, and where the camera is. [shots](shots) has them all.

```text
game quake
level e1m3
first skill 2
before 4
lasts 5
best 2.5
-1   say give 7; give r 50; impulse 7
-0.5 hunt ogre
0    down MOUSE1
0    cut eyes
3    cut 100 -40 60  300 -40 50  70
5    to 120 -20 60  300 -40 50  70
```

A number at the start of a line is a second of the shot. Below 0 that's before the shot begins, and `before` says how long the game goes on for by then.

| What happens | |
|---|---|
| `say LINE` | Types a line at the console |
| `down KEY`, `up KEY` | Holds a key, and lets it go |
| `walk X Y X Y ...` | Walks from place to place, whichever way the eyes look. `walk` stops |
| `pace 0.5` | Walks half as fast as running is |
| `hunt ogre` | Looks at the nearest monster that can be seen, and whose model has `ogre` in its name. Any will do without a name |
| `face X Y Z`, `ahead` | Looks at a place, or the way that the feet go |
| `turn 12` | How quickly the eyes turn. 4 is calm |
| `ride` | Has the player go where the camera is, so that doors open for it |
| `cut`, `to` | Where the camera is, what it looks at, and the field of view if it isn't 90. The camera glides `to` a stop, and jumps where it `cut`s. `cut eyes` shows what the player sees |

Up to four play in one window after `first cl_splitscreen 3`, and `p2` to `p4` say who something is for: `0 p2 hunt ogre`, or `0 say p2 +attack`.

`first` lines are for what has to be set before the level starts, such as `skill` or `playerclass`. What the player gets, and where they stand, is said just before the shot: `-0.9 say give 7; give r 100; impulse 7`. A game only tells the player of the monsters that could be seen from where they are, so a camera that goes off on its own needs `ride`, or a player who stays near.

The game goes on in steps of 1/72 of a second, however many pictures there are, so a shot comes out the same each time.

## Film one

```text
let s = shots.Set.open(shots.Shot.read("trailer/shots/shots/e1m1.shot")?, games, saves, 1920, 1080)?
s.expose(time, 1.0, mut light)?     // adds the light of a moment, for as many moments as a picture has
s.listen(mut piece)                 // what's heard meanwhile
```

Several can be open at once, each in its own size.

## Try one out

The games aren't here. Make a folder with a link to each that a shot asks for: `quake` for the folder with `id1` in it, `rerelease`, `librequake`, `hexen2`, `quake2` and `halflife`. As with [the film](../README.md#make-it), `"trailer/*"` has to be in `members` for now. Then, from the root of the repository:

```bash
blood build shoot.main
./shoot stills GAMES SAVES trailer/shots/shots/e1m1.shot OUT 1080 0 2.5
./shoot tell GAMES SAVES trailer/shots/shots/e1m1.shot 0 2.5
./shoot video GAMES SAVES trailer/shots/shots/e1m1.shot 720 | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 60 -i - e1m1.mp4
./shoot sound GAMES SAVES trailer/shots/shots/e1m1.shot e1m1.wav
```

`stills` writes a `.ppm` picture for each second, and `tell` says where the player and the monsters are then.
