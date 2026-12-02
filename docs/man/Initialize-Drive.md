<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>INITIALIZE-DRIVE(3S)</span><span>CCN Drive Tiny Manual</span><span>INITIALIZE-DRIVE(3S)</span></div>

## NAME

**Initialize-Drive** — make the drive folder and its drive letter

## SYNOPSIS

```
Initialize-Drive
```

## DESCRIPTION

Makes `Drive`, `Drive\Uploaded` and `Drive\Too large` if missing; if the drive letter is not present, gives it to the folder with `subst.exe` and logs it.

## RETURN VALUE

Nothing.

## SOURCE

`windows/ccn-drive-uploader.ps1` (GitHub ccn-drive-tiny; installed copy in `%LOCALAPPDATA%\CCN Drive Tiny\`).

## SEE ALSO

[ccn-drive-uploader.ps1(1)](ccn-drive-uploader.ps1.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>INITIALIZE-DRIVE(3S)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
