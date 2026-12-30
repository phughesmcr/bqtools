# checksum

The old checksums by which the engines tell whether two files are the same. They don't stop cheats. The secure ones are in Blood's `std.crypto`, all but SHA-224.

```rust
checksum.crc16(header)    // which definitions a program was compiled for
checksum.md4_word(file)   // which version of a level a player has, and md4 has all four words
checksum.sha224(text)     // the one of its family that std.crypto doesn't have
```
