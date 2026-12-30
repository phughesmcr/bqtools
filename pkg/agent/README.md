# agent

Plays a game by lines of text, and answers each in words or in JSON. [bqagent](../../apps/bqagent/README.md) is a program around it.

```text
let player = agent.Agent.start(play.StartOptions { app: agent.app("mine"), ..options }, agent.Options {})?
player.hear("go 72 +forward")?      // a second later, or sooner if something happens
player.hear("look")?                // what's in sight, and where one can walk
player.hear("map")?                 // what the player has seen of the level, from above
player.hear("go to 1200 1000")?     // finds the way there, or says what shuts it
player.hear("attack #2")?           // fights them until that's settled, or needs a new decision
```

- **It's for whoever can't see the screen.** An answer says what a player would notice: who comes in sight, a hit and from where, a wall in the way.
- **It keeps to what a player knows.** What's behind a wall or behind the player isn't told, unless `Options.knows_all` asks for it.
- **It fights by orders.** `attack` and `hold` aim, shoot and step aside at each tick, but turn, react and miss as a person does. `Options.prowess` says how well.
- **It finds its way** with [wayfinder](../wayfinder/README.md), through what the player has seen. `explore` goes to what they haven't.
- **It stops before lava and slime**, whatever it was told to walk to. Only `step` goes on.
- **It checks.** `expect` and `wait` say whether something is so, and `player.ending()` tells it to a program.
- **It says what becomes of new code.** `player.renew(build)` has the game go on with a program that [live](../live/README.md) has compiled, and the next answer tells that, or the mistakes.
- **It plays with others.** `Options.is_with_others` is for servers and guests. What others say comes marked as from strangers, in quotes that it can't end.
- **It draws without a graphics card.** `player.picture()` is what the player sees, as a PNG, but not what a mod's own program draws.
- **Nothing here reads a clock.** A tick is a frame, and only `step`, `go`, `explore`, `wait` and orders such as `attack` bring one, so the same lines give the same game.
- **A line that makes no sense does nothing**, and the answer says what it should have been. `hear` only fails if the game can't go on.

[The commands and answers](../../docs/reference/bqagent.md) have a page of their own. `State` in [answer.blood](answer.blood) has all fields, for words and for JSON.
