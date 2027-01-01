// SPDX-License-Identifier: GPL-2.0-or-later

// Starts `bqcc lsp` for QuakeC. All that it knows of the language comes from there.
"use strict";

const { workspace } = require("vscode");
const { LanguageClient } = require("vscode-languageclient/node");

let client;

// What was asked for last. Each step waits for the one before, so that there's never a second server.
let last = Promise.resolve();

function next(step) {
  last = last.catch(() => {}).then(step);
  return last;
}

async function stop() {
  // One that couldn't start refuses to stop.
  if (client?.needsStop()) await client.stop();
}

async function start() {
  await stop();
  const settings = workspace.getConfiguration("bqcc");
  const server = { command: settings.get("path"), args: ["lsp", ...settings.get("arguments")] };
  client = new LanguageClient("bqcc", server, { documentSelector: [{ scheme: "file", language: "quakec" }] });
  await client.start();
}

exports.activate = (context) => {
  context.subscriptions.push(
    workspace.onDidChangeConfiguration((change) => {
      if (change.affectsConfiguration("bqcc")) return next(start);
    }),
  );
  return next(start);
};

exports.deactivate = () => next(stop);
