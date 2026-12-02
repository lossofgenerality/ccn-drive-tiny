<img src="ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny: the Wolfram side and the notebooks

*Version 1.0a2, 2 December 2026. By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory. Everything that lives in the Wolfram Cloud and in the owner's notebooks. Function by function: `man/index.md`, section 3W. The code in full: `kernel/drivekernel-code.md` (GitHub ccn-drive-tiny).*

![The owner's notebooks](diagrams/release-and-customers.svg)

## 1. The accounts

1.1. **`ccn`, outside:** holds DriveKernel, the customer list and the uploaded files. Only code that people outside reach lives here (`common/cloud-accounts.md`).
1.2. **`ccn2`, inside, the usual state:** reads the uploads through the group **`ccn2-insiders`** (in `ccn`, member `ccn2`). Nothing in `ccn` may read `ccn2`.
1.3. **The mode rule:** every request to the owner starts with the mode line, e.g. `mode = ccn`; the owner signs in, runs, and signs back in to `ccn2`. Check with `First[CloudObject["x"]]` (must begin `…/obj/ccn/` or `…/obj/ccn2/`).
1.4. **Claude never signs in, switches, writes, deploys or deletes in the Cloud.** All writes are the owner's, from the notebooks below.

## 2. What is in `ccn`

| Address (`https://www.wolframcloud.com/obj/ccn/…`) | What | Who writes | Permissions |
|---|---|---|---|
| `DriveKernel` | the public API | ffDriveKernelSave(3W) | Public (execute) |
| `AI/freeform/ff/drivekernel/<function>` | each function, saved | ffDriveKernelSave(3W) | private |
| `AI/freeform/ff/drivekernel/DriveKernelBundle` | all values and functions | ffDriveKernelSave(3W) | private |
| `Drive/customers` | `id -> <|"sha256", "active", "added"|>` | driveAddCustomer(3W), driveSetActive(3W) | private |
| `Drive/inbox/<id>/<stamp>/<name>` | the uploaded files | DriveKernel | private; Read for `ccn2-insiders` (files and folders) |

## 3. The notebooks, in `/Volumes/Seagate Portable Drive/noor/ccn-drive-tiny/`

### 3.1. `ff_drivekernel.nb`: the release (account `ccn`)

3.1.1. **One Input cell,** `(*1*)`, then the id comment `db62316a-6839-4f0a-9cfa-a40db989e370 · ff_drivekernel · cell 1 of 1 · updated 2026-12-02 21:30 UTC`, the header (what the kernel does, the copyright, the authors, the 1.0a2 changes), the definitions, ffDriveKernelSave(3W) and its call.
3.1.2. **The definitions:** `driveVersion`, `driveRoot`, `driveMaxBytes` (drive-constants(3W)); driveAccountQ, driveCustomers, driveIdQ, driveKeyQ, driveSafeName, driveStamp, driveFail, driveShareFolders, driveShareAll, drivePut, driveHandle, driveKernel, ffDriveKernelSave.
3.1.3. **To run:** sign in to `ccn`; open the notebook fresh (Evaluation › Quit Kernel); Shift+Return on the cell; quit the kernel; sign back in to `ccn2`.
3.1.4. **Expected:** `{"…/ccn/AI/freeform/ff/drivekernel/DriveKernelBundle", "…/ccn/DriveKernel", n}` with `n` the number of inbox folders opened to `ccn2-insiders`. In any other account: `"Refused: sign in to ccn first …"`.
3.1.5. **Releasing again** replaces the kernel in place and keeps every stored file and customer.

### 3.2. `notebook_ccn.nb`: customers (account `ccn`)

3.2.1. **Title and instructions:** BEFORE (run `ff_drivekernel.nb` first; stay in `ccn`), RUN (fresh kernel; cells one by one), THIS NOTEBOOK WRITES (cell 4; the key shown once; close without saving), AFTER (back to `ccn2`; send Hikari cells 1, 2 and 5, never the key).
3.2.2. **Cells:**

| Cell | Code | Expected |
|---|---|---|
| 1 | `First[CloudObject["x"]]` | `https://www.wolframcloud.com/obj/ccn/x` |
| 2 | ping as a stranger (`URLRead` POST `mode=ping`) | `{"ok":true, "service":"DriveKernel", "version":"1.0a2"}` |
| 3 | `CloudGet` the bundle; define driveAddCustomer, driveSetActive, driveListCustomers | nothing |
| 4 | `driveAddCustomer["ccn-test"]` (change the ID for a new customer) | `<|"id" -> …, "key" -> "<64 hex>"|>` |
| 5 | `driveListCustomers[]` | `{{"ccn-test", True, "2026-12-02T20:27:22"}, …}` |

3.2.3. **Stopping a customer:** after cell 3, evaluate `driveSetActive["<id>", False]` (in the same unsaved notebook).

### 3.3. How the notebooks were made

3.3.1. Built on the owner's Mac by Wolfram's front end from the code in `kernel/drivekernel-code.md`: one statement per line; comments kept as plain strings; each statement parsed by the front end; the notebook saved by the front end itself.
3.3.2. **Every cloud function blocked** during the build (`CloudPut`, `CloudSave`, `CloudDeploy`, `CloudExport`, `CloudGet`, `CloudObjects`, `SetPermissions`, `CopyFile`, `DeleteFile`, `DeleteDirectory`): nothing was written to any account.
3.3.3. **Checked:** the saved cell, read back as text and parsed, equals the published code exactly; 16 comment openers and 16 closers.
3.3.4. `notebook_ccn.nb` has plain-text Input cells (like the owner's other `notebook_ccn.nb` files); they are parsed when evaluated.

## 4. Reading the uploads (account `ccn2`, read only)

```wolfram
inbox = "https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test";
folders = CloudObjects[inbox]                       (* one folder per upload *)
files = Flatten[CloudObjects /@ folders]             (* every file, full address *)
Import[files[[-1]]]                                  (* by its extension *)
Hash[ByteArray[Import[files[[-1]], "Byte"]], "SHA256", "HexString"]   (* equals shasum -a 256 on the Mac copy *)
CopyFile[files[[-1]], FileNameJoin[{$HomeDirectory, "Downloads", FileNameTake[First[files[[-1]]]]}]]
CloudObjects["https://www.wolframcloud.com/obj/ccn/Drive/inbox"]   (* all customers *)
```

4.1. **Confirmed on 2 December 2026, 22:50:** `CloudObjects` of `ccn-test` listed `20261202-211607-7cba`, `20261202-212002-57fd`, `20261202-224525-0f10`; `FileExistsQ` of the second probe True.
4.2. **To confirm at the repeat:** `Import`, the SHA-256 check and `CopyFile` from `ccn2`.
4.3. **Do not use `FileNames`** for cloud folders (it returned `{}`); use `CloudObjects`.

## 5. Calling DriveKernel from Wolfram (tests)

```wolfram
URLRead[HTTPRequest["https://www.wolframcloud.com/obj/ccn/DriveKernel",
  <|"Method" -> "POST", "Body" -> {"mode" -> "ping"}|>]]["Body"]

probe = ByteArray[ToCharacterCode["probe"]];
URLRead[HTTPRequest["https://www.wolframcloud.com/obj/ccn/DriveKernel", <|"Method" -> "POST", "Body" -> {
  "mode" -> "put", "id" -> "<id>", "key" -> "<key>", "name" -> "probe.txt",
  "sha256" -> Hash[probe, "SHA256", "HexString"], "data" -> BaseEncode[probe]}|>]]["Body"]
```

5.1. The second writes a file. Use an unsaved notebook; never keep a key in a saved one.

## 6. Troubleshooting

| Seen | Meaning | Do |
|---|---|---|
| `"Refused: sign in to ccn first"` | the session is in `ccn2` | sign in to `ccn` |
| `$Failed`, `CloudObjects::cloudnf` | the folder does not exist in this account, or the session is in the wrong account | `First[CloudObject["x"]]` |
| `{}` from `FileNames` | `FileNames` does not list cloud folders | `CloudObjects` |
| the input pasted back, no `Out[…]` | the cell was not evaluated | Shift+Return |
| `"refused"` from a hand-made `put` | the key pasted with a space or cut short | paste again; 64 characters |
| uploads listed from `ccn`, not from `ccn2` | folders without Read (1.0a1) | release 1.0a2 (`driveShareAll`) |

---
© Computational Classnotes · CC BY-NC-SA 4.0
