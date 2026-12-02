<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>TEST-FREE(3S)</span><span>CCN Drive Tiny Manual</span><span>TEST-FREE(3S)</span></div>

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

[ccn-drive-uploader.ps1(1)](ccn-drive-uploader.ps1.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>TEST-FREE(3S)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
