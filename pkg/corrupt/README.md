# corrupt

Damages a file at random, for the tests of what reads it. It changes a few numbers, half of them near the start, where the header is. Many become ones that sums go wrong with. Now and then it cuts the end off.

```text
verify.property(seed: seed * 1000, trials: 1000) { mut t =>
    let _ = try Archive.from_bytes(corrupt.bytes(mut t, file))     // it may refuse the file, but not trap
    true
}
```
