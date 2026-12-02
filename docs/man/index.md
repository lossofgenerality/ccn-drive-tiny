<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny manual: the pages

*One page per function, script, web call and file, like a Linux manual. 2 December 2026, version 1.0a2.*

## Section 7: Web interface (DriveKernel)

- [DriveKernel mode=ping](drivekernel-ping.md) — say whether DriveKernel is live
- [DriveKernel mode=put](drivekernel-put.md) — store one file in the customer's inbox

## Section 3W: Wolfram Language functions

- [driveAccountQ](driveAccountQ.md) — is this session signed in to ccn?
- [driveAddCustomer](driveAddCustomer.md) — make a customer and show its key once (owner, ccn)
- [driveCustomers](driveCustomers.md) — the customer list, as stored
- [driveFail](driveFail.md) — DriveKernel's failure answer
- [driveHandle](driveHandle.md) — dispatch a DriveKernel request by its mode
- [driveIdQ](driveIdQ.md) — is this a valid customer ID?
- [driveKernel](driveKernel.md) — the APIFunction deployed as DriveKernel
- [driveKeyQ](driveKeyQ.md) — does this key belong to this active customer?
- [driveListCustomers](driveListCustomers.md) — list customers, never keys
- [drivePut](drivePut.md) — check and store one uploaded file
- [driveSafeName](driveSafeName.md) — make a sent file name safe to store
- [driveSetActive](driveSetActive.md) — stop or restart a customer (owner, ccn)
- [driveShareAll](driveShareAll.md) — let ccn2-insiders read every inbox folder stored so far
- [driveShareFolders](driveShareFolders.md) — let ccn2-insiders read these folders
- [driveStamp](driveStamp.md) — the name of a new upload folder
- [driveVersion, driveRoot, driveMaxBytes](drive-constants.md) — DriveKernel's fixed values
- [ffDriveKernelSave](ffDriveKernelSave.md) — release DriveKernel (owner, account ccn)

## Section 1: Commands and scripts

- [ccn-drive-uploader.ps1](ccn-drive-uploader.ps1.md) — the Windows uploader
- [ccn-drive-uploader.sh](ccn-drive-uploader.sh.md) — the macOS uploader
- [install.cmd, install.ps1](install.ps1.md) — install CCN Drive on Windows
- [install.sh, Install CCN Drive.command](install.sh.md) — install CCN Drive on a Mac
- [mock_drivekernel.py](mock_drivekernel.py.md) — a stand-in DriveKernel for tests
- [test_macos_uploader.sh](test_macos_uploader.sh.md) — test the macOS uploader

## Section 3S: Shell and PowerShell functions

- [b64_of](b64_of.md) — a file in base64
- [destination](destination.md) — where a sent file goes, without overwriting
- [ensure_volume](ensure_volume.md) — make sure CCN Drive is mounted
- [file_mtime](file_mtime.md) — a file's modification time
- [file_size](file_size.md) — a file's size
- [Get-Destination](Get-Destination.md) — where a sent file goes, without overwriting
- [Initialize-Drive](Initialize-Drive.md) — make the drive folder and its drive letter
- [Invoke-Pass](Invoke-Pass.md) — one look at the drive
- [log](log.md) — write a line to the uploader's log
- [one_pass](one_pass.md) — one look at the drive
- [sha256_of](sha256_of.md) — a file's SHA-256
- [Test-Free](Test-Free.md) — is the file closed by every other program?
- [upload](upload.md) — send one file to DriveKernel
- [Write-Log](Write-Log.md) — write a line to the uploader's log

## Section 5: Files and formats

- [Drive/customers, Drive/inbox](drive-storage.md) — what DriveKernel keeps in account ccn
- [ff_drivekernel.nb, notebook_ccn.nb](drive-notebooks.md) — the owner's Wolfram notebooks

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
