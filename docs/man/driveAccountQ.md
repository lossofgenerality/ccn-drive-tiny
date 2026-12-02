<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveAccountQ(3W)

`driveAccountQ(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveAccountQ(3W)`

## NAME

**driveAccountQ** — is this session signed in to ccn?

## SYNOPSIS

```
driveAccountQ[]
```

## DESCRIPTION

True if the session's Cloud account is `ccn`: the address of `CloudObject["DriveKernel"]` must begin `https://www.wolframcloud.com/obj/ccn/`. Every function that writes refuses when it is False (the account guard).

## RETURN VALUE

`True` or `False`.

## EXAMPLES

```wolfram
driveAccountQ[]   (* True only when signed in to ccn *)
```

## NOTES

`ccn2` addresses begin `…/obj/ccn2/`, which does not match `…/obj/ccn/`.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

ffDriveKernelSave(3W), driveAddCustomer(3W), driveSetActive(3W)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
