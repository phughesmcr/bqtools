[All pages](../README.md) / Reference

# bqcc in an editor

How to see mistakes, types and definitions while you write QuakeC. These set up [`bqcc lsp`](bqcc.md#in-an-editor), with `bqcc` in your `PATH`. Neovim is tried, in version 0.13.0 on a Mac. Nobody has tried the other two.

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

VS Code needs an extension to start bqcc. Make a folder with the two files below, run `npm install` in it, and give it to *Developer: Install Extension from Location…*.

`package.json`:

```json
{
  "name": "bqcc", "publisher": "local", "version": "0.0.1", "main": "extension.js",
  "engines": { "vscode": "^1.82.0" },
  "contributes": { "languages": [{ "id": "quakec", "aliases": ["QuakeC"], "extensions": [".qc", ".qh", ".hc"], "filenames": ["progs.src"] }] },
  "dependencies": { "vscode-languageclient": "^9.0.1" }
}
```

`extension.js`:

```js
const { LanguageClient } = require("vscode-languageclient/node");
let client;
exports.activate = () => {
  client = new LanguageClient("bqcc", { command: "bqcc", args: ["lsp"] }, { documentSelector: ["quakec"] });
  return client.start();
};
exports.deactivate = () => client?.stop();
```
