<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveShareFolders(3W)

`driveShareFolders(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveShareFolders(3W)`

## NAME

**driveShareFolders** — let ccn2-insiders read these folders

## SYNOPSIS

```
driveShareFolders[{dir1, dir2, …}]
```

## DESCRIPTION

For each folder (a path in account `ccn`), sets its permissions to "Read" for the group `ccn2-insiders`, so `ccn2` can list it. Failures are silenced: a folder that cannot be shared does not stop an upload.

## ARGUMENTS

- **`dirs`**: a list of folder paths, relative to `ccn`.

## RETURN VALUE

Nothing useful (`Null`).

## NOTES

Added in 1.0a2 after the first test showed that "Read" on files alone does not let `ccn2` list them.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

driveShareAll(3W), drivePut(3W)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
