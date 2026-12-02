<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVESETACTIVE(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVESETACTIVE(3W)</span></div>

## NAME

**driveSetActive** — stop or restart a customer (owner, ccn)

## SYNOPSIS

```
driveSetActive[id, True | False]
```

## DESCRIPTION

Sets the customer's `active` flag in `Drive/customers`. With False, DriveKernel answers "refused" at once; the customer's drive keeps the files waiting and sends them if the customer is made active again.

## ARGUMENTS

- **`id`**: an existing customer's ID.
- **`flag`**: `True` or `False`.

## RETURN VALUE

`{id, flag}`, or a string beginning `"Refused: "`.

## EXAMPLES

```wolfram
driveSetActive["ccn-test", False]   (* the test key was in the chat *)
```

## SOURCE

`notebook_ccn.nb` cell 3 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 2.

## SEE ALSO

[driveAddCustomer(3W)](driveAddCustomer.md), [driveListCustomers(3W)](driveListCustomers.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVESETACTIVE(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
