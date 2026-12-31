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

## Its optimiser

From `-O1` on, [optimise](optimise/optimise.blood) goes over the instructions of each function before they're written. A `Body` has them as blocks, with what each reads and writes. These run again and again, until nothing gets shorter:

- [facts](optimise/facts.blood): what each word holds by then, and so what needn't be copied or worked out again
- [number](optimise/number.blood): what's known before the program runs
- [live](optimise/live.blood): who still wants a value
- [shorten](optimise/shorten.blood): shorter ways to test and to jump

At the end, [place](optimise/place.blood) has words share a place if no two of them are needed at once. The [random programs](random_tests.blood) of the tests run without and with each level. They have to print the same, and may not take more statements.

- [Options and warnings](../../docs/reference/bqcc.md)
- [The QuakeC that it takes](../../docs/reference/quakec.md)
- [How close it is to id's compiler](../../docs/reference/bqcc.md#how-close-it-is-to-qcc)
