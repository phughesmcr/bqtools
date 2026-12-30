# corrupt

Damages a file at random, for the tests of what reads it. It changes a few numbers, mostly to ones that sums go wrong with, and sometimes cuts the end off.

```text
verify.property(seed: seed * 1000, trials: 1000) { mut t =>
    let _ = try Archive.from_bytes(corrupt.done_to(mut t, file))     // it may refuse the file, but not trap
    true
}
```
