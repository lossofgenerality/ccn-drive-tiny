<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# install.cmd, install.ps1(1)

`install.cmd(1)` · CCN Drive Tiny manual · Commands and scripts · `install.cmd(1)`

## NAME

**install.cmd, install.ps1** — install CCN Drive on Windows

## SYNOPSIS

```
double-click  windows\install.cmd
(runs: powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1)
```

## DESCRIPTION

Asks for the ID and key (hidden), unless `config.json` exists; picks the first free drive letter of `K J L M N P … Z`; writes `config.json` readable by the user only (`icacls`); copies the uploader; names the drive "CCN Drive" in File Explorer (HKCU); puts a hidden-window shortcut "CCN Drive Tiny" in the user's Startup folder and starts it. No administrator rights.

## FILES

- `%LOCALAPPDATA%\CCN Drive Tiny\config.json`: `url`, `id`, `key`, `letter` (optional `maxBytes`, `settleSeconds`, `pollSeconds`).
- `%LOCALAPPDATA%\CCN Drive Tiny\Drive\`: the folder shown as the drive.
- `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\CCN Drive Tiny.lnk`: starts the uploader at sign-in.

## NOTES

Not yet tried on a Windows PC (2 December 2026).

## SOURCE

`windows/install.cmd`, `windows/install.ps1`.

## SEE ALSO

ccn-drive-uploader.ps1(1), install.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
