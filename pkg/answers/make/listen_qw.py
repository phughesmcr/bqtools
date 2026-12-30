#!/usr/bin/env python3
"""Joins a game over QuakeWorld's own protocol, does nothing there, and writes down what the server sends.

    listen_qw.py PORT FILE

FILE becomes a recording as QuakeWorld's `record` makes them, `.qwd`, but without what the player did. It ends when the
server does. This shares nothing with our own network code on purpose.
"""

import re
import socket
import struct
import sys
import time

OUTSIDE = b"\xff\xff\xff\xff"
RELIABLE = 1 << 31
SAYS, KNOWS = b"\x04", b"\x05"
# What the server sends on the way into a level begins with these, and then the client asks for the next.
WELCOME, SOUNDS, MODELS = b"\x0b\x1c\0\0\0", b"\x2e\0", b"\x2d\0"
PLAYER = b"\x2a"


def ask(s, server, question, mark):
    for _ in range(50):
        s.sendto(OUTSIDE + question, server)
        try:
            answer = s.recv(65536)
            if answer[:5] == OUTSIDE + mark:
                return answer[5:]
        except OSError:
            time.sleep(0.2)
    sys.exit("listen_qw.py: no answer to %r" % question)


def main():
    server, out = ("127.0.0.1", int(sys.argv[1])), open(sys.argv[2], "wb")
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(0.2)
    number = re.match(rb"-?\d+", ask(s, server, b"getchallenge\n", b"c"))[0]
    info = b'"\\name\\Scout\\rate\\100000\\topcolor\\3\\bottomcolor\\11"'
    ask(s, server, b"connect 28 4242 " + number + b" " + info + b"\n", b"j")

    s.settimeout(1 / 64)
    start = heard = time.monotonic()
    to_say, steps, level = [b"new"], [], b""
    sent, came, ours, theirs = 0, 0, 0, 0
    # The number of the packet that had the first thing to say in it, once it has gone out.
    said = None
    next_packet, is_playing = 0.0, False
    while time.monotonic() - heard < 5:
        try:
            packet = s.recv(65536)
        except OSError:
            packet = b""
        if len(packet) >= 8 and packet[:4] != OUTSIDE:
            heard = time.monotonic()
            out.write(struct.pack("<fBI", heard - start, 1, len(packet)) + packet)
            mark, known = struct.unpack("<II", packet[:8])
            came = mark & ~RELIABLE
            # In a game, a packet begins with the players and always has the things in sight.
            is_playing = is_playing or packet[8:9] == PLAYER
            if said is not None and known & ~RELIABLE >= said:
                if known >> 31 == ours:
                    to_say.pop(0)
                    said = None
                else:
                    said = sent
            if mark & RELIABLE:
                theirs ^= 1
                body = packet[8:]
                if WELCOME in body:
                    at = body.index(WELCOME) + len(WELCOME)
                    level = b"%d" % struct.unpack("<i", body[at : at + 4])
                    to_say.append(b"soundlist %s 0" % level)
                    steps = [(SOUNDS, b"modellist %s 0" % level), (MODELS, b"prespawn %s 0 0" % level)]
                if steps and steps[0][0] in body:
                    to_say.append(steps.pop(0)[1])
                to_say += re.findall(rb"\x09cmd ([^\n\0]*)\n", body)
                if b"\x09skins\n" in body:
                    to_say.append(b"begin %s" % level)
        # The server answers each packet with one.
        if time.monotonic() < next_packet:
            continue
        next_packet = time.monotonic() + 1 / 32
        if to_say and said is None:
            said = sent
            ours ^= 1
        mark = RELIABLE if said == sent else 0
        body = SAYS + to_say[0] + b"\0" if mark else b""
        if is_playing:
            # What the next packet may build on.
            body += KNOWS + bytes([came & 255])
        s.sendto(struct.pack("<IIH", sent | mark, came | theirs << 31, 4242) + body, server)
        sent += 1


main()
