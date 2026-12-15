<img src="docs/ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny

*Version 1.0a3, 11 December 2026, 04:20 (Dublin). 1.0a3 adds the keys page (section 4.6) and the multipart uploaders (section 6). Tested end to end on the owner's Mac, from a clean install, on 11 December 2026 (section 5.4). By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory.*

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

3.1. **Mac:** download `docs/download/ccn-drive-macos.zip` and open **Install CCN Drive.command** (on newer macOS, the first time: System Settings › Privacy & Security › Open Anyway), or run `bash install.sh` in Terminal; give the ID and key CCN sent. "CCN Drive" appears in Finder's sidebar. If macOS asks whether "bash" may use files on a removable volume, allow it.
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
4.6. **The keys page** (1.0a3): https://lossofgenerality.github.io/ccn-drive-tiny/keys/ makes, lists, stops and starts drives with an admin's own key, with no notebook. A superadmin acts on every drive; an organisation's admin only on drives `<prefix>-…`. Admin keys are kept in the private `Drive/admins` as scrypt derived keys; who may issue is set once with `kernel/ccn_drive_admins.nb`.
4.7. **Same name, new key** (1.0a4, 14 December 2026): a stopped drive can be made again under its own name on the keys page. It gets a new key, the old key is refused from then on, and its files stay. An active drive must be stopped first.
4.8. **File names outside plain ASCII** (1.0a5, 15 December 2026): the Cloud refuses object names with letters such as ü, é or エ; the kernel now stores such a file under a plain-ASCII form of its name (Müller → Muller, Café → Cafe, エプロン → epuron). Found in the live test of 15 December 2026; the stand-in kernel in tests/ had accepted them.
4.9. **One keys page for all keys** (1.0a6, 15 December 2026): https://lossofgenerality.github.io/ccn-drive-tiny/keys/ now also lists, adds, gives new keys to and removes people, once for the Terminal service, CCN Camera, CCN Drive and the locked SFX Ray pages (a superadmin only). The kernels' people modes: DriveKernel people_list/people_set/people_remove; TerminalKernel peopleList/peopleSet/peopleRemove/ringGet/ringFull/ringPut; EyeWitnessKernel adm_people_list/adm_people_set/adm_people_remove. The locked pages' ring is changed in the browser, never with a key on the Cloud.
4.5. **The kernel has no way to list, read, replace or delete** files; a stolen key can only add files to that customer's inbox, and is stopped by `driveSetActive`.

## 5. Tests

5.1. `bash tests/test_macos_uploader.sh` runs the macOS uploader against `tests/mock_drivekernel.py`, a stand-in for the kernel (2 December 2026: **9 of 9 passed** on Linux): a file stored identically and moved to `Uploaded`; sub-folders kept; a file over the limit moved to `Too large`; hidden and lock files left; a file still being written waits, then goes; no overwrite in `Uploaded`; a wrong key refused, the file kept.
5.2. The kernel's pure functions were checked in Wolfram (names made safe, IDs, SHA-256 of decoded base64 equal to the standard one, the key format); its Cloud steps were blocked and are not yet tested.
5.3. **Still to test:** the Windows uploader on a Windows PC (PowerShell was not available here). Its first real install should send a file of 2 MB or more (section 6).
5.4. **Live, on the owner's Mac (11 December 2026, macOS 27.2.1):** a clean install from the download by the customer's guide alone, then three files of 50 bytes, 530 KB and 1.9 MB: each arrived with the same SHA-256 and moved to `Uploaded` within about ten seconds. The admin modes were checked live with each admin's key and a wrong one.
5.5. **The stand-in kernel now behaves like the Wolfram Cloud** for large bodies: it reads multipart, and a url-encoded body over 2 MB arrives without its fields. `bash tests/test_macos_uploader.sh`: 10 of 10 with the current uploader; the 1.0a2 uploader fails 2.

## 6. Faults found and fixed

6.1. **Files over about 1.5 MB were never sent (found and fixed 11 December 2026).**
   6.1.1. *What happened:* on the first real test, a 1.66 MB PDF stayed on the drive; the log showed the Cloud's answer "The API could not be evaluated because there is no input for fields: "mode"."
   6.1.2. *Cause:* the uploaders sent each file base64-encoded in an `application/x-www-form-urlencoded` body. The Wolfram Cloud drops such a body's fields above about 2 MB (measured against the live ping: 2 MB passed, 3 MB and 4 MB failed), and base64 adds a third. Every earlier test had used files of a few dozen bytes, and the stand-in kernel had no such limit.
   6.1.3. *Fix:* both uploaders send `multipart/form-data` (macOS: curl `--form-string` and `-F`; Windows: a multipart body built by hand, as Windows PowerShell 5.1 has no `-Form`). Measured live: 14 MB passes, more than the 10 MB limit's 13.4 MB of base64. Both downloads rebuilt (1edb884).
6.2. **The Mac download did not exist** (the general guide named `Install CCN Drive.command`): added with `docs/download/ccn-drive-macos.zip` (a9191c6).
6.3. **A computer that already has CCN Drive keeps its first ID and key:** the installer keeps an existing configuration. To install with a new ID, the old configuration must be moved away first.
6.4. **Newer macOS blocks the downloaded, unsigned `Install CCN Drive.command` without a message;** the customer's guide gives Privacy & Security › Open Anyway as its highlighted step 4.2.1.

---
© Computational Classnotes · All rights reserved. No copying or cloning without written permission. The code keeps its own licence (CC BY-NC-SA 4.0).
