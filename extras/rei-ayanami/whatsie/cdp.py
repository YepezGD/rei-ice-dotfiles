#!/usr/bin/env python3
"""Minimal Chrome DevTools Protocol client (stdlib only)."""
import base64, hashlib, json, os, socket, struct, sys, time, urllib.request


def http_json(path):
    with urllib.request.urlopen("http://127.0.0.1:9222" + path, timeout=5) as r:
        return json.load(r)


def pick_target(match="web.whatsapp.com"):
    for t in http_json("/json/list"):
        if t.get("type") == "page" and match in t.get("url", ""):
            return t
    return None


class WS:
    def __init__(self, url):
        assert url.startswith("ws://")
        rest = url[5:]
        hostport, path = rest.split("/", 1)
        path = "/" + path
        host, port = (hostport.split(":") + ["80"])[:2]
        self.sock = socket.create_connection((host, int(port)), timeout=20)
        key = base64.b64encode(os.urandom(16)).decode()
        req = (
            f"GET {path} HTTP/1.1\r\nHost: {hostport}\r\nUpgrade: websocket\r\n"
            f"Connection: Upgrade\r\nSec-WebSocket-Key: {key}\r\n"
            "Sec-WebSocket-Version: 13\r\n\r\n"
        )
        self.sock.sendall(req.encode())
        buf = b""
        while b"\r\n\r\n" not in buf:
            chunk = self.sock.recv(4096)
            if not chunk:
                raise RuntimeError("handshake failed")
            buf += chunk
        head, self.buf = buf.split(b"\r\n\r\n", 1)
        if b"101" not in head.split(b"\r\n")[0]:
            raise RuntimeError(head.decode(errors="replace"))
        self.msgid = 0

    def send(self, payload):
        data = json.dumps(payload).encode()
        header = bytearray([0x81])
        n = len(data)
        if n < 126:
            header.append(0x80 | n)
        elif n < 65536:
            header.append(0x80 | 126)
            header += struct.pack(">H", n)
        else:
            header.append(0x80 | 127)
            header += struct.pack(">Q", n)
        mask = os.urandom(4)
        header += mask
        masked = bytes(b ^ mask[i % 4] for i, b in enumerate(data))
        self.sock.sendall(bytes(header) + masked)

    def _read(self, n):
        while len(self.buf) < n:
            chunk = self.sock.recv(65536)
            if not chunk:
                raise RuntimeError("connection closed")
            self.buf += chunk
        out, self.buf = self.buf[:n], self.buf[n:]
        return out

    def recv(self):
        while True:
            b1, b2 = self._read(2)
            opcode = b1 & 0x0F
            ln = b2 & 0x7F
            if ln == 126:
                ln = struct.unpack(">H", self._read(2))[0]
            elif ln == 127:
                ln = struct.unpack(">Q", self._read(8))[0]
            payload = self._read(ln)
            if opcode == 0x9:  # ping
                self._send_pong(payload)
                continue
            if opcode == 0x8:
                raise RuntimeError("websocket closed")
            if opcode in (0x1, 0x2):
                return json.loads(payload.decode())

    def _send_pong(self, payload):
        header = bytearray([0x8A])
        n = len(payload)
        header.append(0x80 | n)
        mask = os.urandom(4)
        header += mask
        self.sock.sendall(bytes(header) + bytes(b ^ mask[i % 4] for i, b in enumerate(payload)))

    def call(self, method, params=None, timeout=30):
        self.msgid += 1
        mid = self.msgid
        self.send({"id": mid, "method": method, "params": params or {}})
        deadline = time.time() + timeout
        while time.time() < deadline:
            msg = self.recv()
            if msg.get("id") == mid:
                if "error" in msg:
                    raise RuntimeError(json.dumps(msg["error"]))
                return msg.get("result", {})
        raise TimeoutError(method)


def main():
    expr_path = sys.argv[1]
    with open(expr_path) as f:
        expr = f.read()
    t = pick_target()
    if not t:
        print("no target", file=sys.stderr)
        return 1
    ws = WS(t["webSocketDebuggerUrl"])
    res = ws.call("Runtime.evaluate", {
        "expression": expr,
        "returnByValue": True,
        "awaitPromise": True,
        "userGesture": True,
    })
    out = res.get("result", {})
    if "value" in out:
        v = out["value"]
        print(v if isinstance(v, str) else json.dumps(v, indent=1, ensure_ascii=False))
    else:
        print(json.dumps(res, indent=1, ensure_ascii=False)[:4000])
    return 0


if __name__ == "__main__":
    sys.exit(main())
