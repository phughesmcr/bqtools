# Tour

The parts of Blood that a game can use, in [one file](tour.blood): enums and `match`, loops with state, closures, functions as values, a struct that a function changes, recursion, and in which order things happen. [bqcc](../../docs/reference/blood-to-quakec.md) turns it into QuakeC, and it prints the same either way:

```bash
blood run tour.main
```

```bash
blood build bqcc.main
blood build bqcvm.main
./bqcc examples/tour/tour.blood -o tour.dat
./bqcvm run tour.dat play
```

The tests on GitHub compare the two each time, and with it as WebAssembly. For something that's a game, see [horde](../horde/README.md).
