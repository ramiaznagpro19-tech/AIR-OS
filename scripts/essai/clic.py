"""Vrai clic de souris dans QEMU : clic.py socket_qmp X_Y (ecran 1280x720)"""
import json
import socket
import sys
import time

s = socket.socket(socket.AF_UNIX)
s.connect(sys.argv[1])
f = s.makefile("rw")
f.readline()


def envoyer(cmd, **a):
    f.write(json.dumps({"execute": cmd, "arguments": a} if a else {"execute": cmd}) + "\n")
    f.flush()
    while "return" not in (r := json.loads(f.readline())):
        if "error" in r:
            sys.exit(str(r))


envoyer("qmp_capabilities")
x, y = (int(v) for v in sys.argv[2].split("_"))
axes = [{"type": "abs", "data": {"axis": n, "value": v}} for n, v in (("x", x * 32767 // 1280), ("y", y * 32767 // 720))]
envoyer("input-send-event", events=axes)
time.sleep(.3)
for bas in (True, False):
    envoyer("input-send-event", events=[{"type": "btn", "data": {"down": bas, "button": "left"}}])
    time.sleep(.1)
