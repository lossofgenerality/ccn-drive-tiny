<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVE-NOTEBOOKS(5)</span><span>CCN Drive Tiny Manual</span><span>DRIVE-NOTEBOOKS(5)</span></div>

## NAME

**ff_drivekernel.nb, notebook_ccn.nb** — the owner's Wolfram notebooks

## SYNOPSIS

```
/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/ff_drivekernel.nb   (account ccn)
/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/notebook_ccn.nb    (account ccn)
```

## DESCRIPTION

`ff_drivekernel.nb`: one Input cell, `(*1*)`, with the id comment, the header, every definition, [ffDriveKernelSave(3W)](ffDriveKernelSave.md) and its call. Made by the Mac's front end with every cloud function blocked; checked to parse to exactly the code in `kernel/drivekernel-code.md`.

`notebook_ccn.nb`: five numbered steps: (1) the account; (2) DriveKernel's ping, as a stranger; (3) the bundle loaded and the three customer functions defined; (4) [driveAddCustomer(3W)](driveAddCustomer.md) — **writes, shows the key once**; (5) [driveListCustomers(3W)](driveListCustomers.md). Close it without saving.

## SOURCE

Copies in GitHub ccn-drive-tiny `kernel/`.

## SEE ALSO

[ffDriveKernelSave(3W)](ffDriveKernelSave.md), [driveAddCustomer(3W)](driveAddCustomer.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVE-NOTEBOOKS(5)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
