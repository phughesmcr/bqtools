// SPDX-License-Identifier: GPL-2.0-or-later

// Tries the extension without VS Code: what it would start, and whether that answers as a language server does.
//
//     node editors/vscode/test.js ./bqcc
//
// Stand-ins take the place of VS Code and of its language client, so this needs no `npm install`.
"use strict";

const assert = require("node:assert/strict");
const { spawn } = require("node:child_process");
const fs = require("node:fs");
const Module = require("node:module");
const os = require("node:os");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

const manifest = JSON.parse(fs.readFileSync(path.join(__dirname, "package.json"), "utf8"));
const bqcc = path.resolve(process.argv[2] ?? "bqcc");

/** Loads the extension with these settings. `clients` gets each language client that it makes. */
function load(settings, clients, listeners) {
  const stand = {
    vscode: {
      workspace: {
        getConfiguration: (section) => ({ get: (name) => settings[`${section}.${name}`] }),
        onDidChangeConfiguration: (listener) => listeners.push(listener),
      },
    },
    "vscode-languageclient/node": {
      LanguageClient: class {
        constructor(id, server, options) {
          Object.assign(this, { id, server, options, isUp: false });
          clients.push(this);
        }
        async start() { this.isUp = true; }
        async stop() { this.isUp = false; }
        needsStop() { return this.isUp; }
      },
    },
  };
  const original = Module._load;
  Module._load = (name, ...rest) => stand[name] ?? original(name, ...rest);
  try {
    return require(path.join(__dirname, manifest.main));
  } finally {
    Module._load = original;
  }
}

/** Sends messages to a language server, and gives what it says until it has ended. */
function talk({ command, args }, messages) {
  return new Promise((resolve, reject) => {
    const server = spawn(command, args, { stdio: ["pipe", "pipe", "inherit"] });
    const heard = [];
    server.on("error", reject);
    server.stdout.on("data", (piece) => heard.push(piece));
    server.on("close", (code) => {
      const answers = [];
      let rest = Buffer.concat(heard);
      while (rest.length > 0) {
        const end = rest.indexOf("\r\n\r\n");
        const length = Number(/Content-Length: (\d+)/i.exec(rest.subarray(0, end))[1]);
        answers.push(JSON.parse(rest.subarray(end + 4, end + 4 + length)));
        rest = rest.subarray(end + 4 + length);
      }
      resolve({ code, answers });
    });
    for (const message of messages) {
      const text = JSON.stringify({ jsonrpc: "2.0", ...message });
      server.stdin.write(`Content-Length: ${Buffer.byteLength(text)}\r\n\r\n${text}`);
    }
  });
}

/** The name that the grammar gives the first thing in a line that it knows at `text`. */
function scopeOf(grammar, text) {
  const all = Object.values(grammar.repository).flatMap((group) => group.patterns);
  return all.find((pattern) => new RegExp(`^(?:${pattern.match ?? pattern.begin})`).test(text))?.name;
}

async function main() {
  for (const { configuration, path: file } of [...manifest.contributes.languages, ...manifest.contributes.grammars]) {
    JSON.parse(fs.readFileSync(path.join(__dirname, configuration ?? file), "utf8"));
  }
  const grammar = JSON.parse(fs.readFileSync(path.join(__dirname, "quakec.tmLanguage.json"), "utf8"));
  for (const [text, scope] of [
    ["// a", "comment.line.double-slash.quakec"],
    ["/*QUAKED func_door (0 0 1) ?", "comment.block.documentation.quakec"],
    ["/* a", "comment.block.quakec"],
    ['"a"', "string.quoted.double.quakec"],
    ["'0 -1 .5'", "constant.numeric.vector.quakec"],
    ["#37", "support.constant.builtin.quakec"],
    [".5", "constant.numeric.quakec"],
    ["0x1F", "constant.numeric.quakec"],
    ["while (", "keyword.control.quakec"],
    ["local float a", "storage.modifier.quakec"],
    ["void() f", "storage.type.quakec"],
    ["self.a", "variable.language.quakec"],
    ["ai_run (10)", "entity.name.function.quakec"],
    ["speed;", undefined],
  ]) assert.equal(scopeOf(grammar, text), scope, text);

  const settings = { "bqcc.path": bqcc, "bqcc.arguments": [] };
  for (const [name, { default: value }] of Object.entries(manifest.contributes.configuration.properties)) {
    assert.equal(typeof settings[name], typeof value, name);
  }
  const [clients, listeners] = [[], []];
  const extension = load(settings, clients, listeners);
  await extension.activate({ subscriptions: [] });
  assert.deepEqual(clients[0].server, { command: bqcc, args: ["lsp"] });
  assert.deepEqual(clients[0].options.documentSelector, [{ scheme: "file", language: "quakec" }]);

  settings["bqcc.arguments"] = ["--std=hcc"];
  await listeners[0]({ affectsConfiguration: () => false });
  assert.equal(clients.length, 1);
  const change = { affectsConfiguration: (section) => section === "bqcc" };
  await Promise.all([listeners[0](change), listeners[0](change)]);
  assert.deepEqual(clients.map((client) => client.isUp), [false, false, true]);
  assert.deepEqual(clients[2].server.args, ["lsp", "--std=hcc"]);
  await extension.deactivate();
  assert.equal(clients[2].isUp, false);

  const folder = fs.mkdtempSync(path.join(os.tmpdir(), "bqcc-"));
  try {
    const file = path.join(folder, "a.qc");
    const text = "float speed;\nvoid() f = { speed = \"fast\"; };\n";
    fs.writeFileSync(path.join(folder, "progs.src"), "progs.dat\na.qc\n");
    fs.writeFileSync(file, text);
    const [rootUri, uri] = [pathToFileURL(folder).href, pathToFileURL(file).href];
    const position = { line: 1, character: text.split("\n")[1].indexOf("speed") };
    const { code, answers } = await talk(clients[0].server, [
      { id: 1, method: "initialize", params: { processId: process.pid, rootUri, capabilities: {} } },
      { method: "initialized", params: {} },
      { method: "textDocument/didOpen", params: { textDocument: { uri, languageId: "quakec", version: 1, text } } },
      { id: 2, method: "textDocument/definition", params: { textDocument: { uri }, position } },
      { id: 3, method: "shutdown" },
      { method: "exit" },
    ]);
    const answer = (id) => answers.find((message) => message.id === id).result;
    assert.equal(answer(1).serverInfo.name, "bqcc");
    assert.equal([answer(2)].flat()[0].range.start.line, 0);
    const told = answers.filter((message) => message.method === "textDocument/publishDiagnostics").at(-1).params;
    assert.equal(told.uri, uri);
    assert.equal(told.diagnostics.length, 1);
    assert.equal(told.diagnostics[0].range.start.line, 1);
    assert.equal(code, 0);
  } finally {
    fs.rmSync(folder, { recursive: true });
  }
  console.log(`ok: the extension starts ${bqcc}, which answers`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
