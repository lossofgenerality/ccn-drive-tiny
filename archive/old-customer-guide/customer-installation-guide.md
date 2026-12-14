<img src="ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive: installation and use, for Mac and Windows

*Version 1.0a2, 2 December 2026. Computational Classnotes.*

## 1. What CCN Drive is

1.1. **CCN Drive is a drive on your computer for sending files to Computational Classnotes (CCN).** Anything you save or drag onto it is sent to CCN over a secure connection. After it has arrived, it is moved to the drive's **Uploaded** folder, so you can always see what you have sent.

1.2. **Features:**
   1.2.1. **Works like any drive.** Save to it from any program (File › Save, Save As, Export), or drag files onto it in Finder or File Explorer.
   1.2.2. **Nothing to remember.** Files are sent by themselves, a few seconds after you save them.
   1.2.3. **Every file checked.** CCN confirms that each file arrived complete and unchanged before it is moved to **Uploaded**; otherwise it is sent again.
   1.2.4. **Nothing is deleted.** Your sent files stay in **Uploaded** until you remove them.
   1.2.5. **Works without internet, too.** Files wait on the drive and are sent as soon as you are online.
   1.2.6. **Folders are kept.** A folder dragged onto the drive arrives at CCN with its sub-folders.
   1.2.7. **Nothing extra to install.** Only what macOS and Windows already include; no drivers, no administrator rights.
   1.2.8. **Private.** Only CCN can read your files; you are identified by your own ID and key.

## 2. What you need

2.1. **From CCN:**
   2.1.1. **Your CCN Drive ID**, for example `sfx-ray`.
   2.1.2. **Your CCN Drive key**, 64 letters and digits. CCN sends it separately from the ID. Keep it private, and do not send it to anyone by chat or email.
   2.1.3. **The installer folder:** `macos` for a Mac, or `windows` for a PC.
2.2. **Your computer:**
   2.2.1. **Mac:** macOS 10.13 or later, Intel or Apple silicon. About 2 GB of free disk space at most; the drive takes only the space its files use.
   2.2.2. **Windows:** Windows 10 or 11, with one free drive letter (normally `K:`). Your organisation must allow PowerShell scripts.
   2.2.3. **Internet:** secure web access (HTTPS) to `www.wolframcloud.com`. If your company network blocks it, ask your IT team to allow it.

## 3. Installing on a Mac

3.1. Open the `macos` folder you received, then double-click **Install CCN Drive.command**. If macOS says it is from an unidentified developer, right-click it, choose **Open**, then **Open** again.

3.2. A Terminal window opens and asks for your details:
```
CCN Drive Tiny: installation
Your CCN Drive ID (given by CCN):
```
Type your ID and press Return. Then:
```
Your CCN Drive key (given by CCN; not shown):
```
Paste your key and press Return. **Nothing appears while you paste; this is normal.**

3.3. The installer finishes with:
```
Made the volume CCN Drive (grows as needed, at most 2 GB).

Done. "CCN Drive" is in Finder's sidebar and in every Save dialogue.
Files put on it are sent to CCN and then moved to its Uploaded folder.
Log: ~/Library/Logs/CCN Drive Tiny.log

Press Return to close this window.
```
Press Return. When the window shows **[Process completed]**, close it.

3.4. If macOS asks whether **"bash"** may use files on a removable volume, click **Allow**. CCN Drive needs this to send your files.

3.5. **CCN Drive now appears in Finder's sidebar,** under Locations:

<img src="screenshots/mac-finder-sidebar.png" alt="CCN Drive in Finder's sidebar" width="215">

Open it: the drive holds your files, and the folders **Uploaded** and **Too large**. Here, three files have been sent:

<img src="screenshots/mac-finder-drive.png" alt="CCN Drive in Finder, with Uploaded and Too large" width="486">

3.6. **To check it (optional):** Disk Utility shows CCN Drive as an APFS volume, a disk image mounted at `/Volumes/CCN Drive`:

![CCN Drive in Disk Utility](screenshots/mac-disk-utility.png)

3.7. **If you run the installer again,** for example to install an update from CCN, it keeps your ID and key, and prints:
```
CCN Drive Tiny: installation
A configuration already exists; it is kept.

Done. "CCN Drive" is in Finder's sidebar and in every Save dialogue.
```

## 4. Installing on Windows

*Screenshots for Windows will be added after the first installation on a PC. The windows below show the text you will see.*

4.1. Copy the `windows` folder to your PC, open it, and double-click **install.cmd**.

4.2. A window opens and asks:
```
CCN Drive Tiny: installation
Your CCN Drive ID (given by CCN):
Your CCN Drive key (given by CCN; not shown):
```
Type your ID and press Enter, then paste your key and press Enter. The key is shown as asterisks.

4.3. It finishes with:
```
Done. Drive K: (CCN Drive) is in File Explorer and in every Save dialogue.
Files put on it are sent to CCN and then moved to its Uploaded folder.
Log: C:\Users\<you>\AppData\Local\CCN Drive Tiny\CCN Drive Tiny.log
Press any key to continue . . .
```
Press a key to close the window. Your drive letter may be different if `K:` was taken.

4.4. **CCN Drive (K:)** now appears under **This PC** in File Explorer, and in every Save dialogue. It starts by itself whenever you sign in.

## 5. Using CCN Drive

5.1. **Save or drag a file to the top of CCN Drive,** not into **Uploaded**. A file put straight into **Uploaded** is never sent.
5.2. **Within about 10 seconds** the file moves into **Uploaded**. That means CCN has received it and checked it.
5.3. **A file larger than 10 MB** is moved to the **Too large** folder and is not sent. Contact CCN about large files.
5.4. **If you are offline,** the file stays where you put it, and goes as soon as you are back online.
5.5. **To see what was sent,** open the log. On a Mac, in Terminal:
```
tail -n 5 ~/Library/Logs/CCN\ Drive\ Tiny.log
```
On Windows, open `%LOCALAPPDATA%\CCN Drive Tiny\CCN Drive Tiny.log` in Notepad. Each sent file has a line like:
```
2026-12-02 22:45:26  uploaded: report.pdf -> https://www.wolframcloud.com/obj/ccn/Drive/inbox/…
```

## 6. If something is not right

| You see | What it means | What to do |
|---|---|---|
| The file stays at the top of the drive | Not sent yet: offline, or CCN refused it | Check your internet; read the log's last line |
| The log says `refused` | The ID or key is wrong, or CCN has paused your access | Contact CCN |
| The file is in **Too large** | It is over 10 MB | Contact CCN |
| CCN Drive is missing from Finder (Mac) | It was ejected | It comes back within a few seconds, or at your next sign-in |
| Terminal shows `[Process completed]` | The installer has finished | Close the window |
| `dquote>` in Terminal | A command was pasted with curly quotes | Press Control+C and type the command yourself |

## 7. Limitations

7.1. **Sending only.** CCN Drive sends files to CCN; it does not receive files from CCN.
7.2. **10 MB per file.**
7.3. **One copy per send.** Changing a file in **Uploaded** does not send it again. To send a new version, save it to the top of the drive.
7.4. **Uploaded keeps everything** until you remove it. On a Mac, the drive holds at most 2 GB.
7.5. **Mac and Windows only.** There is no version for Linux, iPhone, iPad or Android.
7.6. **One ID per installation.** Each person or team at your organisation should have their own ID and key from CCN.
7.7. **Lost key.** CCN cannot show a key again; it will give you a new ID and key.

## 8. Privacy and security

8.1. Files travel over HTTPS and are stored privately at CCN, readable only by CCN staff.
8.2. Your key is kept on your computer, readable only by your user account. Anyone signed in as you could send files with it, but could not read anything back.
8.3. If your key may have been seen by someone else, tell CCN. CCN can pause your access at once and give you a new key.

## 9. Stopping or removing CCN Drive

9.1. **Mac:** in Terminal, run `launchctl bootout gui/$(id -u)/com.compclassnotes.drive-tiny`, then eject CCN Drive in Finder. To remove it completely, move these to the Bin:
   9.1.1. `~/Library/Application Support/CCN Drive Tiny`
   9.1.2. `~/Library/LaunchAgents/com.compclassnotes.drive-tiny.plist`
9.2. **Windows:** press Win+R and type `shell:startup`. Delete the shortcut **CCN Drive Tiny**, then sign out and back in. To remove it completely, delete the folder `%LOCALAPPDATA%\CCN Drive Tiny`.
9.3. Removing CCN Drive deletes the copies in **Uploaded** on your computer. Files already sent stay at CCN.

## 10. Help

10.1. Contact your CCN contact person, and tell them your CCN Drive ID, never your key. If you can, include the last lines of the log.

---
© Computational Classnotes · CC BY-NC-SA 4.0
