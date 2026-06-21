#!/bin/bash

set -euo pipefail

packageName="x11vnc-wp400"
packageVersion="0.9.16-fw30-1"
architecture="arm64"

scriptDirectory="$(cd "$(dirname "$0")" && pwd)"
repoRoot="$(cd "$scriptDirectory/.." && pwd)"

packageSourceRoot="$repoRoot/ipk-source"
runtimeSourceRoot="$repoRoot/build/runtime-release/x11vnc-wp400-runtime"
binarySource="$repoRoot/build/debian-root/usr/bin/x11vnc"

workDirectory="$repoRoot/build/ipk-work"
outputDirectory="$repoRoot/dist"
packageRoot="$workDirectory/data"
controlRoot="$workDirectory/control"

outputFilename="${packageName}_${packageVersion}_${architecture}.ipk"
outputPath="$outputDirectory/$outputFilename"

fail()
{
    echo "ERROR: $*" >&2
    exit 1
}

require_file()
{
    [ -f "$1" ] || fail "Missing required file: $1"
}

require_directory()
{
    [ -d "$1" ] || fail "Missing required directory: $1"
}

install_lf()
{
    mode="$1"
    sourcePath="$2"
    targetPath="$3"

    tr -d '\r' <"$sourcePath" >"$targetPath"
    chmod "$mode" "$targetPath"
}

packageConfigSource="$packageSourceRoot/data/etc/x11vnc/x11vnc.conf"
packageInitSource="$packageSourceRoot/data/etc/init.d/x11vnc"
packageWrapperSource="$packageSourceRoot/data/opt/x11vnc/run-x11vnc"
packageControlSource="$packageSourceRoot/control/control"
packageConffilesSource="$packageSourceRoot/control/conffiles"
packagePreinstSource="$packageSourceRoot/control/preinst"
packagePostinstSource="$packageSourceRoot/control/postinst"
packagePrermSource="$packageSourceRoot/control/prerm"
packagePostrmSource="$packageSourceRoot/control/postrm"
runtimeLibrarySourceRoot="$runtimeSourceRoot/lib"
runtimeLicenseSourceRoot="$runtimeSourceRoot/licenses"
repositoryLicenseSource="$repoRoot/LICENSE"
repositoryNoticeSource="$repoRoot/NOTICE"
thirdPartyNoticesSource="$repoRoot/THIRD_PARTY_NOTICES.md"

requiredRuntimeLibraries="
libavahi-client.so.3
libavahi-common.so.3
libcrypto.so.1.1
libcrypt.so.1
libdbus-1.so.3
libffi.so.7
libgcrypt.so.20
libgmp.so.10
libgnutls.so.30
libgpg-error.so.0
libhogweed.so.6
libidn2.so.0
libjpeg.so.62
liblz4.so.1
liblzma.so.5
libnettle.so.8
libp11-kit.so.0
libsasl2.so.2
libssl.so.1.1
libsystemd.so.0
libtasn1.so.6
libunistring.so.2
libvncclient.so.1
libvncserver.so.1
libXau.so.6
libzstd.so.1
"

echo "Checking required local build files"

require_file "$binarySource"
require_file "$packageConfigSource"
require_file "$packageInitSource"
require_file "$packageWrapperSource"
require_file "$packageControlSource"
require_file "$packageConffilesSource"
require_file "$packagePreinstSource"
require_file "$packagePostinstSource"
require_file "$packagePrermSource"
require_file "$packagePostrmSource"
require_file "$repositoryLicenseSource"
require_file "$repositoryNoticeSource"
require_file "$thirdPartyNoticesSource"
require_directory "$runtimeLibrarySourceRoot"
require_directory "$runtimeLicenseSourceRoot"

for libraryName in $requiredRuntimeLibraries; do
    require_file "$runtimeLibrarySourceRoot/$libraryName"
done

require_file "$runtimeLicenseSourceRoot/x11vnc.copyright"
require_file "$runtimeLicenseSourceRoot/libgpg-error0.copyright"

rm -rf "$workDirectory"
mkdir -p "$packageRoot/opt/x11vnc/bin"
mkdir -p "$packageRoot/opt/x11vnc/lib"
mkdir -p "$packageRoot/usr/share/doc/x11vnc-wp400/licenses"
mkdir -p "$packageRoot/etc/init.d"
mkdir -p "$packageRoot/etc/rc.d"
mkdir -p "$packageRoot/etc"
mkdir -p "$packageRoot/etc/x11vnc"
mkdir -p "$controlRoot"
mkdir -p "$outputDirectory"

install -m 0755 "$binarySource" "$packageRoot/opt/x11vnc/bin/x11vnc"
cp -a "$runtimeLibrarySourceRoot/." "$packageRoot/opt/x11vnc/lib/"

find "$packageRoot/opt/x11vnc/lib" -type d -exec chmod 0755 {} \;
find "$packageRoot/opt/x11vnc/lib" -type f -exec chmod 0644 {} \;

install_lf 0755 "$packageWrapperSource" "$packageRoot/opt/x11vnc/run-x11vnc"
install_lf 0755 "$packageInitSource" "$packageRoot/etc/init.d/x11vnc"
install_lf 0644 "$packageConfigSource" "$packageRoot/etc/x11vnc/x11vnc.conf"

cp -a "$runtimeLicenseSourceRoot/." "$packageRoot/usr/share/doc/x11vnc-wp400/licenses/"
install -m 0644 "$repositoryLicenseSource" "$packageRoot/usr/share/doc/x11vnc-wp400/LICENSE"
install -m 0644 "$repositoryNoticeSource" "$packageRoot/usr/share/doc/x11vnc-wp400/NOTICE"
install -m 0644 "$thirdPartyNoticesSource" "$packageRoot/usr/share/doc/x11vnc-wp400/THIRD_PARTY_NOTICES.md"

ln -s ../init.d/x11vnc "$packageRoot/etc/rc.d/S99_x11vnc"

installedSize="$(
    du -sk "$packageRoot" |
    awk '{print $1}'
)"

sed \
    "s/__INSTALLED_SIZE__/$installedSize/" \
    "$packageControlSource" |
    tr -d '\r' \
    >"$controlRoot/control"

install_lf 0644 "$packageConffilesSource" "$controlRoot/conffiles"
install_lf 0755 "$packagePreinstSource" "$controlRoot/preinst"
install_lf 0755 "$packagePostinstSource" "$controlRoot/postinst"
install_lf 0755 "$packagePrermSource" "$controlRoot/prerm"
install_lf 0755 "$packagePostrmSource" "$controlRoot/postrm"

(
    cd "$packageRoot"
    find . -mindepth 1 -type f -print0 |
        sort -z |
        xargs -0 md5sum
) >"$controlRoot/md5sums"

(
    cd "$controlRoot"
    tar --numeric-owner --owner=0 --group=0 \
        -czf "$workDirectory/control.tar.gz" \
        control conffiles preinst postinst prerm postrm md5sums
)

(
    cd "$packageRoot"
    tar --numeric-owner --owner=0 --group=0 \
        -czf "$workDirectory/data.tar.gz" \
        opt etc usr
)

printf '2.0\n' >"$workDirectory/debian-binary"
rm -f "$outputPath"

(
    cd "$workDirectory"
    ar r "$outputPath" debian-binary control.tar.gz data.tar.gz
)

echo "Created: $outputPath"
echo "Installed-Size: $installedSize KiB"
