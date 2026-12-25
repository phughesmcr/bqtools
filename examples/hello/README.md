# Hello

The smallest program here, twice: in [QuakeC](hello.qc) and in [Blood](hello.blood). Both print this:

```text
6 * 7 = 42
10! = 3628800
vlen('6.000000 8.000000 0.000000') = 10
```

The one in QuakeC, compiled and run on Quake's virtual machine:

```bash
blood build bqcc.main
blood build bqcvm.main
./bqcc examples/hello/progs.src -o hello.dat
./bqcvm run hello.dat main
```

The one in Blood runs there too, and also without Quake's machine:

```bash
./bqcc examples/hello/hello.blood -o hello.dat
./bqcvm run hello.dat play
blood run hello.main
```

[run.blood](run.blood) is for that last command. [progs.dat](progs.dat) is what id's own compiler makes of `hello.qc`. `bqcc --std=qcc` writes the same bytes, and a test compares them.
