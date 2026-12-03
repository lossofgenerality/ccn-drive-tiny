#!/usr/bin/env bash
# Tests the Windows uploader (windows/ccn-drive-uploader.ps1) against the stand-in kernel, with
# PowerShell 7 (pwsh) on Linux or macOS. No drive letter is made outside Windows; everything else
# runs as on a PC. Windows PowerShell 5.1 itself can only be tried on a PC.
# (c) Computational Classnotes - CC BY-NC-SA 4.0
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
PWSH="${PWSH:-$(command -v pwsh || echo /opt/pwsh/pwsh)}"
T="$(mktemp -d)"
D="$T/app/Drive"
mkdir -p "$D/sub" "$T/store"
PORT=8766
python3 "$HERE/mock_drivekernel.py" "$T/store" $PORT & SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT
sleep 1

cfg() { printf '{ "url": "http://127.0.0.1:%s/", "id": "test-customer", "key": "%s", "letter": "K", "maxBytes": 2000000, "settleSeconds": 2 }' "$PORT" "$1" > "$T/app/config.json"; }
cfg test-key

head -c 1500000 /dev/urandom > "$D/photo one.jpg"
printf 'hello\n' > "$D/sub/note.txt"
printf 'Schürze, 12 Stück\n' > "$D/Bestellung Müller.txt"
printf 'apron\n' > "$D/エプロン注文.txt"
head -c 3000000 /dev/urandom > "$D/big.bin"
printf 'x' > "$D/.hidden"
printf 'y' > "$D/~\$draft.docx"
printf 'p' > "$D/download.part"
touch -d '-10 seconds' "$D/photo one.jpg" "$D/sub/note.txt" "$D/Bestellung Müller.txt" "$D/エプロン注文.txt" "$D/big.bin" "$D/download.part"
printf 'fresh' > "$D/fresh.txt"          # too new: must wait

run() { CCN_DRIVE_APP="$T/app" "$PWSH" -NoProfile -File "$HERE/../windows/ccn-drive-uploader.ps1" -Once; }
run

S="$T/store/test-customer"; L="$T/app/CCN Drive Tiny.log"
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
check "photo stored, identical"   'cmp -s "$S/photo one.jpg" "$D/Uploaded/photo one.jpg"'
check "sub-folder kept"           'cmp -s "$S/sub/note.txt" "$D/Uploaded/sub/note.txt"'
check "accented name kept"        'cmp -s "$S/Bestellung Müller.txt" "$D/Uploaded/Bestellung Müller.txt"'
check "Japanese name kept"        'cmp -s "$S/エプロン注文.txt" "$D/Uploaded/エプロン注文.txt"'
check "big file moved aside"      '[ -f "$D/Too large/big.bin" ] && [ ! -e "$S/big.bin" ]'
check "hidden file left"          '[ -f "$D/.hidden" ] && [ ! -e "$S/.hidden" ]'
check "Office lock file left"     '[ -f "$D/~\$draft.docx" ]'
check "partial download left"     '[ -f "$D/download.part" ] && [ ! -e "$S/download.part" ]'
check "address logged"            'grep -q "uploaded: photo one.jpg -> https://www.wolframcloud.com/obj/ccn/Drive/inbox/test-customer/photo one.jpg" "$L"'
check "fresh file waits"          '[ -f "$D/fresh.txt" ] && [ ! -e "$S/fresh.txt" ]'

sleep 3; run
check "fresh file goes later"     '[ -f "$D/Uploaded/fresh.txt" ] && [ -f "$S/fresh.txt" ]'
check "Uploaded not sent again"   '[ "$(grep -c "uploaded: photo one.jpg" "$L")" -eq 1 ]'

printf 'again\n' > "$D/sub/note.txt"; touch -d '-10 seconds' "$D/sub/note.txt"; run
check "no overwrite in Uploaded"  '[ "$(ls "$D/Uploaded/sub" | wc -l)" -eq 2 ]'

cfg wrong-key
printf 'z\n' > "$D/refused.txt"; touch -d '-10 seconds' "$D/refused.txt"; run
check "wrong key: file stays"     '[ -f "$D/refused.txt" ] && grep -q "refused" "$L"'

kill $SERVER 2>/dev/null; sleep 0.5; cfg test-key
printf 'o\n' > "$D/offline.txt"; touch -d '-10 seconds' "$D/offline.txt"; run
check "offline: file waits"       '[ -f "$D/offline.txt" ] && grep -q "not uploaded yet (will retry): offline.txt" "$L"'

python3 "$HERE/mock_drivekernel.py" "$T/store" $PORT & SERVER=$!; sleep 1; run
check "back online: file goes"    '[ -f "$D/Uploaded/offline.txt" ] && [ -f "$S/offline.txt" ]'

echo "passed $pass, failed $fail"
[ $fail -eq 0 ]
