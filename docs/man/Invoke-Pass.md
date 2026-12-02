<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# Invoke-Pass(3S)

`Invoke-Pass(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `Invoke-Pass(3S)`

## NAME

**Invoke-Pass** — one look at the drive

## SYNOPSIS

```
Invoke-Pass
```

## DESCRIPTION

Lists every file under the drive folder except `Uploaded`, `Too large`, hidden files, names beginning `.` or `~$`, and `.tmp`, `.part`, `.crdownload`, and files changed in the last `settleSeconds`. For each: skips it if open (Test-Free(3S)); moves it to `Too large` if over `maxBytes`; else reads it, computes its SHA-256, posts `mode=put` with the base64 data (`Invoke-RestMethod`, 180 s); on `ok` moves it to `Uploaded` and logs the address; otherwise logs and leaves it.

## RETURN VALUE

Nothing.

## SOURCE

`windows/ccn-drive-uploader.ps1` (GitHub ccn-drive-tiny; installed copy in `%LOCALAPPDATA%\CCN Drive Tiny\`).

## SEE ALSO

ccn-drive-uploader.ps1(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
