<img src="docs/ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny

*Version 1.0a2, 2 December 2026, 21:35 (Dublin); 1.0a1 tested end to end on the owner's Mac at 21:16 (`probe-from-hikari.txt` stored in `ccn`). By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory. **Mac: working (2 December 2026). Windows: the uploader passes its 16 tests in PowerShell 7 (3 December 2026); not yet tried on a PC. Kernel 1.0a2: to be released by the owner.***

## 1. What it is

1.1. **A drive on a customer's Mac or Windows PC that only takes files in.** To every application it is an ordinary local drive, **"CCN Drive"**: Save, Save As, drag and drop, Export all work. Each file put on it is sent over the internet (HTTPS) to CCN, into the CCN Cloud, account **`ccn`** (outside), and is then moved to the drive's **`Uploaded`** folder.
1.2. **Nothing is retrieved** and nothing is deleted: not on the computer, not in the Cloud.
1.3. **Nothing extra to install:** only what Windows and macOS already include (PowerShell; bash and curl). No drivers, no administrator rights, no WebDAV (deprecated on Windows), no LAN.
1.4. **Files are small:** at most 10 MB each (set in the uploader and the kernel); a larger one is moved to **`Too large`** and stays there.

## 2. How it works

| Part | macOS | Windows |
|---|---|---|
| **The drive** | a small disk image (APFS sparse bundle, grows to at most 2 GB) mounted at sign-in as the volume **CCN Drive** | a folder under the user's `AppData\Local` given its own drive letter (`K:` if free) by Windows' own `subst`, at sign-in |
| **The uploader** | `macos/ccn-drive-uploader.sh`, started at sign-in by a LaunchAgent | `windows/ccn-drive-uploader.ps1`, started at sign-in, hidden, from the Startup folder |
| **Its settings** | `~/Library/Application Support/CCN Drive Tiny/` (`config`, `key`, both readable by the user only) | `%LOCALAPPDATA%\CCN Drive Tiny\config.json` (readable by the user only) |
| **Its log** | `~/Library/Logs/CCN Drive Tiny.log` | `%LOCALAPPDATA%\CCN Drive Tiny\CCN Drive Tiny.log` |

2.1. Every 5 seconds the uploader looks at the drive. A file is sent once it has not changed for 5 seconds (and, on Windows, is not open in another program). Hidden files, Office lock files (`~$…`) and partial downloads (`.tmp`, `.part`, `.crdownload`) are left alone.
2.2. Each file goes in one request with the customer's ID and key, its name (sub-folders kept) and its SHA-256. The kernel checks all three and keeps the file only if the SHA-256 matches, so a damaged transfer is refused and tried again.
2.3. Without internet, files simply wait on the drive and go when the connection returns.
2.4. Two files of the same name never overwrite each other: in `Uploaded` the second gets the time added to its name; in the Cloud each upload has its own folder.

## 3. Installing (the customer)

3.1. **Mac:** open Terminal in the `macos` folder and run `bash install.sh`; give the ID and key CCN sent. "CCN Drive" appears in Finder's sidebar. If macOS asks whether "bash" may use files on a removable volume, allow it.
3.2. **Windows:** double-click `windows\install.cmd`; give the ID and key. The drive appears in File Explorer as "CCN Drive (K:)".
3.3. **Stopping:**
   3.3.1. **Mac:** `launchctl bootout gui/$(id -u)/com.compclassnotes.drive-tiny`, then eject CCN Drive.
   3.3.2. **Windows:** remove "CCN Drive Tiny" from the Startup folder (`Win+R`, `shell:startup`), sign out and in again.
   3.3.3. The disk image, the folders and the settings stay on the computer until the user removes them.

## 4. CCN's side: the kernel and the customers

4.1. **DriveKernel**, the public API at `https://www.wolframcloud.com/obj/ccn/DriveKernel`, in account `ccn` (decided by `common/cloud-accounts.md`: people outside reach only `ccn`). Release notebook `kernel/ff_drivekernel.nb`, the first customer `kernel/notebook_ccn.nb` (copies in the owner's `noor/ccn-drive-tiny/`); code and steps: `kernel/drivekernel-code.md`; the whole process, to repeat it: `docs/ccn-drive-tiny-runbook.md` (and `.pdf`).
4.2. **Released by the owner only,** signed in to `ccn`, from a fresh notebook; the release refuses on any other account. Claude never writes, deploys or deletes in the Cloud.
4.3. **One ID and one key per customer,** made by the owner (`driveAddCustomer`); the key is shown once and only its SHA-256 is kept. A customer can be stopped at once (`driveSetActive[id, False]`).
4.4. **Where files land:** `ccn/Drive/inbox/<id>/<UTC time>-<4 hex>/<name>`, private; the files and their folders readable only by the group `ccn2-insiders` (from 1.0a2), so CCN lists and reads them from `ccn2` and nobody else can. The uploader's log gives each file's address.
4.5. **The kernel has no way to list, read, replace or delete** files; a stolen key can only add files to that customer's inbox, and is stopped by `driveSetActive`.

## 5. Tests

5.1. `bash tests/test_macos_uploader.sh` runs the macOS uploader against `tests/mock_drivekernel.py`, a stand-in for the kernel (2 December 2026: **9 of 9 passed** on Linux): a file stored identically and moved to `Uploaded`; sub-folders kept; a file over the limit moved to `Too large`; hidden and lock files left; a file still being written waits, then goes; no overwrite in `Uploaded`; a wrong key refused, the file kept.
5.2. The kernel's pure functions were checked in Wolfram (names made safe, IDs, SHA-256 of decoded base64 equal to the standard one, the key format); its Cloud steps were blocked and are not yet tested.
5.3. **Still to test:** the Windows uploader on a Windows PC (PowerShell was not available here); the Mac installer on a Mac; the kernel live (`kernel/drivekernel-code.md`, section 4).

---
© Computational Classnotes · CC BY-NC-SA 4.0
