<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# upload(3S)

`upload(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `upload(3S)`

## NAME

**upload** — send one file to DriveKernel

## SYNOPSIS

```
upload <full path> <relative path>
```

## DESCRIPTION

Sends one file: POST to `DRIVE_URL` with `mode=put`, `id`, the key read from the key file (`key@file`, never on a command line), `name`, `sha256`, and the base64 data from standard input (`data@-`); time limit 180 s.

## RETURN VALUE

Prints DriveKernel's reply (or curl's error).

## SOURCE

`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`).

## SEE ALSO

ccn-drive-uploader.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
