<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>INTRO(0)</span><span>CCN Drive Tiny Manual</span><span>INTRO(0)</span></div>

## NAME

**CCN Drive Tiny manual** — one page per function, script, web call and file, in the style of the Unix manual pages.

## SECTIONS

### Section 7: Web interface (DriveKernel)

- [DriveKernel mode=ping(7)](drivekernel-ping.md) — say whether DriveKernel is live
- [DriveKernel mode=put(7)](drivekernel-put.md) — store one file in the customer's inbox

### Section 3W: Wolfram Language functions

- [driveAccountQ(3W)](driveAccountQ.md) — is this session signed in to ccn?
- [driveAddCustomer(3W)](driveAddCustomer.md) — make a customer and show its key once (owner, ccn)
- [driveCustomers(3W)](driveCustomers.md) — the customer list, as stored
- [driveFail(3W)](driveFail.md) — DriveKernel's failure answer
- [driveHandle(3W)](driveHandle.md) — dispatch a DriveKernel request by its mode
- [driveIdQ(3W)](driveIdQ.md) — is this a valid customer ID?
- [driveKernel(3W)](driveKernel.md) — the APIFunction deployed as DriveKernel
- [driveKeyQ(3W)](driveKeyQ.md) — does this key belong to this active customer?
- [driveListCustomers(3W)](driveListCustomers.md) — list customers, never keys
- [drivePut(3W)](drivePut.md) — check and store one uploaded file
- [driveSafeName(3W)](driveSafeName.md) — make a sent file name safe to store
- [driveSetActive(3W)](driveSetActive.md) — stop or restart a customer (owner, ccn)
- [driveShareAll(3W)](driveShareAll.md) — let ccn2-insiders read every inbox folder stored so far
- [driveShareFolders(3W)](driveShareFolders.md) — let ccn2-insiders read these folders
- [driveStamp(3W)](driveStamp.md) — the name of a new upload folder
- [driveVersion, driveRoot, driveMaxBytes(3W)](drive-constants.md) — DriveKernel's fixed values
- [ffDriveKernelSave(3W)](ffDriveKernelSave.md) — release DriveKernel (owner, account ccn)

### Section 1: Commands and scripts

- [ccn-drive-uploader.ps1(1)](ccn-drive-uploader.ps1.md) — the Windows uploader
- [ccn-drive-uploader.sh(1)](ccn-drive-uploader.sh.md) — the macOS uploader
- [install.cmd, install.ps1(1)](install.ps1.md) — install CCN Drive on Windows
- [install.sh, Install CCN Drive.command(1)](install.sh.md) — install CCN Drive on a Mac
- [mock_drivekernel.py(1)](mock_drivekernel.py.md) — a stand-in DriveKernel for tests
- [test_macos_uploader.sh(1)](test_macos_uploader.sh.md) — test the macOS uploader

### Section 3S: Shell and PowerShell functions

- [b64_of(3S)](b64_of.md) — a file in base64
- [destination(3S)](destination.md) — where a sent file goes, without overwriting
- [ensure_volume(3S)](ensure_volume.md) — make sure CCN Drive is mounted
- [file_mtime(3S)](file_mtime.md) — a file's modification time
- [file_size(3S)](file_size.md) — a file's size
- [Get-Destination(3S)](Get-Destination.md) — where a sent file goes, without overwriting
- [Initialize-Drive(3S)](Initialize-Drive.md) — make the drive folder and its drive letter
- [Invoke-Pass(3S)](Invoke-Pass.md) — one look at the drive
- [log(3S)](log.md) — write a line to the uploader's log
- [one_pass(3S)](one_pass.md) — one look at the drive
- [sha256_of(3S)](sha256_of.md) — a file's SHA-256
- [Test-Free(3S)](Test-Free.md) — is the file closed by every other program?
- [upload(3S)](upload.md) — send one file to DriveKernel
- [Write-Log(3S)](Write-Log.md) — write a line to the uploader's log

### Section 5: Files and formats

- [Drive/customers, Drive/inbox(5)](drive-storage.md) — what DriveKernel keeps in account ccn
- [ff_drivekernel.nb, notebook_ccn.nb(5)](drive-notebooks.md) — the owner's Wolfram notebooks

## READING THEM IN A TERMINAL

The same pages in Linux man format are in `docs/man/roff/`:

```
man -M docs/man/roff drivePut          # or: man docs/man/roff/man3/drivePut.3w
man -M docs/man/roff -k drive         # needs: mandb docs/man/roff
```

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
