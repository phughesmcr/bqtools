# checksum

The old checksums of the engines. They don't stop cheats. The secure ones are in Blood's `std.crypto`, all but SHA-224.

- CRC-16 says which definitions a program was compiled for: it's taken over the header in C that `qcc` makes of them. QuakeWorld has it over each move of a player and over the models that players have.
- MD4 says which version of a level, or of a program for the player's side, somebody has. In NetQuake it makes a number of a password.
- QuakeC has a builtin for each of the two, and `digest_hex` has SHA-224 too.

```rust
checksum.crc16(header)            // which definitions a program was compiled for
checksum.crc16_from(sum, more)    // the same with more bytes behind it
checksum.md4_word(file)           // which version of a level a player has, and md4 has all four words
checksum.sha224(text)             // 28 bytes, from the one of its family that std.crypto doesn't have
```
