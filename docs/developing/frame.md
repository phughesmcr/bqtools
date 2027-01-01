[All pages](../README.md) / Developing

# How a frame goes through the packages

What happens between a key and the picture that shows it, on one machine and over a network. With this you can find the file for whatever you'd like to change.

## Who knows what

Each of these only calls those below it, but for `play`, which has `netserver` let guests into a player's own game, through [lobby](../../pkg/lobby/README.md):

```text
bqplay   bqagent   bqweb             bqserver           the apps: a window, lines of text, a page, a server
        play                             serve            a player at this machine, players at others
                    engine                                files, and the way from level to level
                   qcserver                               the rules of Quake
                     qcvm                                 the game's program
```

Nothing below `play` and `netserver` knows of a screen, a key or a network. A game says what happened in a list of [events](../../pkg/seen/event.blood), and a host takes them. Those are in [seen](../../pkg/seen/README.md), a package of values alone: what a player sees, hears and does. What shows a game, and [netclient](../../pkg/netclient/README.md), which hears of one on another machine, use the same values.

## On a player's machine

[window.blood](../../apps/bqplay/window.blood) has the loop. Each turn of it does this:

1. **Keys and the mouse** go into the [Session](../../pkg/play/session/session.blood) of `play`. A key becomes a command by its binding, as `+attack`, and the mouse turns the view at once.
2. **The game's frames that are due** run in `Session.advance`, 72 in a second, whatever the display does. For each, the session sets what the player does, and calls `Game.frame` of `engine`, which calls [`Server.frame`](#in-the-game).
3. **What came of it** becomes a [`Snapshot`](../../pkg/seen/snapshot.blood): where everything is, how the player is, and the events. `Camera.show` gives it to the [stage](../../pkg/scene/stage/stage.blood), which draws, to the [ears](../../pkg/hearing/ears.blood), which hear, and to the [client](../../pkg/play/client/client.blood), which has the messages and the bar.
4. **Sound** for the next moments is mixed by `Session.listen` with [sound](../../pkg/sound/README.md), and goes into the ring of [speaker](../../pkg/speaker/README.md). The system empties that on a thread of its own.
5. **A picture** is drawn once the display can take one, which has nothing to do with the game's frames. The stage puts each thing where it is between the last two snapshots. [render](../../pkg/render/README.md) then draws that itself, or lists it for the graphics card, by way of [drawcalls](../../pkg/drawcalls/README.md) and [metal](../../pkg/metal/README.md) on a Mac, or [glcommon](../../pkg/glcommon/README.md) and [gles](../../pkg/gles/README.md) on Linux.
6. **It waits** for a key, for the display, or until the next frame is due.

Long work never stops this loop: a task of its own loads the next level, and another [compiles code that changes](../../pkg/live/README.md).

## In the game

[frame.blood](../../pkg/qcserver/game/frame.blood) is the heartbeat of `qcserver`, for every host:

1. The players' buttons go into their fields, such as `button0`.
2. The program's `StartFrame` runs.
3. Each entity has its turn, in the order of their numbers. A player runs `PlayerPreThink`, moves, and runs `PlayerPostThink`. Anything else [moves](../../pkg/qcserver/physics/turn.blood) as its `movetype` says, touches what it meets, and runs its `think` if `nextthink` has come.
4. The clock goes on.
5. Console commands that the program gave run. One that asks for another level leaves a request, and the host goes there when it likes.

A fault in one entity's code goes into a list, and the others have their turns all the same.

A function of the program runs in [`Vm.resume`](../../pkg/qcvm/machine/run.blood). When it calls a builtin, `resume` returns which one, `Server.builtin` or `Vm.builtin` does it, and `resume` goes on. The virtual machine calls nobody.

## On a server

[hosting.blood](../../apps/bqserver/serve/hosting.blood) has the loop of `bqserver`:

1. It waits for packets, but not past the next frame. While nobody plays, the game stands still.
2. `Host.receive` of [net](../../pkg/net/README.md) takes each packet apart: who sent it, and whether it's new and whole. How that works is up to [nq](../../pkg/nq/README.md) for Quake's own protocol and to [qw](../../pkg/qw/README.md) for QuakeWorld's.
3. `Service.hear` of [netserver](../../pkg/netserver/README.md) does what the players ask for. The steps of a QuakeWorld player run right here, by the rules of [movement](../../pkg/movement/README.md).
4. `Game.frame` runs, as above.
5. `Service.tell` writes to each player what they may see and hear, in the [protocol](../../pkg/protocol/README.md) that they speak.
6. The packets go out.

## At the other end

A player who has joined a server runs none of the game's rules, at most a mod's program for the player's own screen. A listener of [netclient](../../pkg/netclient/README.md#from-a-message-to-a-snapshot) turns the messages into snapshots, a queue holds each until it's due, and from there on all is as with a game on the same machine. On a QuakeWorld server, the player's own steps are worked out here as well, so nobody waits for them.

A recording takes the same way.

## From a file to the program

```text
.qc ──▶ quakec ──▶ qcc ──▶ progs.dat ──▶ progs ──▶ qcvm
.blood ──▶ b2qc ──▲
.map ──▶ mapfile ──▶ mapc ──▶ .bsp ──▶ vis, light ──▶ bsp ──▶ qcserver, render
```

[The tour](tour.md) goes through the files themselves.
