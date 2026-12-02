<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveHandle(3W)

`driveHandle(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveHandle(3W)`

## NAME

**driveHandle** — dispatch a DriveKernel request by its mode

## SYNOPSIS

```
driveHandle[assoc]
```

## DESCRIPTION

`ping` → the service and version; `put` → drivePut(3W); anything else → `driveFail["unknown mode"]`.

## ARGUMENTS

- **`assoc`**: the request's fields.

## RETURN VALUE

An association, turned into JSON by driveKernel(3W).

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

driveKernel(3W), drivePut(3W)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
