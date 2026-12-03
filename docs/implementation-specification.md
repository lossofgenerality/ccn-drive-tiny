<img src="ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny: implementation specification

*Version 1.0a2, 2 December 2026. By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory. How CCN Drive Tiny meets `functional-specification.md`. Each function has its own manual page: `man/index.md`.*

## 1. Components

![Architecture](diagrams/architecture.svg)

| Component | Language | Files (GitHub ccn-drive-tiny) | Runs on |
|---|---|---|---|
| macOS drive and uploader | bash 3.2, curl | `macos/install.sh`, `macos/ccn-drive-uploader.sh` | the customer's Mac |
| Windows drive and uploader | Windows PowerShell 5.1 | `windows/install.cmd`, `windows/install.ps1`, `windows/ccn-drive-uploader.ps1` | the customer's PC |
| DriveKernel | Wolfram Language | `kernel/ff_drivekernel.nb`, `kernel/drivekernel-code.md` | Wolfram Cloud, account `ccn` |
| Customer functions | Wolfram Language | `kernel/notebook_ccn.nb` | the owner's Mac, signed in to `ccn` |
| Tests | Python 3, bash, PowerShell 7 | `tests/mock_drivekernel.py`, `tests/test_macos_uploader.sh`, `tests/test_windows_uploader.sh` | any Linux or Mac |

## 2. The drive

2.1. **macOS:** an APFS sparse bundle, `~/Library/Application Support/CCN Drive Tiny/CCN Drive.sparsebundle`, made by `hdiutil create -size 2g -type SPARSEBUNDLE -fs APFS -volname "CCN Drive"`, mounted at `/Volumes/CCN Drive` by `hdiutil attach`. It occupies on disk only what it holds, up to 2 GB.
2.2. **Windows:** the folder `%LOCALAPPDATA%\CCN Drive Tiny\Drive`, given a drive letter by Windows' own `subst` at each sign-in (the uploader does it, Initialize-Drive(3S)); the name "CCN Drive" set under `HKCU\Software\Classes\Applications\Explorer.exe\Drives\<letter>\DefaultLabel`.
2.3. **Why not a network drive:** WebDAV is deprecated on Windows (since November 2023); SMB needs a LAN or an exposed server; a virtual-file-system driver (WinFsp, macFUSE) needs third-party drivers on every computer. A local drive plus an uploader needs nothing extra and works anywhere with internet.

## 3. The uploader

![One upload](diagrams/upload-sequence.svg)

3.1. **Start:** macOS: LaunchAgent `com.compclassnotes.drive-tiny` (`RunAtLoad`, `KeepAlive`, `ThrottleInterval` 30). Windows: a shortcut in the user's Startup folder, PowerShell with a hidden window; one instance only (mutex `Local\CCNDriveTiny`).
3.2. **The loop,** every 5 s (`POLL_SECONDS`, `pollSeconds`): make sure the drive is there (ensure_volume(3S), Initialize-Drive(3S)); one pass (one_pass(3S), Invoke-Pass(3S)).
3.3. **Choosing files:** every regular file except under `Uploaded/` and `Too large/`; names beginning `.` or `~$`; hidden files (Windows); `.tmp`, `.part`, `.crdownload`; files modified in the last 5 s (`SETTLE_SECONDS`, `settleSeconds`); on Windows, files open in another program (Test-Free(3S)).
3.4. **Size:** over 10 485 760 bytes (`MAX_BYTES`, `maxBytes`): moved to `Too large/`, logged, not sent.
3.5. **Sending:** one HTTPS POST per file (section 5). macOS: `curl --data-urlencode` with the key from its file (`key@file`) and the data from standard input (`data@-`), so neither appears on a command line; time limit 180 s. Windows: `Invoke-RestMethod` with a form body, TLS 1.2, 180 s.
3.6. **After:** `"ok": true` in the reply: the file is moved to `Uploaded/<same sub-path>` (destination(3S), Get-Destination(3S): the time is added if the name is taken) and `uploaded: <name> -> <address>` is logged. Otherwise the reply (first 300 characters) is logged and the file stays, to be tried again in 5 s.
3.7. **Settings:** macOS `config` (`DRIVE_URL`, `DRIVE_ID`; optional `VOLUME`, `IMAGE`, `MAX_BYTES`, `SETTLE_SECONDS`, `POLL_SECONDS`) and `key` (mode 600). Windows `config.json` (`url`, `id`, `key`, `letter`; optional `maxBytes`, `settleSeconds`, `pollSeconds`), its permissions cut to the user.

## 4. DriveKernel

![The owner's notebooks](diagrams/release-and-customers.svg)

4.1. **Deployment:** `APIFunction` with six string fields (`mode`, and `id`, `key`, `name`, `sha256`, `data` defaulting to empty), JSON answers, deployed `Permissions -> "Public"` at `ccn/DriveKernel`; it runs with `ccn`'s rights. Functions saved under `AI/freeform/ff/drivekernel/`, and the bundle `DriveKernelBundle` (private).
4.2. **put, in order:** driveKeyQ(3W) (SHA-256 of the key against `Drive/customers`, customer active) → `BaseDecode` → size ≤ `driveMaxBytes` → `Hash[bytes, "SHA256", "HexString"]` equal to `sha256` → path `Drive/inbox/<id>/<driveStamp>/<driveSafeName[name]>` → `CloudExport[Normal[bytes], "Byte", …, Permissions -> {PermissionsGroup["ccn2-insiders"] -> "Read"}]` (`"String"` for an empty file) → `FileExistsQ` → driveShareFolders(3W) on `Drive/inbox`, `Drive/inbox/<id>`, the new folder → answer with `stored`, `address`, `bytes`, `sha256`.
4.3. **Customers:** `Drive/customers` is a private association `id -> <|"sha256", "active", "added"|>`, written only by driveAddCustomer(3W) and driveSetActive(3W) from the owner's notebook. A key is 32 random bytes from `GenerateSymmetricKey[]`, written as 64 hexadecimal characters.
4.4. **Account guard:** driveAccountQ(3W): the release and the customer functions refuse unless the session's address begins `https://www.wolframcloud.com/obj/ccn/`.
4.5. **Release:** ffDriveKernelSave(3W): guard → `CloudSave` each function and the bundle → `CloudDeploy` → driveShareAll(3W) (opens folders stored before to `ccn2-insiders`).

## 5. The protocol

5.1. **Request:** `POST https://www.wolframcloud.com/obj/ccn/DriveKernel`, `application/x-www-form-urlencoded`: `mode=put`, `id`, `key`, `name` (sub-folders with `/`), `sha256` (hexadecimal), `data` (standard base64). `mode=ping` alone, or `GET …?mode=ping`, for the version.
5.2. **Answer:** JSON. Success: `{"ok":true, "stored":"Drive/inbox/…", "address":"https://…", "bytes":n, "sha256":"…"}`. Failure: `{"ok":false, "error":"refused" | "data is not base64" | "too large" | "sha256 does not match" | "not stored" | "unknown mode"}`. The Cloud writes `/` as `\/` in JSON; the macOS uploader turns them back for its log.

## 6. Accounts and permissions

| Object (account `ccn`) | Owner | `ccn2-insiders` | Anyone |
|---|---|---|---|
| `DriveKernel` | all | — | execute (Public) |
| `AI/freeform/ff/drivekernel/…` | all | — | — |
| `Drive/customers` | all | — | — |
| `Drive/inbox`, `…/<id>`, `…/<stamp>` | all | Read (from 1.0a2) | — |
| `Drive/inbox/…/<name>` | all | Read | — |

## 7. How the notebooks are made

7.1. Under `common/wolfram-cloud-build-process.md` (GitHub ccn-hoshino-and-colleagues): no `.wl` files; one numbered cell per `ff_` notebook, with an id comment; built by the Mac's front end, never hand-written boxes.
7.2. The code is split into one statement per line; comments stay plain strings; the front end parses each statement (`FrontEnd`ReparseBoxStructurePacket`); the notebook is written, opened invisibly by the front end, saved by it and closed; every cloud function (`CloudPut`, `CloudSave`, `CloudDeploy`, `CloudExport`, `CloudGet`, `CloudObjects`, `SetPermissions`, `CopyFile`, `DeleteFile`, `DeleteDirectory`) blocked throughout.
7.3. **Checked:** the saved cell, exported as text and parsed, equals the published code (`HoldComplete` comparison); comment openers and closers balance.

## 8. Testing

8.1. `tests/test_macos_uploader.sh` against `tests/mock_drivekernel.py`: 10 of 10 (2 December 2026).
8.1a. `tests/test_windows_uploader.sh` (the Windows uploader in PowerShell 7) against the same: 16 of 16 (3 December 2026).
8.2. Kernel helper functions checked in Wolfram with cloud functions blocked: `driveSafeName`, `driveIdQ`, SHA-256 of decoded base64 equal to the standard SHA-256, the key format.
8.3. Live: runbook stages A to F (`ccn-drive-tiny-runbook.md`), passed on the owner's Mac on 2 December 2026.

## 9. Versions

| Version | Date | Change |
|---|---|---|
| 1.0a1 | 2 December 2026, 19:55 | First: drives, uploaders, DriveKernel, tests |
| 1.0a2 | 2 December 2026, 21:40 | Folders readable by `ccn2-insiders`; "ok" only after the stored file is checked; address returned and logged; release opens older folders |
| 1.0a2 (uploader) | 2 December 2026, 22:49 | macOS log writes plain `/` |

---
© Computational Classnotes · CC BY-NC-SA 4.0
