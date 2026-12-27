#!/usr/bin/env python3
"""Runs a program in a terminal of its own, and writes down what it prints and when, for the film to show.

    python3 record.py OUT.cast COLUMNS ROWS SECONDS [AT=KEYS]... -- PROGRAM [ARGUMENT]...

The file is an asciicast, version 2. KEYS are typed AT so many seconds. In them, +w holds a key down and -w lets it go,
as a terminal with the Kitty keyboard protocol says it, and anything else is typed as it is, with \\n for Enter.
"""
import fcntl, json, os, pty, re, select, struct, sys, termios, time


def as_bytes(keys):
    if re.fullmatch(r"[+-].", keys):
        return b"\x1b[%d;1:%du" % (ord(keys[1]), 1 if keys[0] == "+" else 3)
    return keys.encode().decode("unicode_escape").encode("latin-1")


def answers(piece):
    """What a terminal says when a program asks what it can do."""
    for ask, says in ((b"\x1b[?u", b"\x1b[?31u"), (b"\x1b[c", b"\x1b[?62;22c"), (b"\x1b[5n", b"\x1b[0n"),
                      (b"\x1b[6n", b"\x1b[1;1R")):
        for _ in range(piece.count(ask)):
            yield says


def main():
    split = sys.argv.index("--")
    out, columns, rows, lasts = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4])
    typed = sorted((float(at), as_bytes(keys)) for at, keys in (a.split("=", 1) for a in sys.argv[5:split]))
    pid, tty = pty.fork()
    if pid == 0:
        os.environ.update(TERM="xterm-kitty", COLORTERM="truecolor", COLUMNS=str(columns), LINES=str(rows))
        os.environ.pop("NO_COLOR", None)
        time.sleep(0.2)
        os.execvp(sys.argv[split + 1], sys.argv[split + 1:])
    fcntl.ioctl(tty, termios.TIOCSWINSZ, struct.pack("HHHH", rows, columns, columns * 10, rows * 20))
    pieces = []
    start = time.monotonic()
    with open(out, "w") as cast:
        print(json.dumps({"version": 2, "width": columns, "height": rows}), file=cast)
        while (now := time.monotonic() - start) < lasts:
            while typed and typed[0][0] <= now:
                os.write(tty, typed.pop(0)[1])
            if not select.select([tty], [], [], 0.002)[0]:
                continue
            try:
                piece = os.read(tty, 1 << 20)
            except OSError:
                break
            if not piece:
                break
            for says in answers(piece):
                os.write(tty, says)
            # What comes without a break is one picture, and it's there when all of it is.
            if pieces and now - pieces[-1][0] < 0.004:
                pieces[-1][0] = now
                pieces[-1][2] += piece
            else:
                pieces.append([now, "o", piece])
        for at, kind, piece in pieces:
            print(json.dumps([round(at, 6), kind, piece.decode("latin-1")]), file=cast)
    os.close(tty)


main()
