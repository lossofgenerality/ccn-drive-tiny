cloud = <||>;
Block[{CloudObject, CloudPut, CloudGet, CloudSave, CloudDeploy, DeleteObject, DeleteFile, CloudObjects, CloudExport, SetPermissions, FileExistsQ, DirectoryQ, Information},
  CloudPut[v_, CloudObject[p_], ___] := (cloud[p] = v; CloudObject[p]);
  CloudGet[CloudObject[p_], ___] := Lookup[cloud, p, $Failed];
  CloudSave[___] := Abort[]; CloudDeploy[___] := Abort[]; DeleteObject[___] := Abort[]; DeleteFile[___] := Abort[];
  CloudObjects[CloudObject[p0_], ___] := With[{p = p0 <> "/"}, CloudObject /@ (p <> # & /@ DeleteDuplicates[First[StringSplit[StringDrop[#, StringLength[p]], "/"]] & /@ Select[Keys[cloud], StringStartsQ[#, p] &]])];
  CloudExport[v_, _, CloudObject[p_], ___] := (cloud[p] = v; CloudObject[p]);
  SetPermissions[___] := Null; FileExistsQ[CloudObject[p_]] := KeyExistsQ[cloud, p]; DirectoryQ[CloudObject[_]] := True;
  Information[CloudObject[p_], "FileByteCount"] := Length[Lookup[cloud, p, {}]];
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


driveAccountQ[] := True;
k1 = "drive-key-1"; R = "test-reader-" <> StringRepeat["z", 40];
res = {}; tst[n_, v_] := AppendTo[res, n -> TrueQ[v]];
tst["fingerprint kept", driveNessaFingerprint === "f07ec21c8599fda4d93c2f363bf0219deec5cbceb7684c445f71f41e4fabf3b4"];
driveNessaFingerprint = Hash[R, "SHA256", "HexString"];
cloud["Drive/customers"] = <|"sfx-ray-a" -> <|"sha256" -> Hash[k1, "SHA256", "HexString"], "active" -> True, "added" -> "x"|>, "sfx-ray-b" -> <|"sha256" -> "00", "active" -> False, "added" -> "y"|>|>;
enc[a_] := BaseEncode[StringToByteArray[ExportString[a, "RawJSON", "Compact" -> True]]];
q[a_] := driveHandle[<|"mode" -> "", "payload_b64" -> enc[a]|>];
data = StringToByteArray["hello cutter"];
tst["put stored", TrueQ[driveHandle[<|"mode" -> "put", "id" -> "sfx-ray-a", "key" -> k1, "name" -> "job T-0002.dxf", "sha256" -> Hash[data, "SHA256", "HexString"], "data" -> BaseEncode[data], "payload_b64" -> ""|>]["ok"]]];
tst["bad key refused", driveHandle[<|"mode" -> "put", "id" -> "sfx-ray-a", "key" -> "wrong", "name" -> "x.txt", "sha256" -> "", "data" -> "", "payload_b64" -> ""|>]["error"] === "refused"];
tst["arrivals recorded, no key", Length[Select[Keys[cloud], StringStartsQ[#, "Drive/arrivals/"] &]] === 2 && ! StringContainsQ[ToString[Values[cloud], InputForm], "wrong"]];
r = q[<|"action" -> "nessaRecords", "kind" -> "drive-arrivals", "station" -> "", "from" -> DateString[Now - Quantity[1, "Hours"], "ISODateTime"], "readerKey" -> R|>];
tst["records ok", TrueQ[r["ok"]] && Length[r["items"]] === 2];
tst["accepted file", MemberQ[r["items"], KeyValuePattern[{"name" -> "job T-0002.dxf", "size" -> 12, "outcome" -> "accepted", "drive" -> "sfx-ray-a"}]]];
tst["refusal", MemberQ[Lookup[r["items"], "outcome"], "refused (wrong key or stopped drive)"]];
tst["json clean", StringQ[ExportString[r, "RawJSON"]] && ! StringContainsQ[ExportString[r, "RawJSON"], k1 | "hello cutter" | "sha256"]];
tst["wrong reader", q[<|"action" -> "nessaRecords", "kind" -> "drive-arrivals", "readerKey" -> "nope"|>] === <|"ok" -> False|>];
tst["one drive", q[<|"action" -> "nessaRecords", "kind" -> "drive-arrivals", "station" -> "sfx-ray-b", "from" -> "", "readerKey" -> R|>] === <|"ok" -> True, "items" -> {}|>];
tst["later from excludes", Length[q[<|"action" -> "nessaRecords", "kind" -> "drive-arrivals", "station" -> "", "from" -> DateString[Now - Quantity[1, "Seconds"] + Quantity[1, "Minutes"], "ISODateTime"], "readerKey" -> R|>]["items"]] === 2];
tst["ping still", driveHandle[<|"mode" -> "ping", "payload_b64" -> ""|>]["version"] === "1.0a7"];
tst["unknown action", q[<|"action" -> "admin_list", "readerKey" -> R|>] === <|"ok" -> False|>];
{Count[res, _ -> True], Length[res], Select[res, Last[#] === False &]}

]
