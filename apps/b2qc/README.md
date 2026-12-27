# b2qc

Turns a game written in [Blood](https://github.com/anomalyco/blood) into QuakeC, so that Quake engines can run it. [bqcc](../bqcc/README.md) takes the Blood itself and does this step on the way, so you only need b2qc to read the QuakeC or to give it to another compiler.

```bash
blood build b2qc.main
./b2qc examples/hello/*.blood -o hello.qc
```

- [A mod in Blood](../../docs/modding/in-blood.md): how a game is written, with examples
- [What a game can use](../../docs/reference/b2qc.md): the parts of Blood that work, and the limits
