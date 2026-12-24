This is a Blood workspace: tools in `apps/`, what they share in `pkg/`, example games in `examples/`, a copy of Blood's parser in `vendor/`, and benchmarks and fuzzing in `bench/`.
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk). CONTRIBUTING.md has the rest, and what to leave out.
Run `blood` from the workspace root: run inside a package, it can start a second store there, of hundreds of megabytes.
In a scratch copy of the repository, start from the main checkout's store instead of an empty one (on macOS, `cp -c -R <main checkout>/.blood .blood`), and delete the copy when you're done.
