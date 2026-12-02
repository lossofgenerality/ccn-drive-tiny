<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>CCN-DRIVE-UPLOADER.SH(1)</span><span>CCN Drive Tiny Manual</span><span>CCN-DRIVE-UPLOADER.SH(1)</span></div>

## NAME

**ccn-drive-uploader.sh** — the macOS uploader

## SYNOPSIS

```
ccn-drive-uploader.sh            (run by launchd)
ONCE=1 SKIP_MOUNT=1 CCN_DRIVE_APP=<dir> CCN_DRIVE_LOG=<file> bash ccn-drive-uploader.sh   (tests)
```

## DESCRIPTION

Reads the configuration and the key; every `POLL_SECONDS` (5) mounts the drive if needed ([ensure_volume(3S)](ensure_volume.md)) and runs [one_pass(3S)](one_pass.md): each file not in `Uploaded` or `Too large`, not hidden, not an Office lock file (`~$…`) and not a partial download (`.tmp`, `.part`, `.crdownload`), unchanged for `SETTLE_SECONDS` (5), is sent ([upload(3S)](upload.md)) and moved to `Uploaded` on success, with the address in the log.

## ARGUMENTS

- **`ONCE=1`**: one pass, then exit (tests).
- **`SKIP_MOUNT=1`**: do not attach the disk image (tests).
- **`CCN_DRIVE_APP`**: the settings folder (default `~/Library/Application Support/CCN Drive Tiny`).
- **`CCN_DRIVE_LOG`**: the log (default `~/Library/Logs/CCN Drive Tiny.log`).
- **`config: VOLUME, IMAGE, MAX_BYTES, SETTLE_SECONDS, POLL_SECONDS`**: optional overrides.

## FILES

- `~/Library/Logs/CCN Drive Tiny.log`: `started …`, `uploaded: <name> -> <address>`, `not uploaded yet (will retry): …`, `too large …`.

## EXAMPLES

```
tail -n 3 ~/Library/Logs/CCN\ Drive\ Tiny.log
```

## SOURCE

`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`).

## SEE ALSO

[one_pass(3S)](one_pass.md), [upload(3S)](upload.md), [install.sh(1)](install.sh.md), [drivekernel-put(7)](drivekernel-put.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>CCN-DRIVE-UPLOADER.SH(1)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
