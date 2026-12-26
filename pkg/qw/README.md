# qw

What a QuakeWorld server and its players tell each other, and a player's side of the connection. [serve](../serve/README.md) has the server's.

QuakeWorld is id's Quake for deathmatch over the internet. It has a protocol of its own: a server says only what changed since a packet that surely arrived, and a player's machine moves its player at once, without waiting for an answer.

```rust
let guest = qw.Guest.new(server, port, info)
loop {
    while socket.receive(mut packet) is .Some(from) { guest.receive(now, from, packet.view_of()) }
    for news in move guest.take_news() {
        match news {
            .Level(level) => guest.ready(qw.level_checksum(load(level)))
            .Heard { acknowledged, heard } => game.hear(acknowledged, heard)
            .Command { line } => game.hear_command(line)
            .Over(ending) => return ending
            _ => {}
        }
    }
    if guest.tick(now, step) is .Some(number) {
        provide { Level(level) } { guess.take(number, step, rules) }
    }
    for bytes in guest.take_packets() { socket.send(guest.server, bytes) }
}
```

It has `caps: []`: packets go in and come out as bytes, and the time is a number. The socket is that of [net](../net/README.md), and the rules by which a player moves are those of [movement](../movement/README.md).

- **`Guest` gets the player in**, through all that a server wants before a level starts, and on to the next level.
- **`Heard` is what a packet said.** The values are those of [protocol](../protocol/README.md) where Quake has the same, so a game can show both alike. The things in sight are always whole, whatever the packet left out.
- **`Prediction` is where the player is by now.** `take` moves the body with each step. `settle` compares with what the server said about an earlier one, takes the later steps again, and returns how far off the guess was.
- **`Question` and `Answer` are for a list of servers.** Ask a master for `Servers`, and each of them for its `Status`. The package knows no master's name. Whoever has a list asks each server slowly, and only when the player wants to see it.
- **`Order` is a command from whoever runs the server**, `rcon`, with a seal that only somebody with the password can make. `order_packet` writes one.
- **`Listener` reads recordings too.** `Arrival.from_recording` takes a packet of a player's `.qwd` apart. `Listener.for_whole_game` is for an `.mvd`, in which a server recorded all players at once. [demo](../demo/README.md) reads the files.

## Programs for players

Some games have a program for the server and another for each player's machine, `csprogs.dat`, and the two talk. That's FTEQW's idea, and this has its messages:

- `program_in` says which program a server counts on, by its size and checksum. `fetch_program` asks for the file. Look at it with `is_in` before it runs, as anything can come over the wire.
- `Descriptions` are what the server's things say about themselves, `ForProgram` is a message of any kind, and `FloatStat` and `TextStat` are numbers and texts that the program chose.
- `plead` asks the server's program for something.

The server says all that only after the command `enablecsqc`. Nothing here runs a program: that's for [qcclient](../qcclient/README.md). A caller that has no use for one sets `takes_programs` to false.

## A server is a stranger

Anybody can run a server, and what it says can be made to do harm:

- **No bytes trap, loop or take much memory.** A length never comes from the bytes, things in sight are 2,048 at most and players 256, and an unknown message ends the game with an `Error`. A line of commands has at most 2,048 letters.
- **A server's commands don't run here.** `Guest` knows the few that are about the connection. All others come out as `News.Command`, and are text. Whoever runs them must let them do no more than a game's own program may: no binding of keys, no changes to settings that are saved.
- **Only packets from the server's address count**, and only with a number higher than the last one.
- **A file is asked for only if the player's side wants it, and only one at a time.** `may_download` says yes to levels, models, sounds and pictures in their own folders. Names with `..`, a leading dot, a colon or a backslash are refused, and so are programs, configs and the names that Windows has for devices. A file ends at 256 MiB, and a skin at 128 KiB. Put it where nothing is overwritten.

It hides nothing: whoever is between a player and the server can read and change everything, as in QuakeWorld.

## How it was checked

We joined FTEQW's dedicated server, on the same machine and with id's own `qwprogs.dat`. Players got in, talked, picked things up, died, followed to other levels, were kicked and left, alone and in twos. A level of 907,384 bytes came over whole, with the right checksum.

How well do we guess where the player is? One ran and jumped about for 40 seconds on dm4. Of 2,207 answers, 1,547 agreed with the guess, and none was off by 0.3 units or more. The rest comes from FTEQW, which rounds the player's place to an eighth of a unit before each step. Without that (`pm_noround 1`), 1 of 1,653 answers on dm3 was off. FTEQW's server has `sv_nqplayerphysics` set to `auto`, which moves players by Quake's rules if the game is id's own. It must be 0 for guesses to be right, and the server says so. mvdsv 1.20-dev moves players as we do: in 36 seconds of the same on dm4, 4 of 2,600 answers were off, and with 100 ms of delay and 2% lost each way 18 of 2,200.

FTEQW's server with `sv_csqcdebug 1` also gave us a program, which heard its messages and was heard. For that we had to tell our side that the lengths are there.

With the additions below, we joined a level that has 452 models, with 256 things in sight and numbers up to 1,209, and one with places as floats.
Recordings from real servers read to their ends: 13 whole games of up to 20 minutes, with 4.2 million messages. They are the examples of two programs on GitHub, [mvdparser](https://github.com/vikpe/mvdparser) and [quakeworld_records_mvdparser](https://github.com/miltonizer/quakeworld_records_mvdparser). So do two that we made with FTEQW. The longest, with 878,000 messages, takes 0.1 seconds.

The tests have a server of their own, and lose, repeat and mix up packets on the way. A fuzzer has tried 149,000 damaged messages, 225,000 answers and 1,490 whole games with a hostile server.

## Differences

- **A player's place isn't rounded before a step**, as with id's server. FTEQW rounds it, which nobody sees: see above.
- **Files come in chunks, with up to 256 under way.** FTEQW and mvdsv can do that, and we tried both. QuakeWorld gives one piece for each round trip. A level of 1.3 megabytes from FTEQW's server took 97 seconds that way with 50 ms of delay, and now takes 3, joining included. With 200 ms and 5% loss it's 7. FTEQW gives half a megabyte a second at most. Our side asks for fewer at once when more than one in eleven gets lost, and FTEQW's own when any do.
- **A download doesn't hold up the next level.** QuakeWorld waits until the old level's file is there, and only then goes on.
- **`skins` starts the game only once the level is loaded.** A server that says it earlier could put a player into a level that they don't see yet.
- **It asks for few additions.** FTEQW and mvdsv have some forty, and use only those that a player's machine asks for. `WANTED` has the ones that make a level larger or a place finer: more models, sounds and things, floats, and see-through things of any size. It also has files in chunks, [programs for players](#programs-for-players), and what Hexen II's things and players have besides. A guest asks for that last one only with `has_hexen`, and then for a message of our own too, with [what happens there](../serve/README.md#hexen-ii). The others stay out:
  - FTEQW's other way to send what's in sight. A recording with that doesn't open.
  - Voices and tints, which are read and dropped.
- **What a thing says about itself always comes with its length.** FTEQW leaves that out at first. Then only the program itself knows where the next message starts, so one that reads a byte too few breaks the connection. A server that does so can't be understood without its program, and our side joins it as if there was none. That's so for all of FTEQW's servers: `sv_csqcdebug 1` adds the lengths, but no rule says so, and things describe themselves there only to those who read its other way to send what's in sight.
- **Nothing is sent to a server but moves and commands.** QuakeWorld could also upload a picture of the player's screen.

| File | |
|---|---|
| [guest.blood](guest.blood), [news.blood](news.blood) | A player's side, from the first question to the last packet, and what it has to say |
| [prediction.blood](prediction.blood) | Where the player is before the server says so |
| [channel.blood](channel.blood) | Packets with numbers, and what must arrive |
| [level_start.blood](level_start.blood) | Puts together the names of a level's files, for a player who joins and for a recording |
| [listener.blood](listener.blood) | Makes whole values of what a server says |
| [sights.blood](sights.blood) | The things in sight, from what changed |
| [message.blood](message.blood) | What a server says |
| [request.blood](request.blood) | What a player's machine says |
| [question.blood](question.blood) | What's said outside of a connection |
| [order.blood](order.blood) | Commands for a server from whoever runs it |
| [info.blood](info.blood) | Which colours a player says they wear |
| [download.blood](download.blood) | Files from a server, and which ones to ask for |
| [chunks.blood](chunks.blood) | A file in many chunks at once, and how many to ask for |
| [programs.blood](programs.blood) | What the two halves of a game's program say to each other |
| [extras.blood](extras.blood) | What today's servers add to the messages |
| [reader.blood](reader.blood), [writer.blood](writer.blood) | From bytes, and to bytes |
| [codes.blood](codes.blood) | The byte that each message starts with |
| [checksum.blood](checksum.blood) | The sums that a server checks |
