#!/usr/bin/env python3
"""A stand-in for DriveKernel, for testing the uploaders without the CCN Cloud.
Accepts POST mode=ping|put like the real kernel, checks the key, size and SHA-256, and stores
files under the folder given as the first argument. Port: second argument (default 8765).
(c) Computational Classnotes - CC BY-NC-SA 4.0
"""
import base64, hashlib, json, os, sys, urllib.parse
from http.server import BaseHTTPRequestHandler, HTTPServer

STORE = sys.argv[1]
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
CUSTOMERS = {"test-customer": hashlib.sha256(b"test-key").hexdigest()}
MAX = 10 * 1024 * 1024


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def reply(self, obj):
        body = json.dumps(obj).replace("/", "\\/").encode()   # escaped like the Wolfram Cloud
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(n)
        ctype = self.headers.get("Content-Type", "")
        if ctype.startswith("multipart/form-data"):
            import email.parser, email.policy
            msg = email.parser.BytesParser(policy=email.policy.HTTP).parsebytes(b"Content-Type: " + ctype.encode() + b"\r\n\r\n" + raw)
            form = {part.get_param("name", header="content-disposition"): part.get_payload(decode=True).decode("utf-8") for part in msg.iter_parts()}
        elif n > 2_000_000:
            # like the Wolfram Cloud (found 11 December 2026): a url-encoded body this large arrives without its fields
            form = {}
        else:
            form = {k: v[0] for k, v in urllib.parse.parse_qs(raw.decode(), keep_blank_values=True).items()}
        mode = form.get("mode")
        if mode == "ping":
            return self.reply({"ok": True, "service": "DriveKernel", "version": "mock"})
        if mode is None:
            return self.reply({"Success": False, "Failure": "The API could not be evaluated because there is no input for fields: \"mode\"."})
        if mode != "put":
            return self.reply({"ok": False, "error": "unknown mode"})
        cid, key = form.get("id", ""), form.get("key", "")
        if CUSTOMERS.get(cid) != hashlib.sha256(key.encode()).hexdigest():
            return self.reply({"ok": False, "error": "refused"})
        try:
            data = base64.b64decode(form.get("data", ""), validate=True)
        except Exception:
            return self.reply({"ok": False, "error": "data is not base64"})
        if len(data) > MAX:
            return self.reply({"ok": False, "error": "too large"})
        if hashlib.sha256(data).hexdigest() != form.get("sha256", "").lower():
            return self.reply({"ok": False, "error": "sha256 does not match"})
        name = "/".join(p for p in form.get("name", "file").split("/") if p not in ("", ".", ".."))
        path = os.path.join(STORE, cid, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as fh:
            fh.write(data)
        self.reply({"ok": True, "stored": f"Drive/inbox/{cid}/{name}", "address": f"https://www.wolframcloud.com/obj/ccn/Drive/inbox/{cid}/{name}", "bytes": len(data)})


HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
