#!/bin/bash
# Tests the macOS uploader against the stand-in kernel (runs on Linux or macOS; no disk image).
# (c) Computational Classnotes - CC BY-NC-SA 4.0
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"
mkdir -p "$T/app" "$T/vol/sub" "$T/store"
PORT=8765
python3 "$HERE/mock_drivekernel.py" "$T/store" $PORT & SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT
sleep 1

cat > "$T/app/config" <<EOF
DRIVE_URL="http://127.0.0.1:$PORT/"
DRIVE_ID="test-customer"
VOLUME="$T/vol"
MAX_BYTES=2000000
SETTLE_SECONDS=2
EOF
printf '%s' 'test-key' > "$T/app/key"

head -c 1500000 /dev/urandom > "$T/vol/photo one.jpg"
printf 'hello\n' > "$T/vol/sub/note.txt"
head -c 3000000 /dev/urandom > "$T/vol/big.bin"
printf 'x' > "$T/vol/.DS_Store"
printf 'y' > "$T/vol/~\$draft.docx"
touch -d '-10 seconds' "$T/vol/photo one.jpg" "$T/vol/sub/note.txt" "$T/vol/big.bin" 2>/dev/null || touch -A -000010 "$T/vol/"*
printf 'fresh' > "$T/vol/fresh.txt"          # too new: must wait

run() { CCN_DRIVE_APP="$T/app" CCN_DRIVE_LOG="$T/log" SKIP_MOUNT=1 ONCE=1 bash "$HERE/../macos/ccn-drive-uploader.sh"; }
run

pass=0; fail=0
check() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
check "photo stored, identical" 'cmp -s "$T/store/test-customer/photo one.jpg" "$T/vol/Uploaded/photo one.jpg"'
check "sub-folder kept"        'cmp -s "$T/store/test-customer/sub/note.txt" "$T/vol/Uploaded/sub/note.txt"'
check "big file moved aside"   '[ -f "$T/vol/Too large/big.bin" ] && [ ! -e "$T/store/test-customer/big.bin" ]'
check "hidden file left"       '[ -f "$T/vol/.DS_Store" ] && [ ! -e "$T/store/test-customer/.DS_Store" ]'
check "Office lock file left"  '[ -f "$T/vol/~\$draft.docx" ]'
check "address logged"        'grep -q "uploaded: photo one.jpg -> https://www.wolframcloud.com/obj/ccn/Drive/inbox/test-customer/photo one.jpg" "$T/log"'
check "fresh file waits"       '[ -f "$T/vol/fresh.txt" ] && [ ! -e "$T/store/test-customer/fresh.txt" ]'

sleep 3; run
check "fresh file goes later"  '[ -f "$T/vol/Uploaded/fresh.txt" ] && [ -f "$T/store/test-customer/fresh.txt" ]'

printf 'again\n' > "$T/vol/sub/note.txt"; touch -d '-10 seconds' "$T/vol/sub/note.txt"; run
check "no overwrite in Uploaded" '[ "$(ls "$T/vol/Uploaded/sub" | wc -l)" -eq 2 ]'

printf '%s' 'wrong-key' > "$T/app/key"
printf 'z\n' > "$T/vol/refused.txt"; touch -d '-10 seconds' "$T/vol/refused.txt"; run
check "wrong key: file stays"  '[ -f "$T/vol/refused.txt" ] && grep -q "refused" "$T/log"'

echo "passed $pass, failed $fail"
[ "$fail" -eq 0 ]
