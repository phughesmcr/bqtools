# bqcvm

Runs, debugs, lists and decompiles programs for Quake's virtual machine, such as a mod's `progs.dat`. The machine itself is a library, [qcvm](../../pkg/qcvm/README.md). To run whole levels, use [bqserver](../bqserver/README.md).

```bash
blood build bqcvm.main
./bqcvm run hello.dat main            # calls a function
./bqcvm debug hello.dat main          # stops in it, to look around
./bqcvm dis hello.dat                 # lists the code
./bqcvm engines hello.dat             # says which engines have all that it calls
./bqcvm decompile hello.dat -o hello  # turns it back into QuakeC
```

[All commands](../../docs/reference/bqcvm.md) have a page, with those of the debugger and an example of each.
