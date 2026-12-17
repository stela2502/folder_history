#!/usr/bin/env bash
set -euo pipefail
kind=$1
version=$2
mkdir -p packages
out=$(realpath packages)
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
install -Dm755 dist/folder-history "$root/usr/bin/folder-history"
install -Dm755 dist/folder-history-cli "$root/usr/bin/folder-history-cli"
install -Dm644 packaging/folder-history.desktop "$root/usr/share/applications/folder-history.desktop"
install -Dm644 packaging/folder-history.svg "$root/usr/share/icons/hicolor/scalable/apps/folder-history.svg"
case "$kind" in
 deb)
 mkdir -p "$root/DEBIAN"
 cat > "$root/DEBIAN/control" <<CONTROL
Package: folder-history
Version: $version
Architecture: amd64
Maintainer: Stefan Lang
Depends: libc6 (>= 2.39), libgcc-s1, libgl1, libegl1, libx11-6, libxcursor1, libxi6, libxrandr2, libxkbcommon0, libwayland-client0, libdbus-1-3
Recommends: xdg-desktop-portal
Description: Offline research folder history and provenance explorer
CONTROL
 dpkg-deb --root-owner-group --build "$root" "$out/folder-history_${version}_amd64.deb"
 ;;
 rpm)
 top=$(mktemp -d)
 mkdir -p "$top"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
 cat > "$top/SPECS/folder-history.spec" <<SPEC
Name: folder-history
Version: $version
Release: 1
Summary: Offline research folder history and provenance explorer
License: MIT
%global debug_package %{nil}
%description
Research folder history, search and provenance explorer.
%install
mkdir -p %{buildroot}
cp -a $root/usr %{buildroot}/
%files
/usr/bin/folder-history
/usr/bin/folder-history-cli
/usr/share/applications/folder-history.desktop
/usr/share/icons/hicolor/scalable/apps/folder-history.svg
SPEC
 rpmbuild --define "_topdir $top" -bb "$top/SPECS/folder-history.spec"
 find "$top/RPMS" -name '*.rpm' -exec cp {} "$out/" \;
 rm -rf "$top"
 ;;
 *) exit 2;;
esac
