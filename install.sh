#!/bin/bash
set -e

APP_NAME="PwdGenWidget.app"
TARGET_APP_DIR="$HOME/Applications"
PLIST_NAME="com.antigravity.pwdgenwidget.plist"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"

echo "Stopping currently running widget if any..."
pkill PwdGenWidget || true
pkill PwdGen || true
sleep 1

# Remove failed WidgetKit app
rm -rf "$TARGET_APP_DIR/PwdGen.app"

if [ -d "$TARGET_APP_DIR/$APP_NAME" ]; then
    echo "Removing existing installation..."
    rm -rf "$TARGET_APP_DIR/$APP_NAME"
fi

echo "Copying $APP_NAME to $TARGET_APP_DIR..."
cp -R "$APP_NAME" "$TARGET_APP_DIR/"

echo "Creating LaunchAgent for automatic startup..."
mkdir -p "$LAUNCH_AGENTS_DIR"

cat <<EOF > "$LAUNCH_AGENTS_DIR/$PLIST_NAME"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.antigravity.pwdgenwidget</string>
    <key>ProgramArguments</key>
    <array>
        <string>$TARGET_APP_DIR/$APP_NAME/Contents/MacOS/PwdGenWidget</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <false/>
</dict>
</plist>
EOF

echo "Loading LaunchAgent..."
launchctl unload "$LAUNCH_AGENTS_DIR/$PLIST_NAME" 2>/dev/null || true
launchctl load "$LAUNCH_AGENTS_DIR/$PLIST_NAME"

echo "Installation complete!"
echo "Launching the newly installed widget pinned to the desktop..."
open "$TARGET_APP_DIR/$APP_NAME"
