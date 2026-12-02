<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVEKERNEL(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVEKERNEL(3W)</span></div>

## NAME

**driveKernel** — the APIFunction deployed as DriveKernel

## SYNOPSIS

```
driveKernel = APIFunction[{"mode" -> "String", "id" -> "String" -> "", "key" -> "String" -> "",
  "name" -> "String" -> "", "sha256" -> "String" -> "", "data" -> "String" -> ""},
  driveHandle[#] &, "JSON"]
```

## DESCRIPTION

Declares the fields of a request (all strings; all but `mode` default to empty) and answers in JSON. Deployed public at `https://www.wolframcloud.com/obj/ccn/DriveKernel` by [ffDriveKernelSave(3W)](ffDriveKernelSave.md); it runs with the owner's (`ccn`) rights, which is how it reads `Drive/customers` and writes the inbox.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[drivekernel-ping(7)](drivekernel-ping.md), [drivekernel-put(7)](drivekernel-put.md), [ffDriveKernelSave(3W)](ffDriveKernelSave.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVEKERNEL(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
