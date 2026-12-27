# Mason

Builds a level for [horde](../horde/README.md): an old foundry at dusk, whose furnace still burns. A small program writes it as a `.map`, brush by brush, with the textures that [forge](../forge/README.md) draws. It's being built: the whole of it stands in rough blocks, and the detail comes next.

```bash
blood run mason.main -- foundry.map
```

The map opens in [TrenchBroom](https://trenchbroom.github.io) as any other. Its layers and groups have names, and where there's a trick, the entity says so under the key `_tb_note`, which [bqbsp](../../docs/reference/bqbsp.md) leaves out of the level.

| File | What's in it |
|---|---|
| [foundry.blood](foundry.blood) | The level itself. Start here |
| [shapes.blood](shapes.blood) | What a mason can build: blocks, arches, round things, pipes |
| [walls.blood](walls.blood) | A wall with its arches, strips and course, in one piece |
| [ironwork.blood](ironwork.blood) | Decks, stairs, rails, beams, lamps and a ladle |
| [solid.blood](solid.blood) | Brushes, and how a texture lies on them |
| [site.blood](site.blood) | The map as it grows, with its layers and groups |
