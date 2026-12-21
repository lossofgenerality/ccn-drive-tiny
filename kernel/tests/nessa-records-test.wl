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
   1.0a7 (21 December 2026): for Nessa (owner, 21 December 2026, 02:33 "build"): every "put" is recorded in the private
     object Drive/arrivals/<date>/<time>-<4 hex> (drive ID, file name, bytes, outcome; never the key or the file), refusals
     included; and mode "nessa_records", called only by the website's AI route with the reader key: the drives (ID and
     state), the files that arrived and the refusals, from..to (UTC dates, at most 7 days), one drive or all; names, sizes
     and times only. The reader key is kept only as a derived key in Drive/nessa-reader, set by the owner with
     driveNessaReaderSet["<key>"] in a new notebook closed without saving.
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
driveNessaReaderSet[key_String] := Module[{k = driveClean[key]},
  Which[!driveAccountQ[], "Refused: sign in to ccn first.", StringLength[k] < 32, "Refused: the reader key needs at least 32 characters.",
   True, CloudPut[<|"dk" -> GenerateDerivedKey[k], "set" -> DateString[TimeZoneConvert[Now, 0], "ISODateTime"]|>, CloudObject[driveRoot <> "/nessa-reader"], Permissions -> "Private"]; "set"]];
driveNessaReaderOK[key_] := Module[{r = Quiet[CloudGet[CloudObject[driveRoot <> "/nessa-reader"]]], k = driveClean[key]},
  AssociationQ[r] && KeyExistsQ[r, "dk"] && StringLength[k] >= 32 && TrueQ[Quiet[VerifyDerivedKey[r["dk"], k]]]];
driveNessaDays[from_, to_] := Module[{ok = StringQ[#] && StringMatchQ[#, RegularExpression["\\d{4}-\\d{2}-\\d{2}"]] &, a, b},
  If[!ok[from] || !ok[to], Return[$Failed, Module]]; a = DateObject[from, "Day"]; b = DateObject[to, "Day"];
  If[a > b || QuantityMagnitude[DateDifference[a, b, "Day"]] > 6, Return[$Failed, Module]];
  DateString[#, "ISODate"] & /@ DateRange[a, b, "Day"]];
driveStampTime[s_String] := If[StringMatchQ[s, RegularExpression["\\d{8}-\\d{6}.*"]],
   StringTake[s, {1, 4}] <> "-" <> StringTake[s, {5, 6}] <> "-" <> StringTake[s, {7, 8}] <> "T" <> StringTake[s, {10, 11}] <> ":" <> StringTake[s, {12, 13}] <> ":" <> StringTake[s, {14, 15}] <> "Z", s];
driveDirNames[path_String] := Replace[Quiet[CloudObjects[CloudObject[path]]], {l_List :> (Last[StringSplit[First[#], "/"]] & /@ l), _ -> {}}];
driveNessaRecords[a_Association] := Module[{days, one = Lookup[a, "id", ""], drives, ids, files = {}, refusals},
  If[!driveNessaReaderOK[Lookup[a, "reader", ""]], Return[driveFail["refused"], Module]];
  days = driveNessaDays[Lookup[a, "from", ""], Lookup[a, "to", ""]];
  If[days === $Failed, Return[driveFail["from and to are UTC dates (YYYY-MM-DD), at most 7 days apart"], Module]];
  If[one =!= "" && !driveIdQ[one], Return[driveFail["no such drive"], Module]];
  drives = SortBy[KeyValueMap[<|"id" -> #1, "active" -> TrueQ[#2["active"]]|> &, driveCustomers[]], #["id"] &];
  ids = If[one === "", Lookup[drives, "id", {}], {one}];
  Do[Do[If[MemberQ[StringReplace[days, "-" -> ""], StringTake[stamp, UpTo[8]]],
      Do[AppendTo[files, <|"drive" -> id, "time" -> driveStampTime[stamp], "name" -> URLDecode[f], "bytes" -> Replace[Quiet[Information[CloudObject[driveRoot <> "/inbox/" <> id <> "/" <> stamp <> "/" <> f], "FileByteCount"]], Except[_Integer] -> Null]|>],
       {f, driveDirNames[driveRoot <> "/inbox/" <> id <> "/" <> stamp]}]],
     {stamp, driveDirNames[driveRoot <> "/inbox/" <> id]}], {id, ids}];
  refusals = Flatten[Table[Replace[Quiet[CloudGet[CloudObject[driveRoot <> "/arrivals/" <> d <> "/" <> n]]], Except[_Association] -> Nothing],
     {d, days}, {n, driveDirNames[driveRoot <> "/arrivals/" <> d]}]];
  refusals = Select[refusals, Lookup[#, "outcome", ""] =!= "stored" && (one === "" || Lookup[#, "id", ""] === one) &];
  <|"ok" -> True, "from" -> First[days], "to" -> Last[days], "drives" -> If[one === "", drives, Select[drives, #["id"] === one &]],
   "files" -> Take[Reverse[SortBy[files, #["time"] &]], UpTo[300]], "refusals" -> Take[Reverse[SortBy[refusals, #["time"] &]], UpTo[100]]|>];
driveHandle[a_Association] := Switch[a["mode"], "nessa_records", driveNessaRecords[a], "ping", <|"ok" -> True, "service" -> "DriveKernel", "version" -> driveVersion|>, "put", drivePut[a],
  "admin_list" | "admin_new" | "admin_stop" | "admin_start" | "people_list" | "people_set" | "people_remove", driveAdminHandle[a], _, driveFail["unknown mode"]];
driveKernel = APIFunction[{"mode" -> "String", "id" -> "String" -> "", "key" -> "String" -> "", "name" -> "String" -> "", "sha256" -> "String" -> "", "data" -> "String" -> "", "admin" -> "String" -> "", "role" -> "String" -> "", "prefix" -> "String" -> "", "reader" -> "String" -> "", "from" -> "String" -> "", "to" -> "String" -> ""}, driveHandle[#] &, "JSON"];
(* the owner only, signed in to ccn: who may issue drives. Keys never stored in the clear. *)
driveAdminAdd[name_String, key_String, role : ("superadmin" | "admin"), prefix_ : None] := Module[{k = driveClean[key], a},
  Which[!driveAccountQ[], "Refused: sign in to ccn first.",
   StringLength[k] < 16, "Refused: an admin key needs at least 16 characters.",
   role === "admin" && !driveIdQ[prefix], "Refused: an organisation's admin needs its prefix, e.g. sfx-ray.",
   True, a = driveAdmins[]; a[name] = <|"role" -> role, "prefix" -> If[role === "admin", prefix, None], "dk" -> GenerateDerivedKey[k], "added" -> DateString[TimeZoneConvert[Now, 0], "ISODateTime"]|>;
   CloudPut[a, CloudObject[driveRoot <> "/admins"], Permissions -> "Private"]; {name, role, Replace[prefix, None -> ""]}]];
driveAdminRemove[name_String] := Module[{a = driveAdmins[]}, If[!KeyExistsQ[a, name], "Refused: no admin " <> name <> ".", CloudPut[KeyDrop[a, name], CloudObject[driveRoot <> "/admins"], Permissions -> "Private"]; name]];
driveAdminNames[] := KeyValueMap[{#1, #2["role"], Replace[#2["prefix"], None -> ""], #2["added"]} &, driveAdmins[]];
ffDriveKernelSave[] := Module[{base = "AI/freeform/ff/drivekernel/", names = {"driveAccountQ", "driveCustomers", "driveIdQ", "driveKeyQ", "driveAscii", "driveSafeName", "driveStamp", "driveFail", "driveShareFolders", "driveShareAll", "drivePut", "driveClean", "driveAdmins", "driveAdminOK", "driveInScope", "driveNewKey", "driveAdminList", "driveAdminNew", "driveAdminSet", "driveAdminAdd", "driveAdminRemove", "driveAdminNames", "drivePeopleSet", "drivePeopleRemove", "driveAdminHandle", "driveHandle", "drivePutInner", "driveArrival", "driveNessaReaderSet", "driveNessaReaderOK", "driveNessaDays", "driveStampTime", "driveDirNames", "driveNessaRecords"}},
  If[!driveAccountQ[], Return["Refused: sign in to ccn first (the address must begin https://www.wolframcloud.com/obj/ccn/)."]];
  Scan[CloudSave[Evaluate[Symbol[#]], CloudObject[base <> #]] &, names];
  CloudSave[{driveVersion, driveRoot, driveMaxBytes, driveQuotes, driveAccountQ, driveCustomers, driveIdQ, driveKeyQ, driveAscii, driveSafeName, driveStamp, driveFail, driveShareFolders, driveShareAll, drivePut, driveClean, driveAdmins, driveAdminOK, driveInScope, driveNewKey, driveAdminList, driveAdminNew, driveAdminSet, driveAdminAdd, driveAdminRemove, driveAdminNames, drivePeopleSet, drivePeopleRemove, driveAdminHandle, driveHandle, drivePutInner, driveArrival, driveNessaReaderSet, driveNessaReaderOK, driveNessaDays, driveStampTime, driveDirNames, driveNessaRecords, driveAdminAdd, driveAdminRemove, driveAdminNames}, CloudObject[base <> "DriveKernelBundle"]];
  {First[CloudObject[base <> "DriveKernelBundle"]], First[CloudDeploy[driveKernel, CloudObject["DriveKernel"], Permissions -> "Public"]], driveShareAll[]}];


driveAccountQ[] := True;
k1 = "drive-key-1"; R = "drive-reader-" <> StringRepeat["z", 30];
cloud["Drive/customers"] = <|"sfx-ray-a" -> <|"sha256" -> Hash[k1, "SHA256", "HexString"], "active" -> True, "added" -> "x"|>, "sfx-ray-b" -> <|"sha256" -> "00", "active" -> False, "added" -> "y"|>|>;
res = {}; tst[n_, v_] := AppendTo[res, n -> TrueQ[v]];
tst["short reader refused", StringStartsQ[driveNessaReaderSet["short"], "Refused"]];
tst["reader set", driveNessaReaderSet[R] === "set"];
data = StringToByteArray["hello cutter"];
p1 = driveHandle[<|"mode" -> "put", "id" -> "sfx-ray-a", "key" -> k1, "name" -> "job T-0002.dxf", "sha256" -> Hash[data, "SHA256", "HexString"], "data" -> BaseEncode[data]|>];
tst["put stored", TrueQ[p1["ok"]]];
p2 = driveHandle[<|"mode" -> "put", "id" -> "sfx-ray-a", "key" -> "wrong", "name" -> "x.txt", "sha256" -> "", "data" -> ""|>];
tst["bad key refused", p2["error"] === "refused"];
tst["arrivals recorded, no key", Length[Select[Keys[cloud], StringStartsQ[#, "Drive/arrivals/"] &]] === 2 && ! StringContainsQ[ToString[Values[cloud], InputForm], "wrong"]];
d = DateString[TimeZoneConvert[Now, 0], "ISODate"];
r = driveHandle[<|"mode" -> "nessa_records", "reader" -> R, "from" -> d, "to" -> d|>];
tst["records ok", TrueQ[r["ok"]]];
tst["file listed", MemberQ[Lookup[r["files"], "name"], "job T-0002.dxf"] && First[r["files"]]["bytes"] === 12];
tst["refusal listed", Length[r["refusals"]] === 1 && r["refusals"][[1]]["outcome"] === "refused"];
tst["drives listed", Sort[Lookup[r["drives"], "id"]] === {"sfx-ray-a", "sfx-ray-b"}];
tst["no key or contents in reply", ! StringContainsQ[ExportString[r, "RawJSON"], k1 | "hello cutter" | "sha256"]];
tst["wrong reader refused", driveHandle[<|"mode" -> "nessa_records", "reader" -> "nope", "from" -> d, "to" -> d|>]["error"] === "refused"];
tst["window over 7 days refused", ! TrueQ[driveHandle[<|"mode" -> "nessa_records", "reader" -> R, "from" -> "2026-12-01", "to" -> "2026-12-20"|>]["ok"]]];
r1 = driveHandle[<|"mode" -> "nessa_records", "reader" -> R, "from" -> d, "to" -> d, "id" -> "sfx-ray-b"|>];
tst["one drive", r1["files"] === {} && r1["refusals"] === {} && Length[r1["drives"]] === 1];
tst["ping version", driveHandle[<|"mode" -> "ping"|>]["version"] === "1.0a7"];
{Count[res, _ -> True], Length[res], Select[res, Last[#] === False &]}

]
