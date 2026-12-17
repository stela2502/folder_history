#!/usr/bin/env bash
set -euo pipefail
version=$1
arch=$2
mkdir -p packages
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
app="$root/Applications/FolderHistory.app/Contents"
mkdir -p "$app/MacOS" "$root/usr/local/bin"
cp dist/folder-history "$app/MacOS/"
cp dist/folder-history-cli "$root/usr/local/bin/"
cat > "$app/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>folder-history</string>
<key>CFBundleIdentifier</key><string>io.github.stela2502.folder-history</string>
<key>CFBundleName</key><string>FolderHistory</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
</dict></plist>
PLIST
codesign --force --sign - "$app"
pkgbuild --root "$root" --identifier io.github.stela2502.folder-history --version "$version" --install-location / "packages/folder-history-${version}-${arch}.pkg"
