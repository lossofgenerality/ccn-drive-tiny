<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVEADDCUSTOMER(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVEADDCUSTOMER(3W)</span></div>

## NAME

**driveAddCustomer** — make a customer and show its key once (owner, ccn)

## SYNOPSIS

```
driveAddCustomer[id]
```

## DESCRIPTION

Refuses unless signed in to `ccn`, unless `id` is valid ([driveIdQ(3W)](driveIdQ.md)), and if the customer exists already. Makes a key of 32 random bytes (`GenerateSymmetricKey[]`), written as 64 hexadecimal characters; stores only its SHA-256, active, with the date, in `Drive/customers`; returns the ID and the key.

## ARGUMENTS

- **`id`**: the new customer's ID.

## RETURN VALUE

`<|"id" -> id, "key" -> "<64 hex>"|>`, or a string beginning `"Refused: "`.

## EXAMPLES

```wolfram
driveAddCustomer["ccn-test-2"]
```

## NOTES

The key is shown only here. Copy it, then close the notebook **without saving**. Give the customer the ID and the key by two different routes; never by chat.

## SOURCE

`notebook_ccn.nb` cell 3 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 2.

## SEE ALSO

[driveSetActive(3W)](driveSetActive.md), [driveListCustomers(3W)](driveListCustomers.md), [drive-notebooks(5)](drive-notebooks.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVEADDCUSTOMER(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
