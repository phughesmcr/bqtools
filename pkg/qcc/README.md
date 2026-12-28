# qcc

Compiles QuakeC, or a game in Blood, to a program for the [VM](../qcvm/README.md). [bqcc](../../apps/bqcc/README.md) is its command line. The name is that of id's compiler, whose files it writes byte for byte if it's asked to.

`qcc.compile` takes files as [quakec](../quakec/README.md) reads them, and gives back the bytes:

```blood
let program = qcc.compile([quakec.parse("game.qc", source)?])?
```

A `Recipe` has the words of a command line of bqcc, and reads the files itself. [live](../live/README.md) compiles with one again and again, in a game's own process:

```blood
let batch = qcc.Recipe.from_words(["progs.src", "-T", "fte"])?.compile()
```

Nothing is written. The `Batch` has the programs, where each would go, what's wrong or looks it, and which files to watch.

- [Options and warnings](../../docs/reference/bqcc.md)
- [The QuakeC that it takes](../../docs/reference/quakec.md)
- [How close it is to id's compiler](../../docs/reference/bqcc.md#how-close-it-is-to-qcc)
