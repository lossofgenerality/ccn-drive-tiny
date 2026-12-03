<img src="ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny: system requirements and limitations

*Version 1.0a2, 2 December 2026. By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory.*

## 1. Customer's computer

### 1.1. macOS

1.1.1. **Tested:** the owner's Mac, Apple silicon (arm64), 2 December 2026.
1.1.2. **Expected to work:** any Mac with APFS sparse bundles (macOS 10.13 High Sierra or later), Intel or Apple silicon. Not yet tried on anything but the tested Mac.
1.1.3. **Uses only what macOS includes:** bash, curl, `hdiutil`, `launchctl`, `shasum`, `base64`. No Homebrew, no drivers, no administrator rights.
1.1.4. **Disk space:** up to 2 GB for the drive (it takes only what it holds) plus the files waiting.
1.1.5. **Permission:** macOS may ask whether "bash" may use files on a removable volume; it must be allowed.

### 1.2. Windows

1.2.1. **Expected to work:** Windows 10 and 11, with Windows PowerShell 5.1 (included). **Not yet tried on a PC.** The uploader passes its 16 tests (`tests/test_windows_uploader.sh`) in PowerShell 7 on Linux, 3 December 2026: names with accents and Japanese kept, offline and back online, Too large, a wrong key. Not covered there: the drive letter (`subst`), the Startup shortcut, `install.ps1`, and Windows PowerShell 5.1 itself.
1.2.2. **Uses only what Windows includes:** PowerShell 5.1, `subst`, `icacls`. No drivers, no administrator rights.
1.2.3. **A free drive letter** among `K J L M N P … Z`.
1.2.4. **PowerShell scripts must be allowed** for the user: the installer runs them with `-ExecutionPolicy Bypass`; a company policy that forbids this stops the installation.

### 1.3. Network

1.3.1. Outgoing HTTPS (port 443) to `www.wolframcloud.com`. Nothing incoming; no LAN; no VPN.
1.3.2. A company proxy or firewall that blocks `www.wolframcloud.com` stops uploads (files wait on the drive).

## 2. CCN's side

2.1. **Wolfram Cloud accounts:** `ccn` (holds DriveKernel and the files; a Basic account) and `ccn2` (reads them), with the group `ccn2-insiders` in `ccn` containing `ccn2`.
2.2. **The owner's Mac:** Wolfram desktop (15.0 used), to run `ff_drivekernel.nb` and `notebook_ccn.nb`.
2.3. **Storage:** every uploaded file is kept in `ccn`; the account's storage allowance limits the total (not yet measured).

## 3. Limitations (1.0a2)

3.1. **One way only:** files go to CCN; nothing comes back to the customer, and the drive shows only the customer's own copies in `Uploaded`.
3.2. **10 MB a file.** Larger files go to `Too large` and stay there. The Cloud's own request limit near 13.5 MB (10 MB in base64) has not been tried.
3.3. **Not a synchronised folder:** a file changed after it was uploaded is not sent again unless it is placed at the top of the drive again; each upload is a new copy in the Cloud.
3.4. **`Uploaded` keeps everything:** the customer empties it when they wish; on the Mac the drive grows to 2 GB at most.
3.5. **5 to 10 seconds** from saving to sending; a file being written slowly for longer than 5 s without change may be sent before it is finished (very rare for saved documents).
3.6. **Files saved straight into `Uploaded` are never sent** (seen on 2 December: `Untitled 18.rtf`).
3.7. **Mac:** the drive is a disk image in the user's Library; it is mounted at sign-in. Ejecting it pauses uploads until it is mounted again (the uploader re-attaches it within 5 s).
3.8. **Windows:** the drive letter is a `subst` of a folder; some programs that check for network or removable drives treat it as local (this is intended).
3.9. **No Linux, iPhone, iPad or Android client.**
3.10. **One customer per computer user:** one ID and key per installation.
3.11. **Keys:** a customer who loses the key needs a new customer ID from CCN (keys cannot be shown again).
3.12. **The Cloud:** availability, speed and storage depend on the Wolfram Cloud; DriveKernel adds a few seconds per file.
3.13. **Not yet confirmed live:** the offline test, the `Too large` test on the Mac, reading and SHA-256 checking from `ccn2`, and everything on Windows (functional specification, AC-7 to AC-10).

## 4. Privacy and security notes

4.1. Files travel over HTTPS and are stored private in `ccn`, readable only by `ccn2-insiders`. They are not encrypted at rest by CCN Drive Tiny beyond what the Wolfram Cloud provides.
4.2. The customer's key is on their computer, readable by their user account only; anyone using that account can upload as that customer (and only upload).
4.3. A stopped customer (`driveSetActive[id, False]`) is refused at once.

---
© Computational Classnotes · CC BY-NC-SA 4.0
