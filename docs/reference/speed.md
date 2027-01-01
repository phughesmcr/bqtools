[All pages](../README.md) / Reference

# How fast it is

The compiler, the virtual machine and the test of all levels, beside others.

## Compiling and running

![Compiling Quake's 16,100 lines of QuakeC: bqcc 8.7 ms, fteqcc 15.4, gmqcc 20.8, id's compiler 55.6](../../assets/compile.svg)

![Running five QuakeC programs: bqcvm takes 4.0 to 8.1 ms, and gmqcc's VM 4.4 to 9.5](../../assets/run.svg)

These are milliseconds of processor time on an Apple M4 Pro, measured on 27 December 2026 with [bqbench](../../bench/README.md), which says how each program was built. Our own are built with `--lto full`, as those to download for a Mac are. bqcc ran with `--std=qcc`, which gives the same bytes as id's compiler. The other two compilers also optimise a little, and gmqcc's VM isn't meant to be fast.

The compilers each had one core, as the others can't use more. bqcc normally takes them all. Then it's done in 8 ms by the clock and not in 12, but spends 22 ms of processor time and not 11. Those four include its start, which the picture leaves out.

## Playing every level

`bqserver check` plays the levels of a PAK on all cores. Running all 38 of both PAKs for ten minutes each takes an M4 Pro 1.1 seconds.

## More

- [render](../../pkg/render/README.md#how-it-draws) has the time for a picture, and [bench](../../bench/README.md) how to measure on your own machine.
- [mapc](../../pkg/mapc/README.md#the-level) has the time for a level beside ericw-tools, and so have [vis](../../pkg/vis/README.md#how-long-it-takes) and [the light](../developing/light-compared.md#time).
