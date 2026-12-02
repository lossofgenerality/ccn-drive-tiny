<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>FFDRIVEKERNELSAVE(3W)</span><span>CCN Drive Tiny Manual</span><span>FFDRIVEKERNELSAVE(3W)</span></div>

## NAME

**ffDriveKernelSave** — release DriveKernel (owner, account ccn)

## SYNOPSIS

```
ffDriveKernelSave[]
```

## DESCRIPTION

The release. Refuses unless [driveAccountQ(3W)](driveAccountQ.md). Then saves each function to `AI/freeform/ff/drivekernel/<name>`, saves the bundle `AI/freeform/ff/drivekernel/DriveKernelBundle` (all values and functions, private), deploys [driveKernel(3W)](driveKernel.md) public at `DriveKernel`, and runs [driveShareAll(3W)](driveShareAll.md).

## RETURN VALUE

`{<bundle address>, <DriveKernel address>, <number from driveShareAll>}`, or the string `"Refused: sign in to ccn first …"`.

## EXAMPLES

Expected on 2 December 2026:
```
{"https://www.wolframcloud.com/obj/ccn/AI/freeform/ff/drivekernel/DriveKernelBundle",
 "https://www.wolframcloud.com/obj/ccn/DriveKernel", 3}
```

## NOTES

Evaluated only by the owner, from a fresh `ff_drivekernel.nb`, signed in to `ccn`; Claude never releases. Releasing again replaces the kernel in place; uploads already stored are kept.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[driveShareAll(3W)](driveShareAll.md), [drive-notebooks(5)](drive-notebooks.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>FFDRIVEKERNELSAVE(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
