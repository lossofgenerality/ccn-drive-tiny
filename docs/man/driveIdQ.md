<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveIdQ(3W)

`driveIdQ(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveIdQ(3W)`

## NAME

**driveIdQ** — is this a valid customer ID?

## SYNOPSIS

```
driveIdQ[id]
```

## DESCRIPTION

True if `id` is a string of 1 to 40 characters from `a`–`z`, `0`–`9` and `-`, starting with a letter or digit (regular expression `[a-z0-9][a-z0-9-]{0,39}`). The ID becomes a folder name in the inbox, so nothing else is allowed.

## ARGUMENTS

- **`id`**: any expression.

## RETURN VALUE

`True` or `False`.

## EXAMPLES

```wolfram
driveIdQ["sfx-ray"]  (* True *)
driveIdQ["Bad"]      (* False *)
driveIdQ["-x"]       (* False *)
```

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

driveKeyQ(3W), driveAddCustomer(3W)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
