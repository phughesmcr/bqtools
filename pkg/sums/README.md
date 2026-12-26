# sums

The old checksums by which the engines tell whether two files are the same. They don't stop cheats. The secure ones are in Blood's `std.crypto`.

```rust
sums.crc16(header)    // which definitions a program was compiled for
sums.md4_word(file)   // which version of a level a player has, and md4 has all four words
```
