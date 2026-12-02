<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>CCN-DRIVE-UPLOADER.PS1(1)</span><span>CCN Drive Tiny Manual</span><span>CCN-DRIVE-UPLOADER.PS1(1)</span></div>

## NAME

**ccn-drive-uploader.ps1** — the Windows uploader

## SYNOPSIS

```
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ccn-drive-uploader.ps1 [-Once]
```

## DESCRIPTION

Windows PowerShell 5.1. One instance at a time (mutex `Local\CCNDriveTiny`). Every `pollSeconds` (5): [Initialize-Drive(3S)](Initialize-Drive.md), then [Invoke-Pass(3S)](Invoke-Pass.md). TLS 1.2.

## ARGUMENTS

- **`-Once`**: one pass, then exit.
- **`CCN_DRIVE_APP`**: environment: the settings folder.

## FILES

- `%LOCALAPPDATA%\CCN Drive Tiny\CCN Drive Tiny.log`: as on the Mac.

## NOTES

Not yet run on a Windows PC.

## SOURCE

`windows/ccn-drive-uploader.ps1` (GitHub ccn-drive-tiny; installed copy in `%LOCALAPPDATA%\CCN Drive Tiny\`).

## SEE ALSO

[Invoke-Pass(3S)](Invoke-Pass.md), [install.ps1(1)](install.ps1.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>CCN-DRIVE-UPLOADER.PS1(1)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
