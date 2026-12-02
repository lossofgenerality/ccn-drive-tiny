<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DESTINATION(3S)</span><span>CCN Drive Tiny Manual</span><span>DESTINATION(3S)</span></div>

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

[ccn-drive-uploader.sh(1)](ccn-drive-uploader.sh.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DESTINATION(3S)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
