# serve

A game for players on other machines. It stands between [qcserver](../qcserver/README.md), which plays the game, and [net](../net/README.md), which carries bytes: it lets players in, does what they ask for, and tells each of them what they see.

```rust
let service = serve.Service.new(move host, protocol.RMQ, game.server, "e1m1", translation)?
loop {
    while socket.receive(mut packet) is .Some(from) { service.host.receive(now, from, packet.view_of()) }
    service.hear(mut game.server, now)
    let _ = game.frame(1.0 / 72.0)?
    service.tell(game.server, game.server.take_events(), now)
    for letter in service.host.take_letters() { socket.send(letter.to, letter.bytes) }
}
```

[bqserver](../../apps/bqserver/README.md#a-server-to-play-on) is a server of this kind, and its [hosting.blood](../../apps/bqserver/serve/hosting.blood) has the whole loop, with changes of level.

- **QuakeSpasm 0.97.0 and FTEQW have joined it**, in protocol 999, also both in one game. They walked, shot, talked and changed levels.
- **It speaks protocols 15, 666 and 999.** A server picks one for everyone. QuakeSpasm has joined in each. In 15, id's own, what has a number too large for it stays unseen.
- **Each player only hears of what may be in sight**, from `Server.view`, and only what differs from how it was at first.
- **What has to arrive does.** Names, prints and explosions that a program marks so go in `send`, and where things are now in `send_loose`.

Whoever runs the game can also play in it, as a player who joins with `qcserver.Server.join` before the service opens. The list of players has them too, and `has_seat` tells who is on another machine. That's how [play](../play/README.md) does it.

## Recording a game

A `Recorder` writes down what one player sees, as this server would say it to a `QuakeSpasm`. It takes a `View`, events and scores, so a client can record a game that runs on another machine too, and begin in the middle of a level:

```rust
let recorder = serve.Recorder.new(game.server, player, view, scores, translation)?
for messages in recorder.tell(view, events, scores) { demo.push_frame(mut file, demo.Frame { angles, messages }) }
```

## Players are strangers

- They can steer themselves, say who they are, talk, leave, and ask for `ping` and `status`. Everything else goes to the program, if it wants to know, or nowhere. There is no `rcon`, nobody can pause the game or change the level, and nobody can cheat until the host sets `sv_cheats 1`.
- What makes no sense ends the packet that it's in, and changes nothing. A fuzzer has one player send junk, commands in the wrong order and level changes in between, while the other has to play on undisturbed.
- Each may ask for ten things a second after a first forty, and say one. Quake lets a player flood everyone's screen.
- Names and messages lose Quake's second alphabet, and what nobody can type. So nobody can have a name that looks like another's, or that the host can't write down, and nothing tells the host's terminal what to do.

## Differences

- **Everyone hears of a new `fraglimit`** and the other rules that lists of servers show, a second later at most. In Quake only some settings do that.
- **Joining players wait until the last level is out of the way.** QuakeSpasm forgets it a frame after `reconnect`, and with it what came too early.
- **A tap on a key counts, even if it was shorter than a frame.** In Quake the last packet before a frame is the only one that counts.
- **Whoever falls silent for half a second stands still.** In Quake they run on until the connection is given up, off a ledge if there's one.
- **A turned head stays turned.** After a teleporter, the player's machine goes on about the old angles for as long as a packet takes there and back. Quake takes them, so the view flickers.
- **`status` doesn't say where players are.** Quake tells everyone the others' addresses.

| File | |
|---|---|
| [service.blood](service.blood) | The game as a whole: who comes, what they ask, what they hear |
| [seat.blood](seat.blood) | One player, from the connection up to the game |
| [opening.blood](opening.blood) | What a player's machine needs to know to load a level |
| [sight.blood](sight.blood) | What a player sees in a frame |
| [notice.blood](notice.blood) | What happens in the game, as messages |
| [board.blood](board.blood) | Names, colours and scores |
| [recorder.blood](recorder.blood) | The game of one player, for a recording |
| [mail.blood](mail.blood) | Messages in portions of the right size |
| [plain.blood](plain.blood) | Text without colours |
