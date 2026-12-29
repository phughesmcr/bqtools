#!/usr/bin/env python3
"""Runs a program in a terminal of its own, and writes down what it prints and when, for the film to show.

    python3 record.py OUT.cast COLUMNS ROWS SECONDS [AT=KEYS]... -- PROGRAM [ARGUMENT]...

The file is an asciicast, version 2. KEYS are typed AT so many seconds, with \\n for Enter.
"""
import fcntl, json, os, pty, select, struct, sys, termios, time


def main():
    split = sys.argv.index("--")
    out, columns, rows, lasts = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4])
    typed = sorted((float(at), keys.encode().decode("unicode_escape").encode("latin-1"))
                   for at, keys in (a.split("=", 1) for a in sys.argv[5:split]))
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
