# Blood's parser, copied

These files come from [Blood](https://github.com/anomalyco/blood) v0.0.22 (commit 0d07ddc), under
the MIT licence in [LICENSE](LICENSE). A package can't depend on Blood's compiler, because the name
`blood` is reserved, so they are copied here.

- `syntax/` is the parser and surface tree from `compiler/syntax/`, whole files. Some of their
  functions have no use here, and stay so that a newer version merges cleanly.
- `compiler/` has only the declarations that the parser needs, cut from `compiler/`.

Changes, all so that the copy stands alone:

- `namespace blood` is `namespace blood_syntax`.
- The derives for the compiler's own wire formats are gone.
- `Ordinal` is `std.arena.Ordinal`, so the copy adds no trait that other packages could mistake a
  method for.
- `compiler/codec/type/derive.blood` has lost its deriver and the column for the compiler's
  backend.

To move to a newer Blood, merge what changed in `compiler/syntax/` between the two versions into each file with
`git merge-file`, and compare the declarations in `compiler/` by eye.
