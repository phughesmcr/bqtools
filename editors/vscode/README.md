# bqcc for VS Code

Shows mistakes in QuakeC while you write it, and what `bqcc lsp` knows besides: types, definitions, uses, names to choose from, and a new name for something everywhere. It colours the code too. It needs [bqcc](../../docs/reference/bqcc.md).

It isn't on the marketplace. [How to install it](../../docs/reference/editors.md#vs-code) says what to do instead, and has its settings.

## What's here

| | |
|---|---|
| `extension.js` | Starts `bqcc lsp`, and again when a setting changes |
| `quakec.tmLanguage.json` | The colours |
| `language-configuration.json` | Comments and brackets |
| `test.js` | Tries it without VS Code |

There's nothing to build. Its one dependency is [`vscode-languageclient`](https://www.npmjs.com/package/vscode-languageclient), Microsoft's client for language servers, under the MIT licence. Version 9 is the one for VS Code 1.82 and later.

## What was tried

```bash
node editors/vscode/test.js ./bqcc
```

This loads the extension in Node.js with stand-ins for VS Code and the client, and looks at what it starts. Then it opens a file with a mistake in that `bqcc`, as an editor does, and looks at the answers. It also tries each kind of colour on a line of QuakeC.

Nobody has tried the extension in VS Code itself yet, or with the real client.
