<img src="../docs/ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# DriveKernel: the code, to paste into fresh notebooks

*Written 2 December 2026, 19:45 (Dublin), by Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory. Under `common/wolfram-cloud-build-process.md` (GitHub ccn-hoshino-and-colleagues): no `.wl` files, and Claude does not hand-build notebook boxes, so the code is given here to paste. **`ff_drivekernel.nb` and `notebook_ccn.nb` were made from it on the owner's Mac on 2 December 2026, 20:25 (the front end built and saved the release cell; cloud functions blocked throughout; the saved cell parses to exactly the code below), in `noor/ccn-drive-tiny/` and here in `kernel/`.** Not yet released; nothing writes to the Cloud until the owner evaluates it.*

## 1. The release cell (`ff_drivekernel.nb`, cell 1), account `ccn`

1.1. **Mode line:** `mode = ccn`. Sign in to `ccn`, open a **fresh** notebook, paste the cell, evaluate it (the last line releases), quit the kernel, sign back in to `ccn2`.
1.2. **The account guard:** the release refuses unless the account resolves to `https://www.wolframcloud.com/obj/ccn/`.
1.3. **1.0a3 (10 December 2026):** adds the admin modes used by the web page https://lossofgenerality.github.io/ccn-drive-tiny/keys/ (make, list, stop and start drives with an admin's own key; no notebook). Who may issue drives is set once with `kernel/ccn_drive_admins.nb`.
1.3a. **1.0a4 (14 December 2026):** a stopped drive can be made again under the same name, with a new key; the old key is refused from then on, and the drive's files stay. An active drive must be stopped first.
1.3b. **1.0a5 (15 December 2026):** file names outside plain ASCII (Müller, Café, エプロン) are stored under a plain-ASCII form (Muller, Cafe, epuron); before, the Cloud refused them and the file waited for ever.
1.3d. **1.0a7 (21 December 2026), waiting for release:** for Nessa, to the Blender Lab's contract: every "put" is recorded in `Drive/arrivals/` (drive ID, file name, bytes, outcome; never the key or the file); and one read-only request, the form field `payload_b64` with `{"action":"nessaRecords","kind":"drive-arrivals","station","from","readerKey"}`, answered in plain JSON with the files accepted and the uploads refused since `from` (at most 7 days, at most 200). Only the reader key's SHA-256 fingerprint is in the code. Tests `kernel/tests/nessa-records-test.wl`, 13/13 on the owner's Mac (21 December 2026, 05:15 UTC), every cloud function mocked. The owner's only step is the release (mode = ccn). The 1.0a6 page is kept as `drivekernel-code-1.0a6.md`.
1.3c. **1.0a6 (15 December 2026):** for the one keys page: a superadmin lists, adds, replaces and removes the people who may issue drives (modes people_list, people_set, people_remove).
1.4. **It writes:** the functions under `AI/freeform/ff/drivekernel/`, the bundle `AI/freeform/ff/drivekernel/DriveKernelBundle` (private), and the public API `DriveKernel`.

```wolfram
(*1*)
(* id: db62316a-6839-4f0a-9cfa-a40db989e370 · ff_drivekernel · cell 1 of 1 · updated 2026-12-21 03:40 UTC *)
(* DriveKernel: the CCN Cloud kernel of CCN Drive Tiny, in account ccn (outside).
   © Computational Classnotes · All rights reserved. No copying or cloning without written permission. (The code keeps its own licence, CC BY-NC-SA 4.0.)
   By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory
   mode "ping": no key; says the kernel is live.
   mode "put": id, key, name, sha256, data (base64 of the file). Checks the customer's key against the
     SHA-256 kept in the private object Drive/customers, the size (at most driveMaxBytes) and the file's
     SHA-256, then stores the file byte for byte at Drive/inbox/<id>/<UTC time>-<4 hex>/<name>,
     private, readable only by the group ccn2-insiders (so ccn2 reads it; nobody else); its folders get the
     same "Read", so ccn2 can list them. It answers "ok" only once the stored file exists, with its address.
   1.0a2 (2 December 2026): folders readable by ccn2-insiders; the check before "ok"; the address returned;
     the release also opens the folders stored before (driveShareAll).
   1.0a3 (10 December 2026): drives are made, listed and stopped by an admin's own key, from the web page
     "CCN Drive keys", with no notebook (owner, 10 December 2026, 18:07 to 18:13). Modes admin_list,
     admin_new, admin_stop, admin_start, each with "admin" = the admin's key. A superadmin (the owner, CCN's
     admins) acts on every drive and names it in full; an organisation's admin acts only on the drives whose
     ID begins with its prefix and "-" (e.g. sfx-ray-), and gives only the rest of the name. Admin keys are
     kept in the private object Drive/admins as scrypt derived keys (GenerateDerivedKey), never in the clear;
     added by the owner with driveAdminAdd[name, key, "superadmin"] or driveAdminAdd[name, key, "admin", prefix].
   1.0a4 (14 December 2026): a stopped drive can be made again under the same name (owner, 14 December
     2026, 18:43): admin_new on a stopped drive gives it a new key, which replaces the old one (the old key
     is refused from then on), and starts it again; its files and folder stay. An active drive is refused:
     "press Stop first". admin_list shows when a drive was last renewed.
   1.0a5 (15 December 2026): file names with letters outside plain ASCII (Müller, Café, エプロン) were refused
     by the Cloud ("not stored", found in the live test of 15 December 2026, 04:50); they are now stored under
     a plain-ASCII form of the name (Muller, Cafe, epuron); # and % become _.
   1.0a6 (15 December 2026): one keys page for all keys (owner, 15 December 2026, 05:04): a superadmin lists,
     adds, replaces and removes the people who may issue drives (people_list, people_set with name, key, role,
     prefix; people_remove with name); nobody removes themselves.
   1.0a7 (21 December 2026): for Nessa (owner, 21 December 2026, "build"; Blender Lab nessa-live-knowledge-1-answer-3.ff):
     every "put" is recorded in the private object Drive/arrivals/<date>/<time>-<4 hex> (drive ID, file name, bytes, outcome;
     never the key or the file), refusals included; and one READ-ONLY request for the website's AI route, sent as the form
     field payload_b64 (base64 of UTF-8 JSON) {"action":"nessaRecords","kind":"drive-arrivals","station":"" or a drive ID,
     "from":<ISO time>,"readerKey":…}, answered in plain JSON {"ok":true,"items":[{time, drive, name, size, outcome}]}: the files
     stored and the uploads refused since "from" (at most 7 days back), newest first, at most 200. Only the reader key's SHA-256
     fingerprint is kept here; the key is accepted by this request alone.
   No mode lists, reads, replaces or deletes a file's contents. Keys are never stored, only their SHA-256. *)
driveVersion = "1.0a7";
driveRoot = "Drive";
driveMaxBytes = 10485760;
driveAccountQ[] := StringStartsQ[First[CloudObject["DriveKernel"]], "https://www.wolframcloud.com/obj/ccn/"];
driveCustomers[] := Replace[Quiet[CloudGet[CloudObject[driveRoot <> "/customers"]]], Except[_Association] -> <||>];
driveIdQ[id_] := StringQ[id] && StringMatchQ[id, RegularExpression["[a-z0-9][a-z0-9-]{0,39}"]];
driveKeyQ[id_, key_] := Module[{c}, If[!driveIdQ[id] || !StringQ[key] || key === "", Return[False]]; c = driveCustomers[]; KeyExistsQ[c, id] && TrueQ[c[id]["active"]] && Hash[key, "SHA256", "HexString"] === c[id]["sha256"]];
driveAscii[s_String] := StringReplace[Transliterate[RemoveDiacritics[StringReplace[s, {"\[OpenCurlyQuote]" | "\[CloseCurlyQuote]" -> "'", "\[OpenCurlyDoubleQuote]" | "\[CloseCurlyDoubleQuote]" -> "_", "\[Dash]" | "\[LongDash]" -> "-", "\:00df" -> "ss"}]]], RegularExpression["[^\\x20-\\x7e]"] -> "_"];
driveSafeName[name_String] := Module[{parts}, parts = Select[StringSplit[name, "/"], # =!= "" && # =!= "." && # =!= ".." &]; parts = StringTake[StringReplace[driveAscii[#], RegularExpression["[\\\\:\"<>|?*#%\\x00-\\x1f]"] -> "_"], UpTo[100]] & /@ parts; parts = Select[parts, # =!= "" && # =!= "." && # =!= ".." &]; If[parts === {}, "file", StringRiffle[Take[parts, UpTo[8]], "/"]]];
driveSafeName[_] := "file";
driveStamp[] := DateString[TimeZoneConvert[Now, 0], {"Year", "Month", "Day", "-", "Hour", "Minute", "Second"}] <> "-" <> IntegerString[RandomInteger[65535], 16, 4];
driveFail[msg_String] := <|"ok" -> False, "error" -> msg|>;
driveShareFolders[dirs_List] := Scan[Quiet[SetPermissions[CloudObject[#], PermissionsGroup["ccn2-insiders"] -> "Read"]] &, dirs];
driveShareAll[] := Module[{inbox = driveRoot <> "/inbox", ids, stamps}, ids = Quiet[CloudObjects[inbox, "Directory"]]; ids = If[ListQ[ids], ids, {}]; stamps = Join @@ (Replace[Quiet[CloudObjects[#, "Directory"]], Except[_List] -> {}] & /@ ids); If[DirectoryQ[CloudObject[inbox]], driveShareFolders[Join[{inbox}, First /@ ids, First /@ stamps]]]; Length[ids] + Length[stamps]];
drivePut[a_Association] := driveArrival[a, drivePutInner[a]];
drivePutInner[a_Association] := Module[{bytes, data, sha, dir, path, obj},
  If[!driveKeyQ[a["id"], a["key"]], Return[driveFail["refused"]]];
  bytes = If[a["data"] === "", ByteArray[{}], Quiet[BaseDecode[a["data"]]]];
  If[!ByteArrayQ[bytes] && bytes =!= ByteArray[{}], Return[driveFail["data is not base64"]]];
  data = Normal[bytes];
  If[Length[data] > driveMaxBytes, Return[driveFail["too large"]]];
  sha = Hash[bytes, "SHA256", "HexString"];
  If[ToLowerCase[a["sha256"]] =!= sha, Return[driveFail["sha256 does not match"]]];
  dir = driveRoot <> "/inbox/" <> a["id"] <> "/" <> driveStamp[];
  path = dir <> "/" <> driveSafeName[a["name"]];
  obj = If[data === {}, CloudExport["", "String", CloudObject[path], Permissions -> {PermissionsGroup["ccn2-insiders"] -> "Read"}], CloudExport[data, "Byte", CloudObject[path], Permissions -> {PermissionsGroup["ccn2-insiders"] -> "Read"}]];
  If[Head[obj] =!= CloudObject || !TrueQ[Quiet[FileExistsQ[obj]]], Return[driveFail["not stored"]]];
  driveShareFolders[{driveRoot <> "/inbox", driveRoot <> "/inbox/" <> a["id"], dir}];
  <|"ok" -> True, "stored" -> path, "address" -> First[obj], "bytes" -> Length[data], "sha256" -> sha|>];
driveQuotes = {"\"", "'", "`", "\:2018", "\:2019", "\:201a", "\:201b", "\:201c", "\:201d", "\:201e", "\:201f", "\:2032", "\:2033", "\:00ab", "\:00bb", "\:2039", "\:203a", "\:ff02", "\:ff07"};
driveClean[k_String] := StringDelete[k, WhitespaceCharacter | Alternatives @@ driveQuotes];
driveClean[_] := "";
driveAdmins[] := Replace[Quiet[CloudGet[CloudObject[driveRoot <> "/admins"]]], Except[_Association] -> <||>];
driveAdminOK[key_] := Module[{k = driveClean[key]}, If[StringLength[k] < 16, Return[None, Module]];
  Replace[SelectFirst[KeyValueMap[Append[#2, "name" -> #1] &, driveAdmins[]], TrueQ[Quiet[VerifyDerivedKey[#["dk"], k]]] &, None], Except[_Association] -> None]];
driveInScope[adm_Association, id_String] := adm["role"] === "superadmin" || StringStartsQ[id, adm["prefix"] <> "-"];
driveNewKey[] := StringJoin[IntegerString[Normal[GenerateSymmetricKey[]["Key"]], 16, 2]];
driveAdminList[adm_Association] := <|"ok" -> True, "admin" -> adm["name"], "role" -> adm["role"], "prefix" -> Replace[adm["prefix"], None -> ""],
   "drives" -> SortBy[Select[KeyValueMap[<|"id" -> #1, "active" -> TrueQ[#2["active"]], "added" -> #2["added"], "renewed" -> Lookup[#2, "renewed", ""]|> &, driveCustomers[]], driveInScope[adm, #["id"]] &], #["id"] &]|>;
driveAdminNew[adm_Association, name_] := Module[{n = ToLowerCase[driveClean[Replace[name, Except[_String] -> ""]]], id, c, key},
  id = If[adm["role"] === "superadmin", n, adm["prefix"] <> "-" <> StringDelete[n, StartOfString ~~ adm["prefix"] <> "-"]];
  If[n === "" || !driveIdQ[id], Return[driveFail["a name is letters a to z, digits and -, up to 40 characters in all"], Module]];
  If[!driveInScope[adm, id], Return[driveFail["not one of your drives"], Module]];
  c = driveCustomers[]; If[KeyExistsQ[c, id] && TrueQ[c[id]["active"]], Return[driveFail[id <> " is active: press Stop first, then make it again"], Module]];
  key = driveNewKey[];
  c[id] = If[KeyExistsQ[c, id],
    Join[c[id], <|"sha256" -> Hash[key, "SHA256", "HexString"], "active" -> True, "renewed" -> DateString[TimeZoneConvert[Now, 0], "ISODateTime"], "renewedBy" -> adm["name"]|>],
    <|"sha256" -> Hash[key, "SHA256", "HexString"], "active" -> True, "added" -> DateString[TimeZoneConvert[Now, 0], "ISODateTime"], "by" -> adm["name"]|>];
  CloudPut[c, CloudObject[driveRoot <> "/customers"]];
  <|"ok" -> True, "id" -> id, "key" -> key, "renewed" -> KeyExistsQ[c[id], "renewed"]|>];
driveAdminSet[adm_Association, id_, flag : True | False] := Module[{c = driveCustomers[]},
  If[!StringQ[id] || !KeyExistsQ[c, id], Return[driveFail["no such drive"], Module]];
  If[!driveInScope[adm, id], Return[driveFail["not one of your drives"], Module]];
  c[id, "active"] = flag; CloudPut[c, CloudObject[driveRoot <> "/customers"]];
  <|"ok" -> True, "id" -> id, "active" -> flag|>];
drivePeopleSet[adm_Association, a_Association] := Module[{r},
  If[adm["role"] =!= "superadmin", Return[driveFail["only a superadmin manages people"], Module]];
  r = Which[a["role"] === "superadmin", driveAdminAdd[a["name"], a["key"], "superadmin"],
    a["role"] === "admin", driveAdminAdd[a["name"], a["key"], "admin", a["prefix"]], True, "Refused: role is superadmin or admin."];
  If[StringQ[r], driveFail[StringDelete[r, "Refused: "]], <|"ok" -> True, "name" -> a["name"], "role" -> a["role"]|>]];
drivePeopleRemove[adm_Association, name_] := Module[{r},
  If[adm["role"] =!= "superadmin", Return[driveFail["only a superadmin manages people"], Module]];
  If[name === adm["name"], Return[driveFail["you cannot remove yourself"], Module]];
  r = driveAdminRemove[name]; If[StringStartsQ[r, "Refused"], driveFail[StringDelete[r, "Refused: "]], <|"ok" -> True, "name" -> name|>]];
driveAdminHandle[a_Association] := Module[{adm = driveAdminOK[a["admin"]]},
  If[!AssociationQ[adm], Return[driveFail["refused"], Module]];
  Switch[a["mode"], "admin_list", driveAdminList[adm], "admin_new", driveAdminNew[adm, a["name"]],
   "admin_stop", driveAdminSet[adm, a["id"], False], "admin_start", driveAdminSet[adm, a["id"], True],
   "people_list", If[adm["role"] === "superadmin", <|"ok" -> True, "people" -> (<|"name" -> #[[1]], "role" -> #[[2]], "prefix" -> #[[3]], "added" -> #[[4]]|> & /@ driveAdminNames[])|>, driveFail["only a superadmin manages people"]],
   "people_set", drivePeopleSet[adm, a], "people_remove", drivePeopleRemove[adm, a["name"]], _, driveFail["unknown mode"]]];
driveArrival[a_Association, r_Association] := Module[{t = DateString[TimeZoneConvert[Now, 0], "ISODateTime"], id = Lookup[a, "id", ""]},
  Quiet[CloudPut[<|"time" -> t, "id" -> If[driveIdQ[id], id, "(unknown)"], "name" -> StringTake[driveSafeName[Lookup[a, "name", ""]], UpTo[200]],
     "bytes" -> Lookup[r, "bytes", Null], "outcome" -> If[TrueQ[r["ok"]], "stored", Lookup[r, "error", "failed"]]|>,
    CloudObject[driveRoot <> "/arrivals/" <> StringTake[t, 10] <> "/" <> driveStamp[]], Permissions -> "Private"]]; r];
driveNessaFingerprint = "f07ec21c8599fda4d93c2f363bf0219deec5cbceb7684c445f71f41e4fabf3b4";
driveNessaReaderOK[key_] := StringQ[key] && key =!= "" && Hash[key, "SHA256", "HexString"] === driveNessaFingerprint;
driveNessaSince[from_] := Module[{now = Now, f = Quiet[DateObject[from]]},
  If[!DateObjectQ[f] || f > now || DateDifference[f, now, "Day"] > Quantity[7, "Days"], now - Quantity[7, "Days"], f]];
driveStampTime[s_String] := If[StringMatchQ[s, RegularExpression["\\d{8}-\\d{6}.*"]],
   StringTake[s, {1, 4}] <> "-" <> StringTake[s, {5, 6}] <> "-" <> StringTake[s, {7, 8}] <> "T" <> StringTake[s, {10, 11}] <> ":" <> StringTake[s, {12, 13}] <> ":" <> StringTake[s, {14, 15}] <> "Z", s];
driveDirNames[path_String] := Replace[Quiet[CloudObjects[CloudObject[path]]], {l_List :> (Last[StringSplit[First[#], "/"]] & /@ l), _ -> {}}];
driveNessaRecords[a_Association] := Module[{since, cut, days, one = ToString[Lookup[a, "station", ""]], ids, items = {}, recs},
  If[!driveNessaReaderOK[Lookup[a, "readerKey", ""]], Return[<|"ok" -> False|>, Module]];
  If[Lookup[a, "kind", ""] =!= "drive-arrivals", Return[<|"ok" -> False, "message" -> "unknown kind"|>, Module]];
  If[one =!= "" && !driveIdQ[one], Return[<|"ok" -> True, "items" -> {}|>, Module]];
  since = driveNessaSince[Lookup[a, "from", ""]];
  cut = DateString[TimeZoneConvert[since, 0], {"Year", "-", "Month", "-", "Day", "T", "Hour", ":", "Minute", ":", "Second", "Z"}];
  days = DateString[#, "ISODate"] & /@ DateRange[DateObject[TimeZoneConvert[since, 0], "Day"], DateObject[TimeZoneConvert[Now, 0], "Day"], "Day"];
  ids = If[one === "", Keys[driveCustomers[]], {one}];
  Do[Do[With[{tm = driveStampTime[stamp]}, If[Order[cut, tm] =!= -1,
       Do[AppendTo[items, <|"time" -> tm, "drive" -> id, "name" -> URLDecode[f],
          "size" -> Replace[Quiet[Information[CloudObject[driveRoot <> "/inbox/" <> id <> "/" <> stamp <> "/" <> f], "FileByteCount"]], Except[_Integer] -> Null],
          "outcome" -> "accepted"|>], {f, driveDirNames[driveRoot <> "/inbox/" <> id <> "/" <> stamp]}]]],
     {stamp, driveDirNames[driveRoot <> "/inbox/" <> id]}], {id, ids}];
  recs = Flatten[Table[Replace[Quiet[CloudGet[CloudObject[driveRoot <> "/arrivals/" <> d <> "/" <> n]]], Except[_Association] -> Nothing],
     {d, days}, {n, driveDirNames[driveRoot <> "/arrivals/" <> d]}]];
  recs = Select[recs, Lookup[#, "outcome", ""] =!= "stored" && (one === "" || Lookup[#, "id", ""] === one) && Order[cut, Lookup[#, "time", ""]] =!= -1 &];
  items = Join[items, <|"time" -> #["time"], "drive" -> #["id"], "name" -> #["name"], "size" -> Lookup[#, "bytes", Null],
       "outcome" -> Replace[#["outcome"], {"too large" -> "too large", "refused" -> "refused (wrong key or stopped drive)", o_ :> "refused (" <> ToString[o] <> ")"}]|> & /@ recs];
  <|"ok" -> True, "items" -> Take[Reverse[SortBy[items, #["time"] &]], UpTo[200]]|>];
driveFromB64[b64_] := Module[{j = Quiet[Check[ImportByteArray[BaseDecode[b64], "RawJSON"], $Failed]]},
  If[AssociationQ[j] && Lookup[j, "action", ""] === "nessaRecords", driveNessaRecords[j], <|"ok" -> False|>]];
driveHandle[a_Association] := If[a["mode"] === "" && StringQ[a["payload_b64"]] && a["payload_b64"] =!= "", driveFromB64[a["payload_b64"]], Switch[a["mode"], "ping", <|"ok" -> True, "service" -> "DriveKernel", "version" -> driveVersion|>, "put", drivePut[a],
  "admin_list" | "admin_new" | "admin_stop" | "admin_start" | "people_list" | "people_set" | "people_remove", driveAdminHandle[a], _, driveFail["unknown mode"]]];
driveKernel = APIFunction[{"mode" -> "String" -> "", "id" -> "String" -> "", "key" -> "String" -> "", "name" -> "String" -> "", "sha256" -> "String" -> "", "data" -> "String" -> "", "admin" -> "String" -> "", "role" -> "String" -> "", "prefix" -> "String" -> "", "payload_b64" -> "String" -> ""}, driveHandle[#] &, "JSON"];
(* the owner only, signed in to ccn: who may issue drives. Keys never stored in the clear. *)
driveAdminAdd[name_String, key_String, role : ("superadmin" | "admin"), prefix_ : None] := Module[{k = driveClean[key], a},
  Which[!driveAccountQ[], "Refused: sign in to ccn first.",
   StringLength[k] < 16, "Refused: an admin key needs at least 16 characters.",
   role === "admin" && !driveIdQ[prefix], "Refused: an organisation's admin needs its prefix, e.g. sfx-ray.",
   True, a = driveAdmins[]; a[name] = <|"role" -> role, "prefix" -> If[role === "admin", prefix, None], "dk" -> GenerateDerivedKey[k], "added" -> DateString[TimeZoneConvert[Now, 0], "ISODateTime"]|>;
   CloudPut[a, CloudObject[driveRoot <> "/admins"], Permissions -> "Private"]; {name, role, Replace[prefix, None -> ""]}]];
driveAdminRemove[name_String] := Module[{a = driveAdmins[]}, If[!KeyExistsQ[a, name], "Refused: no admin " <> name <> ".", CloudPut[KeyDrop[a, name], CloudObject[driveRoot <> "/admins"], Permissions -> "Private"]; name]];
driveAdminNames[] := KeyValueMap[{#1, #2["role"], Replace[#2["prefix"], None -> ""], #2["added"]} &, driveAdmins[]];
ffDriveKernelSave[] := Module[{base = "AI/freeform/ff/drivekernel/", names = {"driveAccountQ", "driveCustomers", "driveIdQ", "driveKeyQ", "driveAscii", "driveSafeName", "driveStamp", "driveFail", "driveShareFolders", "driveShareAll", "drivePut", "driveClean", "driveAdmins", "driveAdminOK", "driveInScope", "driveNewKey", "driveAdminList", "driveAdminNew", "driveAdminSet", "driveAdminAdd", "driveAdminRemove", "driveAdminNames", "drivePeopleSet", "drivePeopleRemove", "driveAdminHandle", "driveHandle", "drivePutInner", "driveArrival", "driveNessaFingerprint", "driveNessaReaderOK", "driveNessaSince", "driveStampTime", "driveDirNames", "driveNessaRecords", "driveFromB64"}},
  If[!driveAccountQ[], Return["Refused: sign in to ccn first (the address must begin https://www.wolframcloud.com/obj/ccn/)."]];
  Scan[CloudSave[Evaluate[Symbol[#]], CloudObject[base <> #]] &, names];
  CloudSave[{driveVersion, driveRoot, driveMaxBytes, driveQuotes, driveAccountQ, driveCustomers, driveIdQ, driveKeyQ, driveAscii, driveSafeName, driveStamp, driveFail, driveShareFolders, driveShareAll, drivePut, driveClean, driveAdmins, driveAdminOK, driveInScope, driveNewKey, driveAdminList, driveAdminNew, driveAdminSet, driveAdminAdd, driveAdminRemove, driveAdminNames, drivePeopleSet, drivePeopleRemove, driveAdminHandle, driveHandle, drivePutInner, driveArrival, driveNessaFingerprint, driveNessaReaderOK, driveNessaSince, driveStampTime, driveDirNames, driveNessaRecords, driveFromB64, driveAdminAdd, driveAdminRemove, driveAdminNames}, CloudObject[base <> "DriveKernelBundle"]];
  {First[CloudObject[base <> "DriveKernelBundle"]], First[CloudDeploy[driveKernel, CloudObject["DriveKernel"], Permissions -> "Public"]], driveShareAll[]}];
ffDriveKernelSave[]
```

1.4. **Expected result:** two addresses, both beginning `https://www.wolframcloud.com/obj/ccn/`, the second ending `DriveKernel`, then a number: how many inbox folders were opened to `ccn2-insiders` (2 after the first test). Anything else: stop, and send it to Hikari.

## 2. Customers: one ID and one key each (an unsaved notebook)

2.1. **Mode line:** `mode = ccn`. Open a **new, unsaved** notebook (a key typed or shown in a saved notebook stays in its file), paste, evaluate, copy the key shown, close **without saving**.
2.2. `driveAddCustomer["sfx-ray"]` makes the customer and **shows the key once**; only its SHA-256 is kept, in the private object `Drive/customers`. Give the customer the ID and the key by two different routes.
2.3. `driveSetActive["sfx-ray", False]` stops that customer at once (their drive keeps files waiting); `True` lets them in again. `driveListCustomers[]` shows IDs and states, never keys.

```wolfram
CloudGet["https://www.wolframcloud.com/obj/ccn/AI/freeform/ff/drivekernel/DriveKernelBundle"];
driveAddCustomer[id_String] := Module[{c, key},
  If[!driveAccountQ[], Return["Refused: sign in to ccn first."]];
  If[!driveIdQ[id], Return["Refused: an ID is 1 to 40 characters: a to z, 0 to 9 and -, starting with a letter or digit."]];
  c = driveCustomers[];
  If[KeyExistsQ[c, id], Return["Refused: " <> id <> " exists already."]];
  key = StringJoin[IntegerString[Normal[GenerateSymmetricKey[]["Key"]], 16, 2]];
  c[id] = <|"sha256" -> Hash[key, "SHA256", "HexString"], "active" -> True, "added" -> DateString[TimeZoneConvert[Now, 0], "ISODateTime"]|>;
  CloudPut[c, CloudObject[driveRoot <> "/customers"]];
  <|"id" -> id, "key" -> key|>];
driveSetActive[id_String, flag : True | False] := Module[{c},
  If[!driveAccountQ[], Return["Refused: sign in to ccn first."]];
  c = driveCustomers[];
  If[!KeyExistsQ[c, id], Return["Refused: no customer " <> id <> "."]];
  c[id, "active"] = flag;
  CloudPut[c, CloudObject[driveRoot <> "/customers"]];
  {id, flag}];
driveListCustomers[] := KeyValueMap[{#1, #2["active"], #2["added"]} &, driveCustomers[]];
```

## 3. Reading the uploads, from `ccn2`

3.1. **Mode line:** `mode = ccn2` (the usual state). Each file is readable by the group `ccn2-insiders`, by its full address:

```wolfram
CloudObjects[CloudObject["https://www.wolframcloud.com/obj/ccn/Drive/inbox/sfx-ray"]]
CopyFile[CloudObject["https://www.wolframcloud.com/obj/ccn/Drive/inbox/sfx-ray/<time>/<name>"], "<a local file>"]
```

3.2. **Found at the first test (2 December 2026, 21:06):** "Read" on the files alone does not let `ccn2` list the folders; 1.0a2 gives the folders "Read" too. List from `ccn2` with `CloudObjects[CloudObject["https://www.wolframcloud.com/obj/ccn/Drive/inbox/ccn-test"], "Directory"]`.

## 4. To check at the first release (questions for the live test)

4.1. The largest request the Cloud accepts for an API call (a 2 MB file is about 2.7 MB in base64).
4.2. That `CloudExport[…, "Byte", …]` with `Permissions` gives the group "Read" and nobody else (a stranger: 401).
4.3. The storage allowance of `ccn` (a Basic account).

---
© Computational Classnotes · All rights reserved. No copying or cloning without written permission. The code keeps its own licence (CC BY-NC-SA 4.0).
