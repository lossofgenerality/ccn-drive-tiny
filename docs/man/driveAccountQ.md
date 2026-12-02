<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVEACCOUNTQ(3W)</span><span>CCN Drive Tiny Manual</span><span>DRIVEACCOUNTQ(3W)</span></div>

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

[ffDriveKernelSave(3W)](ffDriveKernelSave.md), [driveAddCustomer(3W)](driveAddCustomer.md), [driveSetActive(3W)](driveSetActive.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVEACCOUNTQ(3W)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
