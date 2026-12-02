<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# file_size(3S)

`file_size(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `file_size(3S)`

## NAME

**file_size** — a file's size

## SYNOPSIS

```
file_size <path>
```

## DESCRIPTION

The file's size in bytes (`stat -f %z` on macOS, `stat -c %s` on Linux for the tests).

## RETURN VALUE

Prints the number.

## SOURCE

`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`).

## SEE ALSO

ccn-drive-uploader.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
