[All pages](../README.md) / Reference

# bqcc in an editor

How to see mistakes, types and definitions while you write QuakeC. These set up [`bqcc lsp`](bqcc.md#in-an-editor), with `bqcc` in your `PATH`. Neovim is tried, in version 0.13.0 on a Mac. Nobody has tried Helix. The extension for VS Code is only tried [without VS Code](../../editors/vscode/README.md#what-was-tried).

## Neovim

This is for version 0.11 or later, in `init.lua`. Neovim takes `.qc` for C, and this keeps the colours:

```lua
vim.filetype.add({ extension = { qc = "quakec", qh = "quakec", hc = "quakec" } })
vim.api.nvim_create_autocmd("FileType", { pattern = "quakec", command = "setlocal syntax=c commentstring=//%s" })
vim.lsp.config("bqcc", { cmd = { "bqcc", "lsp" }, filetypes = { "quakec" }, root_markers = { ".git", "progs.src" } })
vim.lsp.enable("bqcc")
```

## Helix

In `languages.toml`:

```toml
[language-server.bqcc]
command = "bqcc"
args = ["lsp"]

[[language]]
name = "quakec"
scope = "source.quakec"
file-types = ["qc", "qh", "hc"]
comment-tokens = "//"
indent = { tab-width = 4, unit = "\t" }
grammar = "c"
language-servers = ["bqcc"]
```

## VS Code

The extension is in [`editors/vscode`](../../editors/vscode/README.md). It isn't on the marketplace. It needs [Node.js](https://nodejs.org) once, to fetch Microsoft's client for language servers:

```bash
cd editors/vscode && npm install
```

Then run *Developer: Install Extension from Location…* in VS Code and choose that folder. Keep the folder, as VS Code goes on using it from there.

| Setting | |
|---|---|
| `bqcc.path` | Where `bqcc` is, if it isn't in your `PATH` |
| `bqcc.arguments` | Options to compile with, such as `["--std=hcc"]`, or the `progs.src` to check |
