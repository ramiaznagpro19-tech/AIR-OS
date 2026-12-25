"""Mini serveur DHCP pour l'essai Wi-Fi : une seule adresse, sur une seule carte."""
import socket
import struct
import sys

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
s.setsockopt(socket.SOL_SOCKET, socket.SO_BINDTODEVICE, sys.argv[1].encode())
s.bind(("", 67))
moi, toi = socket.inet_aton("10.77.0.1"), socket.inet_aton("10.77.0.50")
while True:
    d = s.recv(2048)
    i, genre = 240, 0
    while i < len(d) and d[i] != 255:
        if d[i] == 0:
            i += 1
            continue
        if d[i] == 53:
            genre = d[i + 2]
        i += 2 + d[i + 1]
    if genre not in (1, 3):
        continue
    r = struct.pack("!4B4sHH4s4s4s4s16s64s128s", 2, 1, 6, 0, d[4:8], 0, 0x8000, b"\0" * 4, toi, moi, b"\0" * 4, d[28:44], b"", b"")
    r += b"\x63\x82\x53\x63" + bytes([53, 1, 2 if genre == 1 else 5, 54, 4]) + moi + bytes([51, 4]) + struct.pack("!I", 3600) + bytes([1, 4, 255, 255, 255, 0, 255])
    s.sendto(r, ("255.255.255.255", 68))
