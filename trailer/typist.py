#!/usr/bin/env python3
"""Types a line into a file of QuakeC, and writes down what `bqcc lsp` says after each key, for the film to show.

    python3 typist.py OUT.txt BQCC FILE.qc LINE TEXT

TEXT, after a tab, takes the place of line LINE, which is counted from 1. A \\b in it takes back a letter. Each line
of OUT is one key later than the last: the text so far, and if it has a mistake, which columns are wrong, from and to,
and why. Between them are tabs.
"""
import json, pathlib, subprocess, sys

out, bqcc, path, number, text = sys.argv[1:]
path = pathlib.Path(path).resolve()
lines = path.read_text("latin-1").split("\n")
row = int(number) - 1
server = subprocess.Popen([bqcc, "lsp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, cwd=path.parent)


def tell(method, params, number=None):
    message = {"jsonrpc": "2.0", "method": method, "params": params} | ({} if number is None else {"id": number})
    body = json.dumps(message).encode()
    server.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
    server.stdin.flush()


def hear():
    length = 0
    while line := server.stdout.readline().strip():
        if line.lower().startswith(b"content-length:"):
            length = int(line.split(b":")[1])
    return json.loads(server.stdout.read(length))


def answer(number):
    """Everything that the server says until it answers a question."""
    said = []
    while True:
        message = hear()
        if message.get("id") == number and "method" not in message:
            return said
        said.append(message)


document = {"uri": path.as_uri()}
tell("initialize", {"processId": None, "rootUri": path.parent.as_uri(), "capabilities": {}}, 0)
answer(0)
tell("initialized", {})
wrong = []
typed = ""
with open(out, "w") as file:
    for n, key in enumerate(["", *text.replace("\\b", "\b")]):
        typed = typed[:-1] if key == "\b" else typed + key
        lines[row] = "\t" + typed
        whole = "\n".join(lines)
        if n == 0:
            opened = document | {"languageId": "quakec", "version": 0, "text": whole}
            tell("textDocument/didOpen", {"textDocument": opened})
        else:
            changed = document | {"version": n}
            tell("textDocument/didChange", {"textDocument": changed, "contentChanges": [{"text": whole}]})
        # It has looked at the file by the time that it answers this.
        tell("textDocument/hover", {"textDocument": document, "position": {"line": row, "character": 0}}, n + 1)
        for message in answer(n + 1):
            if message["method"] == "textDocument/publishDiagnostics" and message["params"]["uri"] == document["uri"]:
                wrong = message["params"]["diagnostics"]
        first = next((it for it in wrong if it["range"]["start"]["line"] == row), None)
        if first:
            span = first["range"]
            why = first["message"].split("\n")[0]
            print(typed, span["start"]["character"] - 1, span["end"]["character"] - 1, why, sep="\t", file=file)
        else:
            print(typed, file=file)
server.kill()
