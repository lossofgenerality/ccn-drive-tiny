<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# destination(3S)

`destination(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `destination(3S)`

## NAME

**destination** — where a sent file goes, without overwriting

## SYNOPSIS

```
destination <folder> <relative path>
```

## DESCRIPTION

The place a file goes inside `Uploaded` or `Too large`, keeping its sub-folders; if a file of that name is there already, the time `yyyyMMdd-HHmmss` is added before the extension, so nothing is overwritten. Makes the sub-folders.

## RETURN VALUE

Prints the path.

## SOURCE

`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`).

## SEE ALSO

ccn-drive-uploader.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
