#!/bin/bash
set -e

APP_NAME="PwdGenWidget.app"
BIN_NAME="PwdGenWidget"

echo "Cleaning up..."
rm -rf "$APP_NAME"
mkdir -p "$APP_NAME/Contents/MacOS"
mkdir -p "$APP_NAME/Contents/Resources"

echo "Copying resources..."
cp -R src/Resources/* "$APP_NAME/Contents/Resources/"

echo "Compiling Swift code..."
swiftc src/main.swift -o "$APP_NAME/Contents/MacOS/$BIN_NAME" -target arm64-apple-macos11

echo "Creating Info.plist..."
cat <<EOF > "$APP_NAME/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$BIN_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.antigravity.pwdgenwidget</string>
    <key>CFBundleName</key>
    <string>$BIN_NAME</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

echo "Build complete. Output: $APP_NAME"
