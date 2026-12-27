# qc2b

Turns a game written in QuakeC into one written in [Blood](https://github.com/anomalyco/blood). The Blood is meant to be read and worked on, and does what the QuakeC did.

```bash
blood build qc2b.main
./qc2b examples/lamps/progs.src -o examples/mylamps
```

- [Commands, and what it tells you](../../docs/reference/qc2b.md)
- [How QuakeC maps to Blood](../../docs/reference/quakec-to-blood.md)

The game then runs without a virtual machine, and [bqcc](../bqcc/README.md) compiles it to a `progs.dat` again.
