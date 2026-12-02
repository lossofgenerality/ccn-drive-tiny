<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>INSTALL.SH(1)</span><span>CCN Drive Tiny Manual</span><span>INSTALL.SH(1)</span></div>

## NAME

**install.sh, Install CCN Drive.command** — install CCN Drive on a Mac

## SYNOPSIS

```
bash macos/install.sh
(or double-click  Install CCN Drive.command  in Finder)
```

## DESCRIPTION

Asks for the customer ID and key (the key is not shown), unless a configuration exists already, which is kept. Makes the disk image `CCN Drive.sparsebundle` (APFS, grows to at most 2 GB) with the volume name "CCN Drive" and mounts it; copies the uploader; writes and loads the LaunchAgent `com.compclassnotes.drive-tiny` (runs at sign-in, restarted if it stops). No administrator rights.

## FILES

- `~/Library/Application Support/CCN Drive Tiny/config`: `DRIVE_URL`, `DRIVE_ID` (mode 600).
- `~/Library/Application Support/CCN Drive Tiny/key`: the key alone, no newline (mode 600).
- `~/Library/Application Support/CCN Drive Tiny/CCN Drive.sparsebundle`: the drive.
- `~/Library/Application Support/CCN Drive Tiny/ccn-drive-uploader.sh`: the installed uploader.
- `~/Library/LaunchAgents/com.compclassnotes.drive-tiny.plist`: starts the uploader at sign-in.

## EXAMPLES

Expected:
```
Made the volume CCN Drive (grows as needed, at most 2 GB).

Done. "CCN Drive" is in Finder's sidebar and in every Save dialogue.
```

## NOTES

Running it again installs a new uploader and restarts it, keeping the ID and key.

## SOURCE

`macos/install.sh`; `Install CCN Drive.command` (in `noor/ccn-drive-tiny/`).

## SEE ALSO

[ccn-drive-uploader.sh(1)](ccn-drive-uploader.sh.md), [install.ps1(1)](install.ps1.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>INSTALL.SH(1)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
