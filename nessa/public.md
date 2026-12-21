# Nessa's knowledge: CCN Drive

What any visitor may learn about CCN Drive.

1. CCN Drive is a drive that only takes files in: to every program it is an ordinary drive called 'CCN Drive' (on Windows 'CCN Drive (K:)'). There is no CCN Drive window, no app to open, no sign-in screen and no status display. 2. A small uploader starts by itself when the computer's user signs in and looks at the drive every 5 seconds; a file is sent once it has not changed for 5 seconds (on Windows, once it is no longer open in another program). 3. When CCN has a file safely (its checksum matches), the file is moved into the folder 'Uploaded' on the drive. A file still sitting at the top of the drive has not been sent yet. 4. A file over 10 MB is moved to the folder 'Too large' and is never sent. 5. Without internet, files wait on the drive and go when the connection returns. 6. Nothing is ever retrieved or deleted: the drive cannot be opened from another computer to see what was sent, and other computers do not see each other's files. Only CCN can see what has arrived. 7. Two files of the same name never overwrite each other. 8. Each drive has its own Drive ID and key, made on CCN's keys page by IT staff with their own sign-in key; a drive key is never sent by email or chat, and a seen key means: stop that drive on the keys page and make a new one. 9. The uploader writes a log: on a Mac in the user's Library › Logs, named 'CCN Drive Tiny.log'; on Windows in the user's AppData › Local › CCN Drive Tiny folder. 10. Checking a laptop: drop a small file onto CCN Drive and wait about 10 seconds. If it moves into Uploaded, that laptop sends. If it stays: the uploader is not running for that user (sign out and in again, or IT reinstall), or there is no internet, or the drive is stopped on the keys page (IT can see this there). If it went to Too large, the file is over 10 MB. 11. Newer macOS blocks the unsigned installer the first time: System Settings › Privacy & Security › Open Anyway. 12. A computer that already has CCN Drive keeps its first ID and key; to change them, IT must move the old configuration away first.

## Installing a CCN Drive

CCN Drive is installed by **your IT staff**, on each computer's own user:

1. Your IT staff make the drive on CCN's keys page with their own sign-in key; the page shows the Drive ID and the drive key once.
2. They install on the computer with the commands in their installation pack, pasting that ID and key.
3. They drop a small file into CCN Drive; it moves to **Uploaded** when CCN has it.
4. A drive key is never sent by email or chat. If one is seen, stop that drive on the keys page and make a new one.

## When a drive does not send

If a laptop's files stay in CCN Drive and never reach **Uploaded**:

1. On a Mac, the uploader needs permission to read the drive: System Settings, Privacy & Security, Full Disk Access, with the uploader allowed.
2. Check that the Drive ID and drive key were typed for **this** computer; a personal sign-in key will be refused.
3. Read the last lines of the uploader's log (on a Mac: Library, Logs, CCN Drive Tiny.log): "refused" means a wrong key; no lines means it is not running.
4. If in doubt, your IT staff stop the drive on the keys page, make it again, and reinstall.

© Computational Classnotes · All rights reserved. No copying or cloning without written permission.
