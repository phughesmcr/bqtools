# bqcc

A QuakeC compiler. It compiles as [`fteqcc`](https://www.fteqcc.org) does, which the 2021 re-release and many mods are written for, or byte for byte as id's own compiler, `qcc`. It also compiles a game written in Blood, by way of [b2qc](../b2qc/README.md), and shows mistakes in an editor.

```bash
blood build bqcc.main
./bqcc examples/hello/progs.src -o hello.dat
```

- [Options and warnings](../../docs/reference/bqcc.md)
- [The QuakeC that it takes](../../docs/reference/quakec.md)
- [Move from fteqcc](../../docs/modding/from-fteqcc.md)
- [Set up an editor](../../docs/reference/editors.md)

[quakec](../../pkg/quakec/README.md) reads and checks the language. An app can compile in its own process with `bqcc.Recipe`, as [live](../../pkg/live/README.md) does.
