<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# one_pass(3S)

`one_pass(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `one_pass(3S)`

## NAME

**one_pass** — one look at the drive

## SYNOPSIS

```
one_pass
```

## DESCRIPTION

Looks at every file on the volume (see ccn-drive-uploader.sh(1) for what is left alone). Skips a file changed in the last `SETTLE_SECONDS`; moves a file over `MAX_BYTES` to `Too large`; otherwise uploads it; on `"ok": true` moves it to `Uploaded` and logs `uploaded: <name> -> <address>` (with `\/` turned into `/`); otherwise logs `not uploaded yet (will retry)` and leaves it.

## RETURN VALUE

Nothing.

## SOURCE

`macos/ccn-drive-uploader.sh` (GitHub ccn-drive-tiny; installed copy in `~/Library/Application Support/CCN Drive Tiny/`).

## SEE ALSO

ccn-drive-uploader.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
