# bqagent

Plays Quake for an agent, a script or a test, headless. It has no AI of its own: whoever writes the lines plays.

```bash
blood build bqagent.main --lto full
./bqagent e1m1
```

```text
bqagent 0.1.7. Time passes only with step, go, wait and orders such as attack, 72 ticks a second
> go 100 +forward
tick 280, e1m1: health 100, armour 0, Shotgun 25, at 297 552 24, facing 192, moving at 321
  280: you see #88 monster_army, 298 away, 17 right, 3 down
> face #88
tick 280, e1m1: health 100, armour 0, Shotgun 25, at 297 552 24, facing 175 and 3 down, moving at 321
```

`attack`, `hold` and `follow` are [orders for a fight](../../docs/reference/bqagent.md#orders-for-a-fight), which go on at each tick while you think.

With `--script FILE` it [tests a mod](../../docs/reference/bqagent.md#scripts), and the exit status says how that went.

With `--live FILE` it [plays on with the mod's code](../../docs/reference/bqagent.md#with-code-that-changes) as you change it, and says what's wrong with it.

With `--with-others` it [plays with people](../../docs/reference/bqagent.md#with-others), on a server or as the host.

With `--mcp` it's [an MCP server](../../docs/reference/bqagent.md#as-an-mcp-server), for an agent that plays with tools.

[All commands and answers](../../docs/reference/bqagent.md) are in the reference.

[agent](../../pkg/agent/README.md) plays the game. This app only reads the lines and writes the answers.
