<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# driveSafeName(3W)

`driveSafeName(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `driveSafeName(3W)`

## NAME

**driveSafeName** — make a sent file name safe to store

## SYNOPSIS

```
driveSafeName[name]
```

## DESCRIPTION

Splits `name` at `/`; drops empty parts, `.` and `..` (so a name can never climb out of its folder); replaces `\ : " < > | ?` and control characters with `_`; cuts each part to 100 characters; keeps at most 8 parts. Anything that is not a string, or nothing left, gives `file`.

## ARGUMENTS

- **`name`**: the name as sent.

## RETURN VALUE

A string.

## EXAMPLES

```wolfram
driveSafeName["sub/../a:b?.txt"]  (* "sub/a_b_.txt" *)
driveSafeName["../../"]          (* "file" *)
driveSafeName["photo one.jpg"]   (* "photo one.jpg" *)
```

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

drivePut(3W)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
