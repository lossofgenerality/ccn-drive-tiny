<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveAddCustomer(3W)

`driveAddCustomer(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveAddCustomer(3W)`

## NAME

**driveAddCustomer** — make a customer and show its key once (owner, ccn)

## SYNOPSIS

```
driveAddCustomer[id]
```

## DESCRIPTION

Refuses unless signed in to `ccn`, unless `id` is valid (driveIdQ(3W)), and if the customer exists already. Makes a key of 32 random bytes (`GenerateSymmetricKey[]`), written as 64 hexadecimal characters; stores only its SHA-256, active, with the date, in `Drive/customers`; returns the ID and the key.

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

driveSetActive(3W), driveListCustomers(3W), drive-notebooks(5)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
