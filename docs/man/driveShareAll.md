<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVESHAREALL(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVESHAREALL(3W)</span></div>

## NAME

**driveShareAll** — let ccn2-insiders read every inbox folder stored so far

## SYNOPSIS

```
driveShareAll[]
```

## DESCRIPTION

Finds `Drive/inbox`, each customer folder in it and each upload folder in those, and gives them all "Read" for `ccn2-insiders`. Run by [ffDriveKernelSave(3W)](ffDriveKernelSave.md) at every release, so folders made by an earlier version become readable too.

## RETURN VALUE

The number of customer folders plus upload folders found (for example 3: `ccn-test` and its 2 upload folders, at the 1.0a2 release on 2 December 2026; 0 on a first-ever release).

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[driveShareFolders(3W)](driveShareFolders.md), [ffDriveKernelSave(3W)](ffDriveKernelSave.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVESHAREALL(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
