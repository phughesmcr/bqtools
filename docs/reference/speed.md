[All pages](../README.md) / Reference

# How fast it is

The compiler, the virtual machine and the test of all levels, beside others.

## Compiling, and running

![Compiling Quake's 16,100 lines of QuakeC: bqcc 8.0 ms, fteqcc 18.8, gmqcc 22.2, id's compiler 56.6](../../assets/compile.svg)

![Running five QuakeC programs: bqcvm takes 3.6 to 6.6 ms, and gmqcc's VM 4.6 to 9.4](../../assets/run.svg)

These are milliseconds of processor time on an Apple M4 Pro, measured on 24 December 2026. bqcc has since learnt the rest of `fteqcc`'s language, and is about a tenth slower. It ran with `--std=qcc`, which gives the same bytes as id's compiler. The other two compilers also optimise a little, and gmqcc's VM isn't meant to be fast.

## Playing every level

`bqserver check` plays the levels of a PAK on all cores. Running all 38 of both PAKs for ten minutes each takes an M4 Pro 1.4 seconds.

## More

- [render](../../pkg/render/README.md#how-it-draws) has the time for a picture, and [bench](../../bench/README.md) how to measure on your own machine.
- [mapc](../../pkg/mapc/README.md#the-level) has the time for a level beside ericw-tools, and so has [the light](../developing/light-compared.md#time).
