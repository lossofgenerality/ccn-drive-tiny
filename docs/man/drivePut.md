<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# drivePut(3W)

`drivePut(3W)` · CCN Drive Tiny manual · Wolfram Language functions · `drivePut(3W)`

## NAME

**drivePut** — check and store one uploaded file

## SYNOPSIS

```
drivePut[<|"id" -> …, "key" -> …, "name" -> …, "sha256" -> …, "data" -> …|>]
```

## DESCRIPTION

The work behind `mode=put`. In order: driveKeyQ(3W); base64 decoding; the size against `driveMaxBytes`; the SHA-256; the folder from driveStamp(3W) and the name from driveSafeName(3W); `CloudExport` of the bytes (format `"Byte"`, or `"String"` for an empty file) with "Read" for `ccn2-insiders`; `FileExistsQ` on the result; driveShareFolders(3W) on the inbox, the customer's folder and the new folder.

## ARGUMENTS

- **`the association`**: the request's fields, as given by APIFunction.

## RETURN VALUE

`<|"ok" -> True, "stored" -> path, "address" -> url, "bytes" -> n, "sha256" -> hex|>`, or driveFail(3W).

## ERRORS

- **refused**: driveKeyQ False.
- **data is not base64**: the data field is not standard base64.
- **too large**: more than driveMaxBytes after decoding.
- **sha256 does not match**: the decoded bytes are not the file the uploader described.
- **not stored**: CloudExport failed or the file does not exist afterwards.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

drivekernel-put(7), driveHandle(3W)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
