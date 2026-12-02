<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVESTAMP(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVESTAMP(3W)</span></div>

## NAME

**driveStamp** — the name of a new upload folder

## SYNOPSIS

```
driveStamp[]
```

## DESCRIPTION

The current time in UTC as `yyyyMMdd-HHmmss`, a hyphen, and 4 random hexadecimal digits, e.g. `20261202-224525-0f10`. One folder per upload; the digits keep two uploads in the same second apart.

## RETURN VALUE

A 20-character string.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[drivePut(3W)](drivePut.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVESTAMP(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
