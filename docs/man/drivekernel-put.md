<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVEKERNEL-PUT(7)</span><span>CCN Drive Tiny Manual</span><span>DRIVEKERNEL-PUT(7)</span></div>

## NAME

**DriveKernel mode=put** — store one file in the customer's inbox

## SYNOPSIS

```
POST https://www.wolframcloud.com/obj/ccn/DriveKernel
     mode=put  id=<customer ID>  key=<customer key>  name=<file name>
     sha256=<hex SHA-256 of the file>  data=<base64 of the file>
(application/x-www-form-urlencoded or multipart/form-data)
```

## DESCRIPTION

Checks, in order: the customer's ID and key (the key's SHA-256 against `Drive/customers`, and the customer active); that `data` is base64; the size (at most 10 485 760 bytes); that the SHA-256 of the decoded bytes equals `sha256`. Then stores the bytes unchanged at `Drive/inbox/<id>/<UTC yyyyMMdd-HHmmss>-<4 hex>/<name>` in account `ccn`, private with "Read" for `ccn2-insiders`; confirms that the stored file exists; gives the three folders above it "Read" for `ccn2-insiders`; answers with the address.

Each request is stored in its own new folder, so two uploads never overwrite each other. Nothing is read back, listed, replaced or deleted.

## ARGUMENTS

- **`mode`**: `put`.
- **`id`**: the customer's ID: 1 to 40 characters, `a`–`z`, `0`–`9` and `-`, starting with a letter or digit.
- **`key`**: the customer's key, 64 hexadecimal characters; sent only in the request body, over HTTPS.
- **`name`**: the file's name, with sub-folders separated by `/`; made safe by [driveSafeName(3W)](driveSafeName.md).
- **`sha256`**: the file's SHA-256 in hexadecimal (either case).
- **`data`**: the file's bytes in standard base64; empty for an empty file.

## RETURN VALUE

On success: `{"ok":true, "stored":"Drive/inbox/…", "address":"https://www.wolframcloud.com/obj/ccn/Drive/inbox/…", "bytes":<n>, "sha256":"<hex>"}`. The JSON escapes `/` as `\/`.

## ERRORS

- **`{"ok":false, "error":"refused"}`**: unknown or stopped ID, or wrong key.
- **`"data is not base64"`**: `data` could not be decoded.
- **`"too large"`**: more than 10 485 760 bytes.
- **`"sha256 does not match"`**: the bytes received are not the file described: the transfer was damaged.
- **`"not stored"`**: the Cloud did not keep the file; nothing was stored.
- **`"unknown mode"`**: `mode` is neither `ping` nor `put`.

## EXAMPLES

```
printf 'hello\n' > /tmp/h.txt
curl -s -X POST https://www.wolframcloud.com/obj/ccn/DriveKernel \
  --data-urlencode mode=put --data-urlencode id=ccn-test-2 --data-urlencode key@keyfile \
  --data-urlencode name=h.txt --data-urlencode sha256=$(shasum -a 256 /tmp/h.txt | cut -d' ' -f1) \
  --data-urlencode "data=$(base64 < /tmp/h.txt)"
```

## NOTES

The uploaders send at most one file per request. A request of about 13.5 MB (10 MB in base64) has not yet been tried against the Cloud's request limit; files of a few MB are the intended use.

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[drivekernel-ping(7)](drivekernel-ping.md), [drivePut(3W)](drivePut.md), [ccn-drive-uploader.sh(1)](ccn-drive-uploader.sh.md), [ccn-drive-uploader.ps1(1)](ccn-drive-uploader.ps1.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVEKERNEL-PUT(7)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
