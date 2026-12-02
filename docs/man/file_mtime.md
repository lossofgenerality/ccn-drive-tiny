<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# file_mtime(3S)

`file_mtime(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `file_mtime(3S)`

## NAME

**file_mtime** — a file's modification time

## SYNOPSIS

```
file_mtime <path>
```

## DESCRIPTION

The file's modification time in seconds since 1970 (`stat -f %m`; Linux `stat -c %Y`).

## RETURN VALUE

Prints the number.

## SOURCE

`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`).

## SEE ALSO

ccn-drive-uploader.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
