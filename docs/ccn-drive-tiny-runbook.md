<img src="ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny: the complete process, from the beginning to the end

*Version 1.0a2. Written 2 December 2026, 23:05 (Dublin), by Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory, for Dara O Shayda. It records how CCN Drive Tiny came about, how it was built, released, installed and tested on 2 December 2026, and gives every step needed to repeat the whole process and confirm that everything is set correctly. Repository: GitHub ccn-drive-tiny. Working folder on the Mac: `/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/`.*

---

## 1. What CCN Drive Tiny is

1.1. **A drive that only takes files in.** On a customer's Mac or Windows PC it appears to every application as an ordinary local drive, **"CCN Drive"**. Each file saved on it is sent over the internet (HTTPS) to the CCN Cloud, account **`ccn`**, and is then moved to the drive's **`Uploaded`** folder. Nothing is retrieved; nothing is deleted.

1.2. **The three parts:**

| Part | Where | What it does |
|---|---|---|
| **The drive** | Mac: a disk image mounted as the volume "CCN Drive". Windows: a folder given a drive letter (`K:` if free) | Looks like a local drive to applications |
| **The uploader** | Mac: `ccn-drive-uploader.sh`, started at sign-in. Windows: `ccn-drive-uploader.ps1`, started at sign-in | Every 5 seconds sends each finished file, then moves it to `Uploaded` |
| **DriveKernel** | `https://www.wolframcloud.com/obj/ccn/DriveKernel`, account `ccn` | Checks the customer's ID and key, the size and the SHA-256, stores the file, answers with its address |

1.3. **Where files land:** `https://www.wolframcloud.com/obj/ccn/Drive/inbox/<customer ID>/<UTC time>-<4 hex>/<file name>`, private; the files and their folders are readable only by the group **`ccn2-insiders`**, so CCN lists and reads them from **`ccn2`**, and nobody else can.

1.4. **Limits:** at most 10 MB a file (a larger one is moved to **`Too large`** and stays there); without internet, files wait on the drive and go later.

## 2. How we arrived at it (29 November to 2 December 2026)

2.1. **29 November:** the owner asked how to test Samba on the Mac and whether Hikari could reach files on Samba drives. Samba was tested in the cloud workspace; the Mac shell was not granted. A Samba drive can be reached once the Mac mounts it under `/Volumes/` and the owner grants that folder.
2.2. **30 November:** SMB must never face the internet; the aim narrowed to **sharing files with people outside and receiving theirs, open source only**; a Nextcloud All-in-One plan was written (`samba/aio-external-interfaces-plan.md`, GitHub ccn-hoshino-and-colleagues) and sent to Wayne.
2.3. **1 December:** Wayne indicated issues with Samba; it will most probably not be used.
2.4. **2 December, 19:08 to 19:20:** the owner asked for a drive for Windows and Mac that only takes files in and uploads them to the CCN Cloud. Decisions, one by one:
   2.4.1. **No WebDAV:** Windows' WebClient (WebDAV) service has been deprecated since November 2023 (off by default in Windows 11; not installed by default on Windows Server 2025).
   2.4.2. **No LAN:** everything goes across the internet.
   2.4.3. **It must look like a local drive to applications:** a Windows drive letter (`subst`) and a macOS disk-image volume; no drivers.
   2.4.4. **Files are small:** a couple of MB; limit set at 10 MB.
   2.4.5. **For customers outside, so account `ccn`** (`common/cloud-accounts.md`: people outside reach only `ccn`).
   2.4.6. **Repository:** GitHub ccn-drive-tiny.

## 3. What is needed before starting

3.1. **Accounts:** `ccn` (outside) and `ccn2` (inside, the usual state), and the group **`ccn2-insiders`** in `ccn` (made on 28 November 2026).
3.2. **The mode rule:** every step names the account it runs in. Sign in, run, and sign back in to `ccn2`. Hikari never signs in, never switches, and never writes or deletes in the Cloud.
3.3. **On the Mac:** Wolfram (desktop), signed in to `ccn2`; the Seagate Portable Drive connected.
3.4. **The files, in `/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/`** (and in GitHub ccn-drive-tiny):

| File | Purpose | Account |
|---|---|---|
| `ff_drivekernel.nb` | Releases DriveKernel (one cell, numbered `(*1*)`) | `ccn` |
| `notebook_ccn.nb` | Checks the account and the kernel; makes a customer; **shows the key once** | `ccn` |
| `Install CCN Drive.command` | Double-click installer for the Mac (runs `macos/install.sh`) | none |
| `macos/install.sh`, `macos/ccn-drive-uploader.sh` | The Mac installer and uploader | none |
| `windows/install.cmd`, `windows/install.ps1`, `windows/ccn-drive-uploader.ps1` | The Windows installer and uploader | none |
| `README.md` | The short description | none |

3.5. **In GitHub ccn-drive-tiny also:** `kernel/drivekernel-code.md` (the kernel's code in full, the customer functions, and reading from `ccn2`), `tests/` (the stand-in kernel and the macOS uploader tests), and this runbook (`docs/`).

## 4. Stage A: release DriveKernel (`ccn`)

4.1. Sign in to **`ccn`** (Wolfram menu: Cloud › Sign In).
4.2. Open **`ff_drivekernel.nb`** fresh (Evaluation › Quit Kernel first, if a kernel is running).
4.3. Evaluate its one cell (Shift+Return).
4.4. **Expected:** a list of two addresses and a number:
```
{"https://www.wolframcloud.com/obj/ccn/AI/freeform/ff/drivekernel/DriveKernelBundle",
 "https://www.wolframcloud.com/obj/ccn/DriveKernel", 3}
```
The number is how many inbox folders (customer folders plus upload folders) were opened to `ccn2-insiders`: 0 on a first-ever release; 3 for the release of 2 December (`ccn-test` and its 2 upload folders); more as uploads accumulate. If it says "Refused: sign in to ccn first", the session is in another account.
4.5. Quit the kernel. Stay in `ccn` for Stage C, or sign back in to `ccn2`.

## 5. Stage B: check DriveKernel as a stranger (no account)

5.1. Open in any browser: `https://www.wolframcloud.com/obj/ccn/DriveKernel?mode=ping`
5.2. **Expected:**
```
{"ok":true, "service":"DriveKernel", "version":"1.0a2"}
```

## 6. Stage C: make a customer (`ccn`)

6.1. Still signed in to **`ccn`**, open **`notebook_ccn.nb`** fresh.
6.2. **For a repeat:** change the ID in cell 4. `ccn-test` exists already (the kernel refuses a second one): use, for instance, `driveAddCustomer["ccn-test-2"]`. An ID is lower-case letters, digits and hyphens, at most 40 characters.
6.3. Evaluate cells 1 to 5 in order (Shift+Return on each).
6.4. **Expected:**
   6.4.1. Cell 1: `https://www.wolframcloud.com/obj/ccn/x`
   6.4.2. Cell 2: `{"ok":true, "service":"DriveKernel", "version":"1.0a2"}`
   6.4.3. Cell 3: nothing (it defines the customer functions).
   6.4.4. Cell 4: `<|"id" -> "ccn-test-2", "key" -> "<64 hexadecimal characters>"|>`. **Copy the key now; it is shown only once.** Only its SHA-256 is kept in the Cloud.
   6.4.5. Cell 5: the list of customers, e.g. `{{"ccn-test", True, "2026-12-02T20:27:22"}, {"ccn-test-2", True, "…"}}`.
6.5. **Close `notebook_ccn.nb` without saving** (a key shown in a saved notebook stays in its file). Sign back in to **`ccn2`**.
6.6. **Never paste a real customer's key into a chat, an email or a document.** Give the customer the ID and the key by two different routes.

## 7. Stage D: install the drive on the Mac

7.1. In Finder, open `Seagate Portable Drive › noor › ccn-drive-tiny` and double-click **`Install CCN Drive.command`** (if macOS warns about an unidentified developer: right-click › Open).
7.2. Terminal opens and asks, in turn:
   7.2.1. `Your CCN Drive ID (given by CCN):` type the ID, Return.
   7.2.2. `Your CCN Drive key (given by CCN; not shown):` paste the key, Return. Nothing appears while pasting; that is normal.
7.3. **Expected:**
```
Made the volume CCN Drive (grows as needed, at most 2 GB).

Done. "CCN Drive" is in Finder's sidebar and in every Save dialogue.
Files put on it are sent to CCN and then moved to its Uploaded folder.
Log: ~/Library/Logs/CCN Drive Tiny.log

Press Return to close this window.
```
7.4. Press Return. The window then shows `[Process completed]`: it has finished; close it.
7.5. If macOS asks whether "bash" may use files on a removable volume, allow it.
7.6. **Check (optional):** Disk Utility shows **CCN Drive**, APFS Volume, mounted at `/Volumes/CCN Drive`, connection "Disk Image", about 2.15 GB.
7.7. **Running the installer again** (for instance after an update of the uploader) keeps the ID and key ("A configuration already exists; it is kept."), installs the new uploader and restarts it.

## 8. Stage E: the test upload

8.1. Save a short file **to the top of CCN Drive** (TextEdit › File › Save › CCN Drive in the sidebar). **Not into `Uploaded`:** the uploader leaves that folder alone, so a file saved there is never sent.
8.2. Within about 10 seconds the file moves into **`Uploaded`**.
8.3. **The log,** in Terminal (type it; copied quotes can turn curly and leave Terminal waiting at `dquote>`; if so, Control+C):
```
tail -n 3 ~/Library/Logs/CCN\ Drive\ Tiny.log
```
8.4. **Expected,** for each file:
```
2026-12-02 22:45:26  uploaded: probe-2-from-hikari.txt -> https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test/20261202-224525-0f10/probe-2-from-hikari.txt
```
(With the uploader installed before 22:49 on 2 December, the address shows `\/` in place of `/`; running the installer again removes them.)

## 9. Stage F: read the uploads from `ccn2`

9.1. In **`ccn2`** (the usual state), evaluate (Shift+Return):
```wolfram
{First[CloudObject["x"]], CloudObjects["https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test"], FileExistsQ[CloudObject["https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test/20261202-224525-0f10/probe-2-from-hikari.txt"]]}
```
(For a repeat, put the new ID and the address from the log.)
9.2. **Expected:** `https://www.wolframcloud.com/obj/ccn2/x`; the list of upload folders under the customer's inbox; `True`.
9.3. **Getting hold of the files, from `ccn2`** (all read only; *to be confirmed at the repeat: 9.3.2 to 9.3.5 were not yet run on 2 December*):
   9.3.1. **One customer's uploads, folder by folder** (newest last):
```wolfram
inbox = "https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test";
folders = CloudObjects[inbox]
```
   9.3.2. **Every file of that customer,** with its full address:
```wolfram
files = Flatten[CloudObjects /@ folders]
```
   9.3.3. **Read one file,** by its kind:
```wolfram
Import[files[[-1]], "Text"]        (* a .txt *)
Import[files[[-1]]]                (* by its extension: .rtf, .pdf, .png, .csv ... *)
```
   9.3.4. **Its exact bytes, and the check that they are the file sent** (the SHA-256 is the one the uploader computed on the Mac; `shasum -a 256 <file>` in Terminal on the copy in `Uploaded` gives the same):
```wolfram
bytes = ByteArray[Import[files[[-1]], "Byte"]];
Hash[bytes, "SHA256", "HexString"]
```
   9.3.5. **A copy on the Mac** (into a folder of your choice):
```wolfram
CopyFile[files[[-1]], FileNameJoin[{$HomeDirectory, "Downloads", FileNameTake[First[files[[-1]]]]}]]
```
   9.3.6. **All customers at once:** `CloudObjects["https://www.wolframcloud.com/obj/ccn/Drive/inbox"]` lists one folder per customer ID.

## 10. Windows (uploader tested in PowerShell 7, 3 December 2026; not yet tried on a PC)

10.1. Copy the `windows` folder to the PC; double-click **`install.cmd`**; give the ID and key.
10.2. **Expected:** "Done. Drive K: (CCN Drive) is in File Explorer and in every Save dialogue."
10.3. Test as in Stage E; the log is `%LOCALAPPDATA%\CCN Drive Tiny\CCN Drive Tiny.log`.

## 11. Stopping and removing

11.1. **A customer, at once** (`ccn`, unsaved notebook, after cell 3 of `notebook_ccn.nb`): `driveSetActive["ccn-test", False]`. Their drive keeps files waiting; `True` lets them in again. **`ccn-test` is to be stopped when testing ends: its key was pasted in the chat on 2 December.**
11.2. **The Mac uploader:** in Terminal, `launchctl bootout gui/$(id -u)/com.compclassnotes.drive-tiny`; then eject CCN Drive.
11.3. **A full re-install from nothing on the Mac** (the owner's decision and action; Hikari deletes nothing): after 11.2, move to the Bin `~/Library/Application Support/CCN Drive Tiny` (the disk image, settings and key) and `~/Library/LaunchAgents/com.compclassnotes.drive-tiny.plist`; then Stage D asks for an ID and key again.
11.4. **Windows:** remove "CCN Drive Tiny" from the Startup folder (`Win+R`, `shell:startup`), sign out and in.

## 12. What we learned on 2 December (troubleshooting)

12.1. **Check the account first:** `First[CloudObject["x"]]`. Several checks ran in `ccn2` while `ccn` was meant, and returned `$Failed` or `{}`.
12.2. **`FileNames` does not list cloud folders;** use `CloudObjects`.
12.3. **An input cell pasted back without `Out[…]` was not evaluated:** Shift+Return.
12.4. **From `ccn2`, "Read" on the files alone is not enough to list them;** 1.0a2 gives the folders "Read" too, and its release opened the folders stored before.
12.5. **A key pasted by hand into a test call was refused,** while the drive's own key file was accepted: check the paste (no spaces, all 64 characters).
12.6. **Terminal showing `[Process completed]`** has finished, not stuck.
12.7. **Claude cannot type in Terminal** (granted "click" only), and does not type keys: the owner enters the ID and key.
12.8. **Neither Claude's workspace nor the Mac's shell can reach wolframcloud.com** (proxy); the stranger's check goes through a browser or web fetch.

## 13. The record of the first run, 2 December 2026 (Dublin time)

| Time | Step | Result |
|---|---|---|
| 19:55 | 1.0a1 built and pushed (GitHub ccn-drive-tiny `a153aae`) | macOS uploader tests 9 of 9 |
| 20:25 | `ff_drivekernel.nb`, `notebook_ccn.nb` built on the Mac | in `noor/ccn-drive-tiny/` |
| 20:27 | Stage A, release 1.0a1 (`ccn`) | the two addresses |
| 20:28 | Stage B, ping as a stranger | `{"ok":true, …, "version":"1.0a1"}` |
| 20:27:22 UTC | Stage C, customer `ccn-test` | active |
| 20:38 | Stage D, installed on the Mac | "Done"; Disk Utility: CCN Drive, 2.15 GB |
| 21:16:07 | Stage E, `probe-from-hikari.txt` (written by Hikari) | stored, `…/20261202-211607-7cba/` |
| 21:20:03 | Stage E, `Untitled 18.rtf` (the owner's, moved to the top of the drive) | stored, `…/20261202-212002-57fd/` |
| 21:06 to 21:12 | Stage F with 1.0a1 | nothing listed from `ccn2` (fault 12.4) |
| 21:40 | 1.0a2 built (`77b3bf9`); `ff_drivekernel.nb` rebuilt on the Mac | folders readable; check before "ok"; address returned and logged |
| by 22:45 | Stage A, release 1.0a2; Stage D again (22:42:52) | uploader reinstalled |
| 22:45:26 | Stage E, `probe-2-from-hikari.txt` | `…/20261202-224525-0f10/probe-2-from-hikari.txt` |
| 22:50 | Stage F with 1.0a2 (`ccn2`) | three folders listed; `True` |

## 14. Checklist for the repeat

- [ ] A. `ff_drivekernel.nb` in `ccn`: two addresses and a number
- [ ] B. Ping as a stranger: `"version":"1.0a2"`
- [ ] C. `notebook_ccn.nb` in `ccn` with a new ID: key copied; notebook closed without saving; back to `ccn2`
- [ ] D. `Install CCN Drive.command` (after 11.3 for a clean install): "Done"
- [ ] E. A file saved to the top of CCN Drive: in `Uploaded`; the log line with the address
- [ ] F. From `ccn2`: the folder listed; `FileExistsQ` True
- [ ] G. From `ccn2`: the file read (9.3.3), its SHA-256 equal to the Mac copy's (9.3.4), a copy on the Mac (9.3.5)
- [ ] Extra: a file over 10 MB goes to `Too large`; a file saved offline waits, then goes
- [ ] End: `driveSetActive["ccn-test", False]` (and any other test customer)

---
© Computational Classnotes · CC BY-NC-SA 4.0
