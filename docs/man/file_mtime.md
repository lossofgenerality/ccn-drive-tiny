<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>FILE_MTIME(3S)</span><span>CCN Drive Tiny Manual</span><span>FILE_MTIME(3S)</span></div>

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

[ccn-drive-uploader.sh(1)](ccn-drive-uploader.sh.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>FILE_MTIME(3S)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
