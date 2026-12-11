#!/bin/bash
# CCN Drive Tiny, macOS uploader: watches the "CCN Drive" volume and sends each finished file
# to the CCN Cloud (DriveKernel, account ccn); a file that has arrived is moved to "Uploaded".
# Nothing is ever deleted. Runs at sign-in from the LaunchAgent made by install.sh.
# © Computational Classnotes · CC BY-NC-SA 4.0
# By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory

APP="${CCN_DRIVE_APP:-$HOME/Library/Application Support/CCN Drive Tiny}"
CONF="$APP/config"
LOG="${CCN_DRIVE_LOG:-$HOME/Library/Logs/CCN Drive Tiny.log}"

# config: DRIVE_URL, DRIVE_ID; optional VOLUME, MAX_BYTES, SETTLE_SECONDS, POLL_SECONDS
# the customer's key is kept alone in "$APP/key" (no newline), so it never appears on a command line
KEYFILE="$APP/key"
if [ ! -r "$CONF" ]; then echo "CCN Drive Tiny: no config at $CONF" >&2; exit 1; fi
if [ ! -r "$KEYFILE" ]; then echo "CCN Drive Tiny: no key at $KEYFILE" >&2; exit 1; fi
. "$CONF"
VOLUME="${VOLUME:-/Volumes/CCN Drive}"
IMAGE="${IMAGE:-$APP/CCN Drive.sparsebundle}"
MAX_BYTES="${MAX_BYTES:-10485760}"
SETTLE_SECONDS="${SETTLE_SECONDS:-5}"
POLL_SECONDS="${POLL_SECONDS:-5}"
ONCE="${ONCE:-0}"

log() { printf '%s  %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >> "$LOG"; }

if [ "$(uname)" = "Darwin" ]; then
  file_size()  { stat -f %z "$1"; }
  file_mtime() { stat -f %m "$1"; }
else                                   # for the tests on Linux
  file_size()  { stat -c %s "$1"; }
  file_mtime() { stat -c %Y "$1"; }
fi
sha256_of()  { if command -v shasum >/dev/null; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1; }
b64_of()     { base64 < "$1" | tr -d '\n'; }

ensure_volume() {
  if [ ! -d "$VOLUME" ] && [ "${SKIP_MOUNT:-0}" != "1" ]; then
    hdiutil attach "$IMAGE" -quiet && log "mounted $VOLUME"
  fi
  [ -d "$VOLUME" ] || return 1
  mkdir -p "$VOLUME/Uploaded" "$VOLUME/Too large"
}

# the place a file goes inside Uploaded (or Too large), keeping its sub-folders, never over another file
destination() {   # $1 folder, $2 relative path
  local dest="$1/$2"
  if [ -e "$dest" ]; then
    local dir base stem ext
    dir=$(dirname "$dest"); base=$(basename "$dest")
    stem="${base%.*}"; ext=""; [ "$stem" != "$base" ] && ext=".${base##*.}"
    dest="$dir/$stem $(date '+%Y%m%d-%H%M%S')$ext"
  fi
  mkdir -p "$(dirname "$dest")"
  printf '%s' "$dest"
}

upload() {   # $1 full path, $2 relative path; prints the reply
  local sha
  sha=$(sha256_of "$1")
  # multipart/form-data: the CCN Cloud drops url-encoded bodies above about 2 MB (found 11 December 2026);
  # multipart carries 14 MB and more. --form-string sends names as they are (no @ or < meaning).
  b64_of "$1" | curl -sS --max-time 180 -X POST "$DRIVE_URL" \
    --form-string "mode=put" \
    --form-string "id=$DRIVE_ID" \
    -F "key=<$KEYFILE" \
    --form-string "name=$2" \
    --form-string "sha256=$sha" \
    -F "data=<-"
}

one_pass() {
  local now f rel size age reply dest
  now=$(date +%s)
  find "$VOLUME" -type f \
      ! -path "$VOLUME/Uploaded/*" ! -path "$VOLUME/Too large/*" \
      ! -path "$VOLUME/.*" ! -name '.*' ! -name '~$*' ! -name '*.tmp' ! -name '*.part' ! -name '*.crdownload' \
      -print 2>/dev/null |
  while IFS= read -r f; do
    rel="${f#$VOLUME/}"
    size=$(file_size "$f") || continue
    age=$(( now - $(file_mtime "$f") ))
    [ "$age" -ge "$SETTLE_SECONDS" ] || continue              # still being written
    if [ "$size" -gt "$MAX_BYTES" ]; then
      dest=$(destination "$VOLUME/Too large" "$rel")
      mv "$f" "$dest" && log "too large ($size bytes), moved to Too large: $rel"
      continue
    fi
    reply=$(upload "$f" "$rel" 2>&1)
    if printf '%s' "$reply" | grep -Eq '"ok"[[:space:]]*:[[:space:]]*true'; then
      addr=$(printf '%s' "$reply" | sed -n 's/.*"address"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 | sed 's#\\/#/#g')
      dest=$(destination "$VOLUME/Uploaded" "$rel")
      mv "$f" "$dest" && log "uploaded: $rel${addr:+ -> $addr}"
    else
      log "not uploaded yet (will retry): $rel :: $(printf '%s' "$reply" | head -c 300)"
    fi
  done
}

log "started (volume $VOLUME, account url $DRIVE_URL, id $DRIVE_ID)"
while :; do
  ensure_volume && one_pass
  [ "$ONCE" = "1" ] && break
  sleep "$POLL_SECONDS"
done
