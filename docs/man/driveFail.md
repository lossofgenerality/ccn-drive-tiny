<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveFail(3W)

`driveFail(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveFail(3W)`

## NAME

**driveFail** — DriveKernel's failure answer

## SYNOPSIS

```
driveFail[msg]
```

## DESCRIPTION

Builds the answer for a refused request.

## ARGUMENTS

- **`msg`**: the reason, a string.

## RETURN VALUE

`<|"ok" -> False, "error" -> msg|>`.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

drivekernel-put(7)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
