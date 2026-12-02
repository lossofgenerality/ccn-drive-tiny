<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>ENSURE_VOLUME(3S)</span><span>CCN Drive Tiny Manual</span><span>ENSURE_VOLUME(3S)</span></div>

## NAME

**ensure_volume** — make sure CCN Drive is mounted

## SYNOPSIS

```
ensure_volume
```

## DESCRIPTION

Attaches the disk image if `/Volumes/CCN Drive` is not mounted (unless `SKIP_MOUNT=1`); makes `Uploaded` and `Too large` if missing.

## RETURN VALUE

Status 0 if the volume is there, 1 if not (the pass is skipped).

## SOURCE

`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`).

## SEE ALSO

[ccn-drive-uploader.sh(1)](ccn-drive-uploader.sh.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>ENSURE_VOLUME(3S)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
