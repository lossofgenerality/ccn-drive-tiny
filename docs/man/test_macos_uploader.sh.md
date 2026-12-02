<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# test_macos_uploader.sh(1)

`test_macos_uploader.sh(1)` · CCN Drive Tiny manual · Commands and scripts · `test_macos_uploader.sh(1)`

## NAME

**test_macos_uploader.sh** — test the macOS uploader

## SYNOPSIS

```
bash tests/test_macos_uploader.sh
```

## DESCRIPTION

Runs the uploader once against mock_drivekernel.py(1) in a temporary folder and checks 10 things: a file stored identically and moved; sub-folders kept; a file over the limit moved to `Too large`; the address logged; hidden and lock files left; a file still being written waits, then goes; no overwrite in `Uploaded`; a wrong key refused and the file kept.

## RETURN VALUE

Exit 0 and `passed 10, failed 0` (2 December 2026).

## SOURCE

`tests/test_macos_uploader.sh`.

## SEE ALSO

mock_drivekernel.py(1), ccn-drive-uploader.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
