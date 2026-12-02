<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVE-STORAGE(5)</span><span>CCN Drive Tiny Manual</span><span>DRIVE-STORAGE(5)</span></div>

## NAME

**Drive/customers, Drive/inbox** — what DriveKernel keeps in account ccn

## SYNOPSIS

```
https://www.wolframcloud.com/obj/ccn/Drive/customers
https://www.wolframcloud.com/obj/ccn/Drive/inbox/<id>/<yyyyMMdd-HHmmss>-<4 hex>/<name>
```

## DESCRIPTION

`Drive/customers`: private; an association `id -> <|"sha256", "active", "added"|>`. `Drive/inbox/…`: each uploaded file, byte for byte; the file and its folders private with "Read" for `ccn2-insiders`.

## EXAMPLES

From `ccn2`:
```wolfram
CloudObjects["https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test"]
```

## SOURCE

Written by DriveKernel and by [driveAddCustomer(3W)](driveAddCustomer.md).

## SEE ALSO

[drivePut(3W)](drivePut.md), [driveCustomers(3W)](driveCustomers.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVE-STORAGE(5)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
