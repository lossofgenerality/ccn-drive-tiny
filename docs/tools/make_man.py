#!/usr/bin/env python3
"""Writes the CCN Drive Tiny manual pages, one Markdown file per function, into docs/man/.
(c) Computational Classnotes - CC BY-NC-SA 4.0
"""
import os

OUT = os.path.join(os.path.dirname(__file__), "..", "man")
LOGO = '<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">'
FOOT = "\n---\n© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026\n"
SECTIONS = {"1": "Commands and scripts", "3S": "Shell and PowerShell functions", "3W": "Wolfram Language functions",
            "5": "Files and formats", "7": "Web interface (DriveKernel)"}

P = []  # (file, name, section, summary, body)


def page(file, name, sec, summary, synopsis, description, args=None, returns=None, errors=None,
         files=None, examples=None, notes=None, see=None, source=None):
    b = [f"## NAME\n\n**{name}** — {summary}\n",
         "## SYNOPSIS\n\n```\n" + synopsis.strip("\n") + "\n```\n",
         "## DESCRIPTION\n\n" + description.strip() + "\n"]
    if args:
        b.append("## ARGUMENTS\n\n" + "\n".join(f"- **`{a}`**: {d}" for a, d in args) + "\n")
    if returns:
        b.append("## RETURN VALUE\n\n" + returns.strip() + "\n")
    if errors:
        b.append("## ERRORS\n\n" + "\n".join(f"- **{a}**: {d}" for a, d in errors) + "\n")
    if files:
        b.append("## FILES\n\n" + "\n".join(f"- `{a}`: {d}" for a, d in files) + "\n")
    if examples:
        b.append("## EXAMPLES\n\n" + examples.strip() + "\n")
    if notes:
        b.append("## NOTES\n\n" + notes.strip() + "\n")
    if source:
        b.append("## SOURCE\n\n" + source + "\n")
    if see:
        b.append("## SEE ALSO\n\n" + ", ".join(see) + "\n")
    P.append((file, name, sec, summary, "\n".join(b)))


SRC_K = "`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny)."
SRC_C = "`notebook_ccn.nb` cell 3 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 2."
SRC_M = "`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`)."
SRC_W = "`windows/ccn-drive-uploader.ps1` (GitHub ccn-drive-tiny; installed copy in `%LOCALAPPDATA%\\CCN Drive Tiny\\`)."

# ---------------- 7: the web interface ----------------
page("drivekernel-ping.md", "DriveKernel mode=ping", "7", "say whether DriveKernel is live",
     "POST https://www.wolframcloud.com/obj/ccn/DriveKernel   mode=ping\nGET  https://www.wolframcloud.com/obj/ccn/DriveKernel?mode=ping",
     """No key, no account. DriveKernel answers with its name and version. Used to check a release (runbook stage B) and that the kernel is reachable from outside.""",
     args=[("mode", "the string `ping`.")],
     returns="""JSON: `{"ok":true, "service":"DriveKernel", "version":"1.0a2"}`.""",
     examples="""```
curl -s -X POST https://www.wolframcloud.com/obj/ccn/DriveKernel --data-urlencode mode=ping
```
In Wolfram: `URLRead[HTTPRequest["https://www.wolframcloud.com/obj/ccn/DriveKernel", <|"Method" -> "POST", "Body" -> {"mode" -> "ping"}|>]]["Body"]`""",
     see=["drivekernel-put(7)", "driveHandle(3W)", "driveKernel(3W)"], source=SRC_K)

page("drivekernel-put.md", "DriveKernel mode=put", "7", "store one file in the customer's inbox",
     "POST https://www.wolframcloud.com/obj/ccn/DriveKernel\n     mode=put  id=<customer ID>  key=<customer key>  name=<file name>\n     sha256=<hex SHA-256 of the file>  data=<base64 of the file>\n(application/x-www-form-urlencoded or multipart/form-data)",
     """Checks, in order: the customer's ID and key (the key's SHA-256 against `Drive/customers`, and the customer active); that `data` is base64; the size (at most 10 485 760 bytes); that the SHA-256 of the decoded bytes equals `sha256`. Then stores the bytes unchanged at `Drive/inbox/<id>/<UTC yyyyMMdd-HHmmss>-<4 hex>/<name>` in account `ccn`, private with "Read" for `ccn2-insiders`; confirms that the stored file exists; gives the three folders above it "Read" for `ccn2-insiders`; answers with the address.

Each request is stored in its own new folder, so two uploads never overwrite each other. Nothing is read back, listed, replaced or deleted.""",
     args=[("mode", "`put`."),
           ("id", "the customer's ID: 1 to 40 characters, `a`–`z`, `0`–`9` and `-`, starting with a letter or digit."),
           ("key", "the customer's key, 64 hexadecimal characters; sent only in the request body, over HTTPS."),
           ("name", "the file's name, with sub-folders separated by `/`; made safe by driveSafeName(3W)."),
           ("sha256", "the file's SHA-256 in hexadecimal (either case)."),
           ("data", "the file's bytes in standard base64; empty for an empty file.")],
     returns="""On success: `{"ok":true, "stored":"Drive/inbox/…", "address":"https://www.wolframcloud.com/obj/ccn/Drive/inbox/…", "bytes":<n>, "sha256":"<hex>"}`. The JSON escapes `/` as `\\/`.""",
     errors=[("`{\"ok\":false, \"error\":\"refused\"}`", "unknown or stopped ID, or wrong key."),
             ("`\"data is not base64\"`", "`data` could not be decoded."),
             ("`\"too large\"`", "more than 10 485 760 bytes."),
             ("`\"sha256 does not match\"`", "the bytes received are not the file described: the transfer was damaged."),
             ("`\"not stored\"`", "the Cloud did not keep the file; nothing was stored."),
             ("`\"unknown mode\"`", "`mode` is neither `ping` nor `put`.")],
     examples="""```
printf 'hello\\n' > /tmp/h.txt
curl -s -X POST https://www.wolframcloud.com/obj/ccn/DriveKernel \\
  --data-urlencode mode=put --data-urlencode id=ccn-test-2 --data-urlencode key@keyfile \\
  --data-urlencode name=h.txt --data-urlencode sha256=$(shasum -a 256 /tmp/h.txt | cut -d' ' -f1) \\
  --data-urlencode "data=$(base64 < /tmp/h.txt)"
```""",
     notes="The uploaders send at most one file per request. A request of about 13.5 MB (10 MB in base64) has not yet been tried against the Cloud's request limit; files of a few MB are the intended use.",
     see=["drivekernel-ping(7)", "drivePut(3W)", "ccn-drive-uploader.sh(1)", "ccn-drive-uploader.ps1(1)"], source=SRC_K)

# ---------------- 3W: Wolfram, the kernel ----------------
page("drive-constants.md", "driveVersion, driveRoot, driveMaxBytes", "3W", "DriveKernel's fixed values",
     'driveVersion = "1.0a2"\ndriveRoot = "Drive"\ndriveMaxBytes = 10485760',
     """`driveVersion` is reported by `mode=ping`. `driveRoot` is the folder, in account `ccn`, that holds `customers` and `inbox`. `driveMaxBytes` is the largest file accepted (10 MiB); the uploaders use the same limit.""",
     see=["drivePut(3W)", "drivekernel-ping(7)"], source=SRC_K)

page("driveAccountQ.md", "driveAccountQ", "3W", "is this session signed in to ccn?",
     "driveAccountQ[]",
     """True if the session's Cloud account is `ccn`: the address of `CloudObject["DriveKernel"]` must begin `https://www.wolframcloud.com/obj/ccn/`. Every function that writes refuses when it is False (the account guard).""",
     returns="`True` or `False`.",
     examples='```wolfram\ndriveAccountQ[]   (* True only when signed in to ccn *)\n```',
     notes="`ccn2` addresses begin `…/obj/ccn2/`, which does not match `…/obj/ccn/`.",
     see=["ffDriveKernelSave(3W)", "driveAddCustomer(3W)", "driveSetActive(3W)"], source=SRC_K)

page("driveCustomers.md", "driveCustomers", "3W", "the customer list, as stored",
     "driveCustomers[]",
     """Reads the private object `Drive/customers` in account `ccn`. Each customer is `id -> <|"sha256" -> <hex SHA-256 of the key>, "active" -> True|False, "added" -> <ISO date-time, UTC>|>`. Keys themselves are never stored.""",
     returns="An `Association`; `<||>` if the object is missing or unreadable.",
     see=["driveKeyQ(3W)", "driveAddCustomer(3W)", "driveListCustomers(3W)"], source=SRC_K)

page("driveIdQ.md", "driveIdQ", "3W", "is this a valid customer ID?",
     "driveIdQ[id]",
     """True if `id` is a string of 1 to 40 characters from `a`–`z`, `0`–`9` and `-`, starting with a letter or digit (regular expression `[a-z0-9][a-z0-9-]{0,39}`). The ID becomes a folder name in the inbox, so nothing else is allowed.""",
     args=[("id", "any expression.")], returns="`True` or `False`.",
     examples='```wolfram\ndriveIdQ["sfx-ray"]  (* True *)\ndriveIdQ["Bad"]      (* False *)\ndriveIdQ["-x"]       (* False *)\n```',
     see=["driveKeyQ(3W)", "driveAddCustomer(3W)"], source=SRC_K)

page("driveKeyQ.md", "driveKeyQ", "3W", "does this key belong to this active customer?",
     "driveKeyQ[id, key]",
     """True when `id` is valid, `key` is a non-empty string, the customer exists and is active, and `Hash[key, "SHA256", "HexString"]` equals the stored SHA-256.""",
     args=[("id", "the customer ID."), ("key", "the key as sent.")], returns="`True` or `False`.",
     notes="A single wrong character, a space or a line break in the key gives False (DriveKernel answers \"refused\").",
     see=["driveCustomers(3W)", "drivePut(3W)"], source=SRC_K)

page("driveSafeName.md", "driveSafeName", "3W", "make a sent file name safe to store",
     "driveSafeName[name]",
     """Splits `name` at `/`; drops empty parts, `.` and `..` (so a name can never climb out of its folder); replaces `\\ : " < > | ?` and control characters with `_`; cuts each part to 100 characters; keeps at most 8 parts. Anything that is not a string, or nothing left, gives `file`.""",
     args=[("name", "the name as sent.")], returns="A string.",
     examples='```wolfram\ndriveSafeName["sub/../a:b?.txt"]  (* "sub/a_b_.txt" *)\ndriveSafeName["../../"]          (* "file" *)\ndriveSafeName["photo one.jpg"]   (* "photo one.jpg" *)\n```',
     see=["drivePut(3W)"], source=SRC_K)

page("driveStamp.md", "driveStamp", "3W", "the name of a new upload folder",
     "driveStamp[]",
     """The current time in UTC as `yyyyMMdd-HHmmss`, a hyphen, and 4 random hexadecimal digits, e.g. `20261202-224525-0f10`. One folder per upload; the digits keep two uploads in the same second apart.""",
     returns="A 20-character string.", see=["drivePut(3W)"], source=SRC_K)

page("driveFail.md", "driveFail", "3W", "DriveKernel's failure answer",
     "driveFail[msg]",
     """Builds the answer for a refused request.""",
     args=[("msg", "the reason, a string.")], returns='`<|"ok" -> False, "error" -> msg|>`.',
     see=["drivekernel-put(7)"], source=SRC_K)

page("driveShareFolders.md", "driveShareFolders", "3W", "let ccn2-insiders read these folders",
     "driveShareFolders[{dir1, dir2, …}]",
     """For each folder (a path in account `ccn`), sets its permissions to "Read" for the group `ccn2-insiders`, so `ccn2` can list it. Failures are silenced: a folder that cannot be shared does not stop an upload.""",
     args=[("dirs", "a list of folder paths, relative to `ccn`.")], returns="Nothing useful (`Null`).",
     notes="Added in 1.0a2 after the first test showed that \"Read\" on files alone does not let `ccn2` list them.",
     see=["driveShareAll(3W)", "drivePut(3W)"], source=SRC_K)

page("driveShareAll.md", "driveShareAll", "3W", "let ccn2-insiders read every inbox folder stored so far",
     "driveShareAll[]",
     """Finds `Drive/inbox`, each customer folder in it and each upload folder in those, and gives them all "Read" for `ccn2-insiders`. Run by ffDriveKernelSave(3W) at every release, so folders made by an earlier version become readable too.""",
     returns="The number of customer folders plus upload folders found (for example 3: `ccn-test` and its 2 upload folders, at the 1.0a2 release on 2 December 2026; 0 on a first-ever release).",
     see=["driveShareFolders(3W)", "ffDriveKernelSave(3W)"], source=SRC_K)

page("drivePut.md", "drivePut", "3W", "check and store one uploaded file",
     "drivePut[<|\"id\" -> …, \"key\" -> …, \"name\" -> …, \"sha256\" -> …, \"data\" -> …|>]",
     """The work behind `mode=put`. In order: driveKeyQ(3W); base64 decoding; the size against `driveMaxBytes`; the SHA-256; the folder from driveStamp(3W) and the name from driveSafeName(3W); `CloudExport` of the bytes (format `"Byte"`, or `"String"` for an empty file) with "Read" for `ccn2-insiders`; `FileExistsQ` on the result; driveShareFolders(3W) on the inbox, the customer's folder and the new folder.""",
     args=[("the association", "the request's fields, as given by APIFunction.")],
     returns='`<|"ok" -> True, "stored" -> path, "address" -> url, "bytes" -> n, "sha256" -> hex|>`, or driveFail(3W).',
     errors=[("refused", "driveKeyQ False."), ("data is not base64", "the data field is not standard base64."), ("too large", "more than driveMaxBytes after decoding."), ("sha256 does not match", "the decoded bytes are not the file the uploader described."), ("not stored", "CloudExport failed or the file does not exist afterwards.")],
     see=["drivekernel-put(7)", "driveHandle(3W)"], source=SRC_K)

page("driveHandle.md", "driveHandle", "3W", "dispatch a DriveKernel request by its mode",
     "driveHandle[assoc]",
     """`ping` → the service and version; `put` → drivePut(3W); anything else → `driveFail["unknown mode"]`.""",
     args=[("assoc", "the request's fields.")], returns="An association, turned into JSON by driveKernel(3W).",
     see=["driveKernel(3W)", "drivePut(3W)"], source=SRC_K)

page("driveKernel.md", "driveKernel", "3W", "the APIFunction deployed as DriveKernel",
     'driveKernel = APIFunction[{"mode" -> "String", "id" -> "String" -> "", "key" -> "String" -> "",\n  "name" -> "String" -> "", "sha256" -> "String" -> "", "data" -> "String" -> ""},\n  driveHandle[#] &, "JSON"]',
     """Declares the fields of a request (all strings; all but `mode` default to empty) and answers in JSON. Deployed public at `https://www.wolframcloud.com/obj/ccn/DriveKernel` by ffDriveKernelSave(3W); it runs with the owner's (`ccn`) rights, which is how it reads `Drive/customers` and writes the inbox.""",
     see=["drivekernel-ping(7)", "drivekernel-put(7)", "ffDriveKernelSave(3W)"], source=SRC_K)

page("ffDriveKernelSave.md", "ffDriveKernelSave", "3W", "release DriveKernel (owner, account ccn)",
     "ffDriveKernelSave[]",
     """The release. Refuses unless driveAccountQ(3W). Then saves each function to `AI/freeform/ff/drivekernel/<name>`, saves the bundle `AI/freeform/ff/drivekernel/DriveKernelBundle` (all values and functions, private), deploys driveKernel(3W) public at `DriveKernel`, and runs driveShareAll(3W).""",
     returns='`{<bundle address>, <DriveKernel address>, <number from driveShareAll>}`, or the string `"Refused: sign in to ccn first …"`.',
     examples='Expected on 2 December 2026:\n```\n{"https://www.wolframcloud.com/obj/ccn/AI/freeform/ff/drivekernel/DriveKernelBundle",\n "https://www.wolframcloud.com/obj/ccn/DriveKernel", 3}\n```',
     notes="Evaluated only by the owner, from a fresh `ff_drivekernel.nb`, signed in to `ccn`; Claude never releases. Releasing again replaces the kernel in place; uploads already stored are kept.",
     see=["driveShareAll(3W)", "drive-notebooks(5)"], source=SRC_K)

# ---------------- 3W: Wolfram, the owner's customer functions ----------------
page("driveAddCustomer.md", "driveAddCustomer", "3W", "make a customer and show its key once (owner, ccn)",
     "driveAddCustomer[id]",
     """Refuses unless signed in to `ccn`, unless `id` is valid (driveIdQ(3W)), and if the customer exists already. Makes a key of 32 random bytes (`GenerateSymmetricKey[]`), written as 64 hexadecimal characters; stores only its SHA-256, active, with the date, in `Drive/customers`; returns the ID and the key.""",
     args=[("id", "the new customer's ID.")],
     returns='`<|"id" -> id, "key" -> "<64 hex>"|>`, or a string beginning `"Refused: "`.',
     notes="The key is shown only here. Copy it, then close the notebook **without saving**. Give the customer the ID and the key by two different routes; never by chat.",
     examples='```wolfram\ndriveAddCustomer["ccn-test-2"]\n```',
     see=["driveSetActive(3W)", "driveListCustomers(3W)", "drive-notebooks(5)"], source=SRC_C)

page("driveSetActive.md", "driveSetActive", "3W", "stop or restart a customer (owner, ccn)",
     "driveSetActive[id, True | False]",
     """Sets the customer's `active` flag in `Drive/customers`. With False, DriveKernel answers "refused" at once; the customer's drive keeps the files waiting and sends them if the customer is made active again.""",
     args=[("id", "an existing customer's ID."), ("flag", "`True` or `False`.")],
     returns="`{id, flag}`, or a string beginning `\"Refused: \"`.",
     examples='```wolfram\ndriveSetActive["ccn-test", False]   (* the test key was in the chat *)\n```',
     see=["driveAddCustomer(3W)", "driveListCustomers(3W)"], source=SRC_C)

page("driveListCustomers.md", "driveListCustomers", "3W", "list customers, never keys",
     "driveListCustomers[]",
     """Lists each customer's ID, whether active, and when added.""",
     returns='`{{id, active, added}, …}`, e.g. `{{"ccn-test", True, "2026-12-02T20:27:22"}}`.',
     see=["driveAddCustomer(3W)"], source=SRC_C)

# ---------------- 1: commands and scripts ----------------
page("install.sh.md", "install.sh, Install CCN Drive.command", "1", "install CCN Drive on a Mac",
     "bash macos/install.sh\n(or double-click  Install CCN Drive.command  in Finder)",
     """Asks for the customer ID and key (the key is not shown), unless a configuration exists already, which is kept. Makes the disk image `CCN Drive.sparsebundle` (APFS, grows to at most 2 GB) with the volume name "CCN Drive" and mounts it; copies the uploader; writes and loads the LaunchAgent `com.compclassnotes.drive-tiny` (runs at sign-in, restarted if it stops). No administrator rights.""",
     files=[("~/Library/Application Support/CCN Drive Tiny/config", "`DRIVE_URL`, `DRIVE_ID` (mode 600)."),
            ("~/Library/Application Support/CCN Drive Tiny/key", "the key alone, no newline (mode 600)."),
            ("~/Library/Application Support/CCN Drive Tiny/CCN Drive.sparsebundle", "the drive."),
            ("~/Library/Application Support/CCN Drive Tiny/ccn-drive-uploader.sh", "the installed uploader."),
            ("~/Library/LaunchAgents/com.compclassnotes.drive-tiny.plist", "starts the uploader at sign-in.")],
     examples='Expected:\n```\nMade the volume CCN Drive (grows as needed, at most 2 GB).\n\nDone. "CCN Drive" is in Finder\'s sidebar and in every Save dialogue.\n```',
     notes="Running it again installs a new uploader and restarts it, keeping the ID and key.",
     see=["ccn-drive-uploader.sh(1)", "install.ps1(1)"], source="`macos/install.sh`; `Install CCN Drive.command` (in `noor/ccn-drive-tiny/`).")

page("ccn-drive-uploader.sh.md", "ccn-drive-uploader.sh", "1", "the macOS uploader",
     "ccn-drive-uploader.sh            (run by launchd)\nONCE=1 SKIP_MOUNT=1 CCN_DRIVE_APP=<dir> CCN_DRIVE_LOG=<file> bash ccn-drive-uploader.sh   (tests)",
     """Reads the configuration and the key; every `POLL_SECONDS` (5) mounts the drive if needed (ensure_volume(3S)) and runs one_pass(3S): each file not in `Uploaded` or `Too large`, not hidden, not an Office lock file (`~$…`) and not a partial download (`.tmp`, `.part`, `.crdownload`), unchanged for `SETTLE_SECONDS` (5), is sent (upload(3S)) and moved to `Uploaded` on success, with the address in the log.""",
     args=[("ONCE=1", "one pass, then exit (tests)."), ("SKIP_MOUNT=1", "do not attach the disk image (tests)."),
           ("CCN_DRIVE_APP", "the settings folder (default `~/Library/Application Support/CCN Drive Tiny`)."),
           ("CCN_DRIVE_LOG", "the log (default `~/Library/Logs/CCN Drive Tiny.log`)."),
           ("config: VOLUME, IMAGE, MAX_BYTES, SETTLE_SECONDS, POLL_SECONDS", "optional overrides.")],
     files=[("~/Library/Logs/CCN Drive Tiny.log", "`started …`, `uploaded: <name> -> <address>`, `not uploaded yet (will retry): …`, `too large …`.")],
     examples='```\ntail -n 3 ~/Library/Logs/CCN\\ Drive\\ Tiny.log\n```',
     see=["one_pass(3S)", "upload(3S)", "install.sh(1)", "drivekernel-put(7)"], source=SRC_M)

page("install.ps1.md", "install.cmd, install.ps1", "1", "install CCN Drive on Windows",
     "double-click  windows\\install.cmd\n(runs: powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1)",
     """Asks for the ID and key (hidden), unless `config.json` exists; picks the first free drive letter of `K J L M N P … Z`; writes `config.json` readable by the user only (`icacls`); copies the uploader; names the drive "CCN Drive" in File Explorer (HKCU); puts a hidden-window shortcut "CCN Drive Tiny" in the user's Startup folder and starts it. No administrator rights.""",
     files=[("%LOCALAPPDATA%\\CCN Drive Tiny\\config.json", "`url`, `id`, `key`, `letter` (optional `maxBytes`, `settleSeconds`, `pollSeconds`)."),
            ("%LOCALAPPDATA%\\CCN Drive Tiny\\Drive\\", "the folder shown as the drive."),
            ("%APPDATA%\\Microsoft\\Windows\\Start Menu\\Programs\\Startup\\CCN Drive Tiny.lnk", "starts the uploader at sign-in.")],
     notes="Not yet tried on a Windows PC (2 December 2026).",
     see=["ccn-drive-uploader.ps1(1)", "install.sh(1)"], source="`windows/install.cmd`, `windows/install.ps1`.")

page("ccn-drive-uploader.ps1.md", "ccn-drive-uploader.ps1", "1", "the Windows uploader",
     "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ccn-drive-uploader.ps1 [-Once]",
     """Windows PowerShell 5.1. One instance at a time (mutex `Local\\CCNDriveTiny`). Every `pollSeconds` (5): Initialize-Drive(3S), then Invoke-Pass(3S). TLS 1.2.""",
     args=[("-Once", "one pass, then exit."), ("CCN_DRIVE_APP", "environment: the settings folder.")],
     files=[("%LOCALAPPDATA%\\CCN Drive Tiny\\CCN Drive Tiny.log", "as on the Mac.")],
     notes="Not yet run on a Windows PC.",
     see=["Invoke-Pass(3S)", "install.ps1(1)"], source=SRC_W)

page("mock_drivekernel.py.md", "mock_drivekernel.py", "1", "a stand-in DriveKernel for tests",
     "python3 tests/mock_drivekernel.py <store folder> [port]",
     """Serves `mode=ping` and `mode=put` on `127.0.0.1:<port>` (8765) like DriveKernel: customer `test-customer` with key `test-key`, the same checks, files written under the store folder, the address returned, `/` escaped as `\\/` like the Cloud.""",
     see=["test_macos_uploader.sh(1)"], source="`tests/mock_drivekernel.py`.")

page("test_macos_uploader.sh.md", "test_macos_uploader.sh", "1", "test the macOS uploader",
     "bash tests/test_macos_uploader.sh",
     """Runs the uploader once against mock_drivekernel.py(1) in a temporary folder and checks 10 things: a file stored identically and moved; sub-folders kept; a file over the limit moved to `Too large`; the address logged; hidden and lock files left; a file still being written waits, then goes; no overwrite in `Uploaded`; a wrong key refused and the file kept.""",
     returns="Exit 0 and `passed 10, failed 0` (2 December 2026).",
     see=["mock_drivekernel.py(1)", "ccn-drive-uploader.sh(1)"], source="`tests/test_macos_uploader.sh`.")

# ---------------- 3S: shell functions ----------------
for nm, syn, desc, ret in [
    ("log", "log <text …>", "Appends one line, `yyyy-MM-dd HH:mm:ss  <text>`, to the log.", "Nothing."),
    ("file_size", "file_size <path>", "The file's size in bytes (`stat -f %z` on macOS, `stat -c %s` on Linux for the tests).", "Prints the number."),
    ("file_mtime", "file_mtime <path>", "The file's modification time in seconds since 1970 (`stat -f %m`; Linux `stat -c %Y`).", "Prints the number."),
    ("sha256_of", "sha256_of <path>", "The file's SHA-256 in lower-case hexadecimal (`shasum -a 256`, or `sha256sum`).", "Prints the hash."),
    ("b64_of", "b64_of <path>", "The file in standard base64 on one line (`base64`, newlines removed).", "Prints the text."),
    ("ensure_volume", "ensure_volume", "Attaches the disk image if `/Volumes/CCN Drive` is not mounted (unless `SKIP_MOUNT=1`); makes `Uploaded` and `Too large` if missing.", "Status 0 if the volume is there, 1 if not (the pass is skipped)."),
    ("destination", "destination <folder> <relative path>", "The place a file goes inside `Uploaded` or `Too large`, keeping its sub-folders; if a file of that name is there already, the time `yyyyMMdd-HHmmss` is added before the extension, so nothing is overwritten. Makes the sub-folders.", "Prints the path."),
    ("upload", "upload <full path> <relative path>", "Sends one file: POST to `DRIVE_URL` with `mode=put`, `id`, the key read from the key file (`key@file`, never on a command line), `name`, `sha256`, and the base64 data from standard input (`data@-`); time limit 180 s.", "Prints DriveKernel's reply (or curl's error)."),
    ("one_pass", "one_pass", "Looks at every file on the volume (see ccn-drive-uploader.sh(1) for what is left alone). Skips a file changed in the last `SETTLE_SECONDS`; moves a file over `MAX_BYTES` to `Too large`; otherwise uploads it; on `\"ok\": true` moves it to `Uploaded` and logs `uploaded: <name> -> <address>` (with `\\/` turned into `/`); otherwise logs `not uploaded yet (will retry)` and leaves it.", "Nothing."),
]:
    page(f"{nm}.md", nm, "3S", desc.split(".")[0].split(";")[0][:70].rstrip(" (") if False else {
        "log": "write a line to the uploader's log", "file_size": "a file's size", "file_mtime": "a file's modification time",
        "sha256_of": "a file's SHA-256", "b64_of": "a file in base64", "ensure_volume": "make sure CCN Drive is mounted",
        "destination": "where a sent file goes, without overwriting", "upload": "send one file to DriveKernel",
        "one_pass": "one look at the drive"}[nm],
        syn, desc, returns=ret, see=["ccn-drive-uploader.sh(1)"], source=SRC_M)

for nm, syn, summ, desc, ret in [
    ("Write-Log", "Write-Log <text>", "write a line to the uploader's log", "Appends `yyyy-MM-dd HH:mm:ss  <text>` to the log, in UTF-8.", "Nothing."),
    ("Initialize-Drive", "Initialize-Drive", "make the drive folder and its drive letter", "Makes `Drive`, `Drive\\Uploaded` and `Drive\\Too large` if missing; if the drive letter is not present, gives it to the folder with `subst.exe` and logs it.", "Nothing."),
    ("Get-Destination", "Get-Destination <folder> <relative path>", "where a sent file goes, without overwriting", "As destination(3S): keeps sub-folders; adds the time before the extension if the name is taken; makes the folders.", "The path."),
    ("Test-Free", "Test-Free <path>", "is the file closed by every other program?", "Opens the file for reading with no sharing; if that fails, another program still has it open.", "`$true` or `$false`."),
    ("Invoke-Pass", "Invoke-Pass", "one look at the drive", "Lists every file under the drive folder except `Uploaded`, `Too large`, hidden files, names beginning `.` or `~$`, and `.tmp`, `.part`, `.crdownload`, and files changed in the last `settleSeconds`. For each: skips it if open (Test-Free(3S)); moves it to `Too large` if over `maxBytes`; else reads it, computes its SHA-256, posts `mode=put` with the base64 data (`Invoke-RestMethod`, 180 s); on `ok` moves it to `Uploaded` and logs the address; otherwise logs and leaves it.", "Nothing."),
]:
    page(f"{nm}.md", nm, "3S", summ, syn, desc, returns=ret, see=["ccn-drive-uploader.ps1(1)"], source=SRC_W)

# ---------------- 5: files ----------------
page("drive-notebooks.md", "ff_drivekernel.nb, notebook_ccn.nb", "5", "the owner's Wolfram notebooks",
     "/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/ff_drivekernel.nb   (account ccn)\n/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/notebook_ccn.nb    (account ccn)",
     """`ff_drivekernel.nb`: one Input cell, `(*1*)`, with the id comment, the header, every definition, ffDriveKernelSave(3W) and its call. Made by the Mac's front end with every cloud function blocked; checked to parse to exactly the code in `kernel/drivekernel-code.md`.

`notebook_ccn.nb`: five numbered steps: (1) the account; (2) DriveKernel's ping, as a stranger; (3) the bundle loaded and the three customer functions defined; (4) driveAddCustomer(3W) — **writes, shows the key once**; (5) driveListCustomers(3W). Close it without saving.""",
     see=["ffDriveKernelSave(3W)", "driveAddCustomer(3W)"], source="Copies in GitHub ccn-drive-tiny `kernel/`.")

page("drive-storage.md", "Drive/customers, Drive/inbox", "5", "what DriveKernel keeps in account ccn",
     "https://www.wolframcloud.com/obj/ccn/Drive/customers\nhttps://www.wolframcloud.com/obj/ccn/Drive/inbox/<id>/<yyyyMMdd-HHmmss>-<4 hex>/<name>",
     """`Drive/customers`: private; an association `id -> <|"sha256", "active", "added"|>`. `Drive/inbox/…`: each uploaded file, byte for byte; the file and its folders private with "Read" for `ccn2-insiders`.""",
     examples='From `ccn2`:\n```wolfram\nCloudObjects["https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test"]\n```',
     see=["drivePut(3W)", "driveCustomers(3W)"], source="Written by DriveKernel and by driveAddCustomer(3W).")

# ---------------- write ----------------
import re, subprocess
os.makedirs(OUT, exist_ok=True)
order = {"7": 0, "3W": 1, "1": 2, "3S": 3, "5": 4}
P.sort(key=lambda p: (order[p[2]], p[1].lower()))
STEM = {f[:-3].lower(): f[:-3] for f, *_ in P}
STEM.update({"drivekernel": "driveKernel"})
REF = re.compile(r"\b([A-Za-z][A-Za-z0-9_.\-]*)\((1|3W|3S|5|7)\)")


def linkify(text, mode):
    """mode: md (links to .md), pdf (to .pdf), anchor (#stem), plain (bold, no link)."""
    def rep(m):
        stem = STEM.get(m.group(1).lower())
        label = f"{m.group(1)}({m.group(2)})"
        if not stem or mode == "plain":
            return f"**{label}**" if stem else label
        target = {"md": f"{stem}.md", "pdf": f"{stem}.pdf", "html": f"{stem}.html", "anchor": f"#{stem}"}[mode]
        return f"[{label}]({target})"
    out, inside = [], False
    for line in text.split("\n"):          # never inside code blocks
        if line.startswith("```"):
            inside = not inside
            out.append(line)
            continue
        out.append(line if inside else REF.sub(rep, line))
    return "\n".join(out)


def headline(name, sec):
    t = name.split(",")[0].split(" ")[0].upper()
    return t, f'<div class="manhead"><span>{t}({sec})</span><span>CCN Drive Tiny Manual</span><span>{t}({sec})</span></div>'


def footline(name, sec):
    t = name.split(",")[0].split(" ")[0].upper()
    return f'<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>{t}({sec})</span></div>'


pages_md, pages_pdf, pages_all = {}, {}, []
for file, name, sec, summ, body in P:
    stem = file[:-3]
    t, head = headline(stem, sec)
    for mode, store in (("md", pages_md), ("pdf", pages_pdf)):
        store[stem] = f"{LOGO}\n\n{head}\n\n{linkify(body, mode)}\n{footline(stem, sec)}\n{FOOT}"
    pages_all.append(f'<a id="{stem}"></a>\n\n{LOGO}\n\n{head}\n\n{linkify(body, "anchor")}\n{footline(stem, sec)}\n')
    with open(os.path.join(OUT, file), "w") as f:
        f.write(pages_md[stem])

os.makedirs(os.path.join(OUT, "html-src"), exist_ok=True)
for file, name, sec, summ, body in P:
    stem = file[:-3]
    t, head = headline(stem, sec)
    with open(os.path.join(OUT, "html-src", stem + ".md"), "w") as f:
        f.write(f'<p class="nav"><a href="index.html">CCN Drive Tiny manual</a></p>\n\n{LOGO.replace("../", "../../")}\n\n{head}\n\n{linkify(body, "html")}\n{footline(stem, sec)}\n{FOOT}')
os.makedirs(os.path.join(OUT, "pdf-src"), exist_ok=True)
for stem, text in pages_pdf.items():
    with open(os.path.join(OUT, "pdf-src", stem + ".md"), "w") as f:
        f.write(text.replace("../ccn-brand-stacked.png", "../../ccn-brand-stacked.png"))


def index(mode):
    pass
    lines = [LOGO, "", '<div class="manhead"><span>INTRO(0)</span><span>CCN Drive Tiny Manual</span><span>INTRO(0)</span></div>', "",
             "## NAME", "", "**CCN Drive Tiny manual** — one page per function, script, web call and file, in the style of the Unix manual pages.", "",
             "## SECTIONS", ""]
    for sec in ["7", "3W", "1", "3S", "5"]:
        lines.append(f"### Section {sec}: {SECTIONS[sec]}\n")
        for file, name, s, summ, body in P:
            if s == sec:
                stem = file[:-3]
                target = {"md": f"{stem}.md", "html": f"{stem}.html"}.get(mode, f"#{stem}")
                lines.append(f"- [{name}({sec})]({target}) — {summ}")
        lines.append("")
    lines += ["## READING THEM IN A TERMINAL", "", "The same pages in Linux man format are in `docs/man/roff/`:", "",
              "```", "man -M docs/man/roff drivePut          # or: man docs/man/roff/man3/drivePut.3w", "man -M docs/man/roff -k drive         # needs: mandb docs/man/roff", "```", ""]
    return "\n".join(lines)


with open(os.path.join(OUT, "html-src", "index.md"), "w") as f:
    f.write(index("html").replace("../ccn-brand-stacked.png", "../../ccn-brand-stacked.png") + FOOT)
with open(os.path.join(OUT, "index.md"), "w") as f:
    f.write(index("md") + FOOT)
with open(os.path.join(OUT, "all.md.src"), "w") as f:
    f.write('<a id="index"></a>\n\n' + index("anchor") + "\n" +
            "".join('\n\n<div style="page-break-before: always"></div>\n\n' + p for p in pages_all) + FOOT)

# Linux man (roff) pages: docs/man/roff/man<1|3|5|7>/<name>.<sec>
ROFF = os.path.join(OUT, "roff")
for file, name, sec, summ, body in P:
    stem = file[:-3]
    d = os.path.join(ROFF, "man" + sec[0])
    os.makedirs(d, exist_ok=True)
    src = re.sub(r"(?m)^## ", "# ", linkify(body, "plain") + "\n## COPYRIGHT\n\n© Computational Classnotes · CC BY-NC-SA 4.0\n")
    title = stem
    out = os.path.join(d, f"{stem}.{sec.lower()}")
    subprocess.run(["pandoc", "-f", "markdown-yaml_metadata_block-multiline_tables-simple_tables", "-s", "-t", "man",
                    "-M", f"title={title}", "-M", f"section={sec}", "-M", "header=CCN Drive Tiny Manual",
                    "-M", "footer=CCN Drive Tiny 1.0a2", "-M", "date=2 December 2026", "-o", out], input=src.encode(), check=True)
    roff = re.sub(r'\.ie "\\f\[CB\]x.*?\.el \\\{\\\n.*?\.\\\}\n', ". ftr V B\n. ftr VI BI\n. ftr VB B\n. ftr VBI BI\n", open(out).read(), flags=re.S)
    roff = roff.replace("\\f[C]\n", "\\f[R]\n")   # code blocks: plain font (terminals have no constant-width face)
    open(out, "w").write(roff)
print(len(P), "pages")
