<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# Initialize-Drive(3S)

`Initialize-Drive(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `Initialize-Drive(3S)`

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

ccn-drive-uploader.ps1(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
