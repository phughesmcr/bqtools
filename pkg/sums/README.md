# sums

The old sums by which the engines tell whether two files are the same. They keep nobody from cheating. Those that do are in Blood's `std.crypto`.

```rust
sums.crc16(header)    // which definitions a program was compiled for
sums.md4(file)        // which version of a level a player has
```

| File | |
|---|---|
| [crc16.blood](crc16.blood) | The CRC in programs, and in what a player of QuakeWorld sends |
| [md4.blood](md4.blood) | MD4, with which QuakeWorld compares levels |
