<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVEHANDLE(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVEHANDLE(3W)</span></div>

## NAME

**driveHandle** — dispatch a DriveKernel request by its mode

## SYNOPSIS

```
driveHandle[assoc]
```

## DESCRIPTION

`ping` → the service and version; `put` → [drivePut(3W)](drivePut.md); anything else → `driveFail["unknown mode"]`.

## ARGUMENTS

- **`assoc`**: the request's fields.

## RETURN VALUE

An association, turned into JSON by [driveKernel(3W)](driveKernel.md).

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[driveKernel(3W)](driveKernel.md), [drivePut(3W)](drivePut.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVEHANDLE(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
