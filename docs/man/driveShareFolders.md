<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVESHAREFOLDERS(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVESHAREFOLDERS(3W)</span></div>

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

[driveShareAll(3W)](driveShareAll.md), [drivePut(3W)](drivePut.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVESHAREFOLDERS(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
