<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# Test-Free(3S)

`Test-Free(3S)` · CCN Drive Tiny manual · Shell and PowerShell functions · `Test-Free(3S)`

## NAME

**Test-Free** — is the file closed by every other program?

## SYNOPSIS

```
Test-Free <path>
```

## DESCRIPTION

Opens the file for reading with no sharing; if that fails, another program still has it open.

## RETURN VALUE

`$true` or `$false`.

## SOURCE

`windows/ccn-drive-uploader.ps1` (GitHub ccn-drive-tiny; installed copy in `%LOCALAPPDATA%\CCN Drive Tiny\`).

## SEE ALSO

ccn-drive-uploader.ps1(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
