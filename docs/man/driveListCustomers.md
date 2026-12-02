<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVELISTCUSTOMERS(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVELISTCUSTOMERS(3W)</span></div>

## NAME

**driveListCustomers** — list customers, never keys

## SYNOPSIS

```
driveListCustomers[]
```

## DESCRIPTION

Lists each customer's ID, whether active, and when added.

## RETURN VALUE

`{{id, active, added}, …}`, e.g. `{{"ccn-test", True, "2026-12-02T20:27:22"}}`.

## SOURCE

`notebook_ccn.nb` cell 3 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 2.

## SEE ALSO

[driveAddCustomer(3W)](driveAddCustomer.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVELISTCUSTOMERS(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
