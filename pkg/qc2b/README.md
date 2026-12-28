# qc2b

Turns a game written in QuakeC into one written in [Blood](https://github.com/anomalyco/blood). The Blood is meant to be read and worked on, and does what the QuakeC did. [bqcc](../../apps/bqcc/README.md) has it as `--emit=blood`:

```bash
blood build bqcc.main
./bqcc --emit=blood examples/lamps/progs.src -o examples/mylamps
```

- [How to translate a game, and what it tells you](../../docs/reference/translating.md)
- [How QuakeC maps to Blood](../../docs/reference/quakec-to-blood.md)

The game then runs without a virtual machine, and bqcc compiles it to a `progs.dat` again.

`qc2b.translate` takes the files as [quakec](../quakec/README.md) reads them, once `quakec.check` has nothing against them. It gives back the texts of the package, and notes for a person to look at.
