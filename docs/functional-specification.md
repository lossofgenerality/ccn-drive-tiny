<img src="ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# CCN Drive Tiny: functional specification

*Version 1.0a2, 2 December 2026. By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory. What the system must do, for whom, and how we know it does it. How it does it: `implementation-specification.md`. Each function: `man/index.md`.*

## 1. Purpose

1.1. To let people outside CCN (customers, partners) send files to CCN as simply as saving to a disk, with nothing to learn and nothing extra to install.
1.2. To deliver those files, unchanged and checked, into the CCN Cloud, where CCN reads them from its own account, `ccn2`.

![Architecture](diagrams/architecture.svg)

## 2. Scope

2.1. **In scope:** one-way delivery of files from a customer's Mac or Windows PC into the CCN Cloud; customer IDs and keys; the owner's release and customer notebooks; reading the files from `ccn2`.
2.2. **Out of scope (1.0a2):** sending files back to customers; listing or downloading from the drive; files over 10 MB; Linux, iPhone, iPad and Android; a local network (LAN) or file server; WebDAV.

## 3. People and their roles

| Role | Who | Does |
|---|---|---|
| **Customer** | A person outside CCN with an ID and a key | Installs the drive; saves files to it |
| **Owner** | Dara O Shayda | Releases DriveKernel; makes, stops and restarts customers; reads the files |
| **CCN staff** | Members of `ccn2-insiders` (through account `ccn2`) | Read and copy the files |
| **Hikari** (AI System Programming Laboratory) | Claude | Writes and tests the code and the notebooks; never signs in, writes, deploys or deletes in the Cloud |

## 4. Functional requirements

### 4.1. The drive (customer side)

- **FR-1.** The drive appears to every application as an ordinary local drive named **"CCN Drive"**: in Finder's sidebar and in Save dialogues on the Mac; with its own letter (`K:` if free) in File Explorer on Windows.
- **FR-2.** A file saved, copied or dragged onto the drive is sent to CCN without any further action by the customer.
- **FR-3.** A file is sent only once it has finished being written: unchanged for 5 seconds and, on Windows, not open in another program.
- **FR-4.** After CCN has stored and checked a file, the file is moved to the drive's **`Uploaded`** folder. It is never deleted.
- **FR-5.** A name already in `Uploaded` is never overwritten: the time is added to the new file's name.
- **FR-6.** A file over **10 MB** is not sent; it is moved to **`Too large`**.
- **FR-7.** Sub-folders on the drive are kept, both in `Uploaded` and in the Cloud.
- **FR-8.** Hidden files, Office lock files (`~$…`) and partial downloads (`.tmp`, `.part`, `.crdownload`) are left alone.
- **FR-9.** Without internet, or while the customer is stopped, files wait on the drive and are sent when possible (tried every 5 seconds).
- **FR-10.** The drive starts by itself at every sign-in.
- **FR-11.** Each step is written to a log the customer can read: started, uploaded (with the file's address in the Cloud), not uploaded yet (with the reason), too large.

### 4.2. DriveKernel (CCN Cloud, account `ccn`)

- **FR-12.** Answers `ping` without a key, with its name and version.
- **FR-13.** Accepts a file only with a valid customer ID, that customer's key, and the customer active.
- **FR-14.** Accepts a file only if its SHA-256 matches the one the customer's computer computed (no damaged transfer is ever stored).
- **FR-15.** Stores each file byte for byte in its own new folder: `Drive/inbox/<ID>/<UTC time>-<4 hex>/<name>`.
- **FR-16.** Answers "ok" only after confirming the stored file exists, and returns its address.
- **FR-17.** Never lists, reads back, replaces or deletes a file.
- **FR-18.** Files and their folders are readable by `ccn2-insiders` and by nobody else (except the owner of `ccn`).

### 4.3. The owner

- **FR-19.** Releases DriveKernel from one notebook, `ff_drivekernel.nb`, which refuses to run in any account but `ccn`.
- **FR-20.** Makes a customer with `driveAddCustomer`; the key is shown once and only its SHA-256 is kept.
- **FR-21.** Stops or restarts a customer at once with `driveSetActive`.
- **FR-22.** Lists customers (never keys) with `driveListCustomers`.
- **FR-23.** Lists, reads and copies the uploaded files from `ccn2`.

## 5. Security and privacy requirements

- **SR-1.** All transfers over HTTPS.
- **SR-2.** One ID and one key per customer; a key can be withdrawn alone (FR-21).
- **SR-3.** Keys are never stored in the Cloud, only their SHA-256; on the Mac the key is kept in a file readable by the user only and never placed on a command line; on Windows in `config.json` readable by the user only.
- **SR-4.** No mode of DriveKernel gives anything back: a stolen key can only add files to that customer's inbox, and is stopped by FR-21.
- **SR-5.** A sent name can never place a file outside its folder (`..`, `/`, and unsafe characters are removed).
- **SR-6.** Keys are never sent by chat, and are given to customers by two different routes from the ID.

## 6. Acceptance criteria

| # | Check | Result, 2 December 2026 |
|---|---|---|
| AC-1 | Ping as a stranger gives `"ok":true` and the version | Passed (20:28, 1.0a1) |
| AC-2 | Installed on a Mac: "CCN Drive" in Finder and Disk Utility | Passed (20:38) |
| AC-3 | A file saved to the drive is in `Uploaded` within 10 s, and in the Cloud | Passed (21:16, 21:20, 22:45) |
| AC-4 | The log shows the stored address | Passed (22:45:26, 1.0a2) |
| AC-5 | From `ccn2`: the upload folders listed; the file exists | Passed (22:50) |
| AC-6 | A wrong key is refused; the file stays on the drive | Passed in tests; seen live (21:14) |
| AC-7 | A file over 10 MB goes to `Too large` | Passed in tests; live test to do |
| AC-8 | Offline: a file waits, then goes | To do |
| AC-9 | Read and SHA-256-check a file from `ccn2`; copy it to the Mac | To do (runbook 9.3) |
| AC-10 | Windows: AC-2 to AC-4 on a PC | To do |

---
© Computational Classnotes · CC BY-NC-SA 4.0
