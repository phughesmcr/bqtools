# bqlight

`bqlight` lights a level: it works out how bright every place on its walls is, from the lamps in it, and writes that into the level. It takes the place of the `light` tools of id and of ericw-tools. The work itself is done by a library, [light](../../pkg/light/README.md), which also says which keys of a lamp count and what isn't there yet.

From the root of the repository:

```bash
blood build bqlight.main
./bqlight e1m1.bsp --extra
```

| Command | What it does |
|---|---|
| `bqlight LEVEL` | Lights a level in place |
| `bqlight LEVEL -o OUT` | Writes it somewhere else. `LEVEL` can be `PAK:MEMBER` |
| `--extra` | Measures the light at four places for each sample, which softens the edges of shadows |

If a lamp has a colour, the colours go into a `.lit` file beside the level, which most engines read. If there's a `.lit` file from before and no colour any more, it's written again without any.

It reads and writes the formats 29, BSP2 and 2PSB. What a level asks for and doesn't get, it says once for each key:

```text
bqlight: ignored `_dirt`, which 1 entity has
```

A level with a `targetname` on a lamp gets a `style` for each of the names, so that the game can switch them.
