<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveKernel(3W)

`driveKernel(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveKernel(3W)`

## NAME

**driveKernel** — the APIFunction deployed as DriveKernel

## SYNOPSIS

```
driveKernel = APIFunction[{"mode" -> "String", "id" -> "String" -> "", "key" -> "String" -> "",
  "name" -> "String" -> "", "sha256" -> "String" -> "", "data" -> "String" -> ""},
  driveHandle[#] &, "JSON"]
```

## DESCRIPTION

Declares the fields of a request (all strings; all but `mode` default to empty) and answers in JSON. Deployed public at `https://www.wolframcloud.com/obj/ccn/DriveKernel` by ffDriveKernelSave(3W); it runs with the owner's (`ccn`) rights, which is how it reads `Drive/customers` and writes the inbox.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

drivekernel-ping(7), drivekernel-put(7), ffDriveKernelSave(3W)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
