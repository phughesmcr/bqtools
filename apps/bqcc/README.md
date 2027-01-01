# bqcc

A QuakeC compiler. It compiles as [`fteqcc`](https://www.fteqcc.org) does, which the 2021 re-release and many mods are written for, or byte for byte as id's own compiler, `qcc`. It also compiles a game written in Blood, writes QuakeC as Blood and Blood as QuakeC, tells TrenchBroom what a level can have, and shows mistakes in an editor.

```bash
blood build bqcc.main
./bqcc examples/hello/progs.src -o hello.dat
```

- [Options and warnings](../../docs/reference/bqcc.md)
- [The QuakeC that it takes](../../docs/reference/quakec.md)
- [Move from fteqcc](../../docs/modding/from-fteqcc.md)
- [Set up an editor](../../docs/reference/editors.md)
- [Write an FGD for TrenchBroom](../../docs/mapping/trenchbroom.md#your-own-mods-classes)

The work is done in packages: [quakec](../../pkg/quakec/README.md) reads and checks the language, [qcc](../../pkg/qcc/README.md) compiles it, and [b2qc](../../pkg/b2qc/README.md) and [qc2b](../../pkg/qc2b/README.md) translate.
