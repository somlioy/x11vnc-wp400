# x11vnc runtime requirements and manual library collection

Use this document when you need the x11vnc runtime requirements or when a prepared WP400 is not available as the source for the binary and private libraries.

**NOTE: THESE REQUIREMENTS ARE ONLY FOR DOCUMENTATION PURPOSES.**

**THE RELEASED PACKAGE CONTAINS THE NECESSARY LIBRARIES.**

## Package source files

The IPK source files are tracked in the repository under `ipk-source/`:

* `ipk-source/data/etc/x11vnc/x11vnc.conf`
* `ipk-source/data/etc/init.d/x11vnc`
* `ipk-source/data/opt/x11vnc/run-x11vnc`
* `ipk-source/control/control`
* `ipk-source/control/conffiles`
* `ipk-source/control/preinst`
* `ipk-source/control/postinst`
* `ipk-source/control/prerm`
* `ipk-source/control/postrm`
* `ipk-source/licenses/*.copyright`

## Runtime requirements

The package is built from the Debian Bullseye ARM64 `x11vnc` package and its ARM64 runtime dependencies.

After downloading and extracting the Debian packages, the relevant source files are typically located under:

```text
usr/bin/x11vnc
usr/lib/aarch64-linux-gnu/
```

For deployment on the WP400, the executable and required private libraries are placed under:

```text
/opt/x11vnc/bin/x11vnc
/opt/x11vnc/lib/
```

The validated private runtime bundle contains:

```text
libvncserver.so.1
libvncclient.so.1
libssl.so.1.1
libcrypto.so.1.1
libcrypt.so.1
libjpeg.so.62
libgnutls.so.30
libsasl2.so.2
libavahi-common.so.3
libavahi-client.so.3
libdbus-1.so.3
libgcrypt.so.20
libgpg-error.so.0
libp11-kit.so.0
libidn2.so.0
libunistring.so.2
libtasn1.so.6
libnettle.so.8
libhogweed.so.6
libgmp.so.10
libXau.so.6
libsystemd.so.0
libffi.so.7
liblzma.so.5
libzstd.so.1
liblz4.so.1
```

These are the private bundle contents, not the complete runtime dependency set. The WP400 continues to use its own glibc, dynamic loader, and compatible X11 libraries from `/lib` and `/usr/lib`.

Keep `libgcrypt.so.20` and `libgpg-error.so.0` as a matched private pair. Keep `libcrypt.so.1` private because the WP400 system version does not provide the required `XCRYPT_2.0` symbol version.


## Manual collection

Use a Debian Bullseye ARM64 package download to create the binary and library bundle.

Download the Debian ARM64 package set:

```sh
mkdir -p "$HOME/wp400-x11vnc-debs"

docker run --rm \
    -v "$HOME/wp400-x11vnc-debs:/output" \
    debian:bullseye \
    bash -c '
        set -e
        dpkg --add-architecture arm64
        apt-get update
        apt-get install -y \
            --download-only \
            -o Dir::Cache::archives=/output \
            x11vnc:arm64
        rm -f /output/lock
        rm -rf /output/partial
    '
```

Extract the packages:

```sh
rm -rf "$HOME/wp400-x11vnc-root"
mkdir -p "$HOME/wp400-x11vnc-root"

for packageFile in "$HOME/wp400-x11vnc-debs"/*.deb; do
    dpkg-deb -x \
        "$packageFile" \
        "$HOME/wp400-x11vnc-root"
done
```

Create the private bundle:

```sh
rm -rf "$HOME/wp400-x11vnc-private"

mkdir -p \
    "$HOME/wp400-x11vnc-private/bin" \
    "$HOME/wp400-x11vnc-private/lib"

cp \
    "$HOME/wp400-x11vnc-root/usr/bin/x11vnc" \
    "$HOME/wp400-x11vnc-private/bin/x11vnc"

find "$HOME/wp400-x11vnc-root" \
    -path '*/aarch64-linux-gnu/*' \
    -type f \
    -name '*.so*' \
    -exec cp -a {} "$HOME/wp400-x11vnc-private/lib/" \;

find "$HOME/wp400-x11vnc-root" \
    -path '*/aarch64-linux-gnu/*' \
    -type l \
    -name '*.so*' \
    -exec cp -a {} "$HOME/wp400-x11vnc-private/lib/" \;

chmod 755 "$HOME/wp400-x11vnc-private/bin/x11vnc"
```

Remove core Debian runtime files:

```sh
rm -f \
    "$HOME/wp400-x11vnc-private/lib/libc.so"* \
    "$HOME/wp400-x11vnc-private/lib/libpthread.so"* \
    "$HOME/wp400-x11vnc-private/lib/libdl.so"* \
    "$HOME/wp400-x11vnc-private/lib/librt.so"* \
    "$HOME/wp400-x11vnc-private/lib/libm.so"* \
    "$HOME/wp400-x11vnc-private/lib/ld-linux-aarch64.so"*
```

Copy the result into the repository source tree:

```sh
mkdir -p \
    ipk-source/data/opt/x11vnc/bin \
    ipk-source/data/opt/x11vnc/lib

cp \
    "$HOME/wp400-x11vnc-private/bin/x11vnc" \
    ipk-source/data/opt/x11vnc/bin/x11vnc

cp -pr \
    "$HOME/wp400-x11vnc-private/lib/." \
    ipk-source/data/opt/x11vnc/lib/
```

The repository source tree now contains the package metadata, default configuration, init script, wrapper, binary, private libraries, and the tracked third-party license files.
