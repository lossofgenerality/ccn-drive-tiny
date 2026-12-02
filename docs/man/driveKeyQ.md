<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVEKEYQ(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVEKEYQ(3W)</span></div>

## NAME

**driveKeyQ** — does this key belong to this active customer?

## SYNOPSIS

```
driveKeyQ[id, key]
```

## DESCRIPTION

True when `id` is valid, `key` is a non-empty string, the customer exists and is active, and `Hash[key, "SHA256", "HexString"]` equals the stored SHA-256.

## ARGUMENTS

- **`id`**: the customer ID.
- **`key`**: the key as sent.

## RETURN VALUE

`True` or `False`.

## NOTES

A single wrong character, a space or a line break in the key gives False (DriveKernel answers "refused").

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[driveCustomers(3W)](driveCustomers.md), [drivePut(3W)](drivePut.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVEKEYQ(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
