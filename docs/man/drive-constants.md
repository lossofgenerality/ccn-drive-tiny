<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVE-CONSTANTS(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVE-CONSTANTS(3W)</span></div>

## NAME

**driveVersion, driveRoot, driveMaxBytes** — DriveKernel's fixed values

## SYNOPSIS

```
driveVersion = "1.0a2"
driveRoot = "Drive"
driveMaxBytes = 10485760
```

## DESCRIPTION

`driveVersion` is reported by `mode=ping`. `driveRoot` is the folder, in account `ccn`, that holds `customers` and `inbox`. `driveMaxBytes` is the largest file accepted (10 MiB); the uploaders use the same limit.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[drivePut(3W)](drivePut.md), [drivekernel-ping(7)](drivekernel-ping.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVE-CONSTANTS(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
