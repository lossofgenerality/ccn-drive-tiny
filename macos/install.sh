#!/bin/bash
# CCN Drive Tiny, macOS installer: makes the "CCN Drive" volume (a small disk image, a built-in
# macOS feature), installs the uploader and starts it at every sign-in. No administrator rights,
# no drivers. Run from this folder:  bash install.sh
# © Computational Classnotes · CC BY-NC-SA 4.0
# By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory
set -e

HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Library/Application Support/CCN Drive Tiny"
IMAGE="$APP/CCN Drive.sparsebundle"
AGENT="$HOME/Library/LaunchAgents/com.compclassnotes.drive-tiny.plist"
URL_DEFAULT="https://www.wolframcloud.com/obj/ccn/DriveKernel"

echo "CCN Drive Tiny: installation"
mkdir -p "$APP" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"

if [ -f "$APP/config" ]; then
  echo "A configuration already exists; it is kept."
else
  read -r -p "Your CCN Drive ID (given by CCN): " DRIVE_ID
  read -r -s -p "Your CCN Drive key (given by CCN; not shown): " DRIVE_KEY; echo
  umask 077
  cat > "$APP/config" <<EOF
DRIVE_URL="$URL_DEFAULT"
DRIVE_ID="$DRIVE_ID"
EOF
  printf '%s' "$DRIVE_KEY" > "$APP/key"
  chmod 600 "$APP/config" "$APP/key"
  umask 022
fi

if [ ! -d "$IMAGE" ]; then
  hdiutil create -size 2g -type SPARSEBUNDLE -fs APFS -volname "CCN Drive" "$IMAGE" -quiet
  echo "Made the volume CCN Drive (grows as needed, at most 2 GB)."
fi
[ -d "/Volumes/CCN Drive" ] || hdiutil attach "$IMAGE" -quiet

cp "$HERE/ccn-drive-uploader.sh" "$APP/ccn-drive-uploader.sh"
chmod 755 "$APP/ccn-drive-uploader.sh"

cat > "$AGENT" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>com.compclassnotes.drive-tiny</string>
  <key>ProgramArguments</key>
  <array><string>/bin/bash</string><string>$APP/ccn-drive-uploader.sh</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>30</integer>
</dict>
</plist>
EOF

launchctl bootout "gui/$(id -u)/com.compclassnotes.drive-tiny" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$AGENT"

echo
echo "Done. \"CCN Drive\" is in Finder's sidebar and in every Save dialogue."
echo "Files put on it are sent to CCN and then moved to its Uploaded folder."
echo "Log: ~/Library/Logs/CCN Drive Tiny.log"
