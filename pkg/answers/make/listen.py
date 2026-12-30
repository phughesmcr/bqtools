#!/usr/bin/env python3
"""Joins a game over Quake's own protocol, walks forward all the time, and writes down what the server sends.

    listen.py PORT [FILE]

FILE becomes a recording as Quake's `record` makes them, `.dem`. It ends when the server
does. This shares nothing with our own network code on purpose.
"""

import socket
import struct
import sys
import time

DATA, ACK, LAST, UNRELIABLE, CONTROL = 0x10000, 0x20000, 0x80000, 0x100000, 0x80000000
SAYS, MOVES = b"\x04", b"\x03"
# What a client answers to each of the three parts of a level. The server marks their ends with 0x19 and a number.
STEPS = [[b"prespawn"], [b'name "Ranger"', b"color 4 5", b"spawn"], [b"begin"]]


def packet(kind, number, body=b""):
    return struct.pack(">II", kind | len(body) + 8, number) + body


def main():
    port = int(sys.argv[1])
    out = open(sys.argv[2], "wb") if len(sys.argv) > 2 else None
    if out:
        # No music of its own.
        out.write(b"-1\n")
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(0.2)
    for _ in range(50):
        s.sendto(struct.pack(">I", CONTROL | 12) + b"\x01QUAKE\0\x03", ("127.0.0.1", port))
        try:
            answer = s.recv(65536)
            break
        except OSError:
            time.sleep(0.2)
    else:
        sys.exit("listen.py: nobody answers")
    if answer[4] != 0x81:
        sys.exit("listen.py: refused: %r" % answer[5:])
    server = ("127.0.0.1", struct.unpack("<i", answer[5:9])[0] or port)

    s.settimeout(1 / 128)
    to_say, waits = [], False
    sent = moves = expected = step = 0
    part, heard = b"", time.monotonic()
    next_move = 0.0

    def keep(message):
        if out:
            # Between the two is where the player looked: straight on.
            out.write(struct.pack("<I3f", len(message), 0, 0, 0) + message)

    while time.monotonic() - heard < 5:
        try:
            data = s.recv(65536)
        except OSError:
            data = b""
        if len(data) >= 8:
            heard = time.monotonic()
            head, number = struct.unpack(">II", data[:8])
            body = data[8 : head & 0xFFFF]
            if head & UNRELIABLE:
                keep(body)
            elif head & ACK and waits and number == sent:
                waits = False
                sent += 1
                to_say.pop(0)
            elif head & DATA:
                s.sendto(packet(ACK, number), server)
                if number == expected:
                    expected += 1
                    part += body
                    if head & LAST:
                        keep(part)
                        if step < 3 and bytes([0x19, step + 1]) in part:
                            to_say += [SAYS + line + b"\0" for line in STEPS[step]]
                            step += 1
                        part = b""
        now = time.monotonic()
        if to_say and (not waits or now > waits + 0.5):
            s.sendto(packet(DATA | LAST, sent, to_say[0]), server)
            waits = now
        if step == 3 and now >= next_move:
            next_move = now + 1 / 64
            s.sendto(packet(UNRELIABLE, moves, MOVES + struct.pack("<f3b3h2B", 0, 0, 0, 0, 400, 0, 0, 0, 0)), server)
            moves += 1


main()
