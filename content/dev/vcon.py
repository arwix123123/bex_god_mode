"""Minimal VConsole2 client: sends commands to Dota 2 (-netconport) and prints PRNT output.
usage: python vcon.py [--wait SEC] [--filter TEXT] [--hex] cmd1 cmd2 ...
"""
import socket, struct, sys, time
sys.stdout.reconfigure(encoding="utf-8", errors="replace")

args = sys.argv[1:]
wait, flt, dump_hex = 2.0, None, False
cmds = []
i = 0
while i < len(args):
    if args[i] == "--wait": wait = float(args[i + 1]); i += 2
    elif args[i] == "--filter": flt = args[i + 1]; i += 2
    elif args[i] == "--hex": dump_hex = True; i += 1
    else: cmds.append(args[i]); i += 1

s = socket.create_connection(("127.0.0.1", 29000), timeout=5)
s.settimeout(0.2)
buf = b""
version = None

def read_packets(duration):
    global buf, version
    end = time.time() + duration
    while time.time() < end:
        try:
            chunk = s.recv(65536)
            if not chunk: break
            buf += chunk
        except socket.timeout:
            pass
        while len(buf) >= 12:
            ptype = buf[0:4]
            ver = buf[4:6]
            length = struct.unpack(">I", buf[6:10])[0]
            if length < 12 or len(buf) < length: break
            payload = buf[12:length]
            buf = buf[length:]
            if version is None: version = ver
            if dump_hex: print(ptype, ver.hex(), length, payload[:40].hex())
            if ptype == b"PRNT" and not quiet:
                # PRNT payload: channel id (4) + misc (24) + text, null terminated
                text = payload[28:].split(b"\x00")[0].decode("utf-8", "replace")
                if flt is None or flt in text:
                    sys.stdout.write(text if text.endswith("\n") else text + "\n")

quiet = True
read_packets(2.5)  # swallow initial AINF/CHAN/backlog
quiet = False
for c in cmds:
    payload = c.encode("utf-8") + b"\x00"
    pkt = b"CMND" + b"\x00\xd4" + struct.pack(">I", len(payload) + 12) + b"\x00\x00" + payload
    s.sendall(pkt)
    read_packets(0.15)
read_packets(wait)
s.close()

