<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVECUSTOMERS(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVECUSTOMERS(3W)</span></div>

## NAME

**driveCustomers** — the customer list, as stored

## SYNOPSIS

```
driveCustomers[]
```

## DESCRIPTION

Reads the private object `Drive/customers` in account `ccn`. Each customer is `id -> <|"sha256" -> <hex SHA-256 of the key>, "active" -> True|False, "added" -> <ISO date-time, UTC>|>`. Keys themselves are never stored.

## RETURN VALUE

An `Association`; `<||>` if the object is missing or unreadable.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[driveKeyQ(3W)](driveKeyQ.md), [driveAddCustomer(3W)](driveAddCustomer.md), [driveListCustomers(3W)](driveListCustomers.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVECUSTOMERS(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
