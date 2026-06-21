# Third-party software notices

The generated IPK contains third-party software collected from Debian Bullseye
ARM64 packages and repackaged for deployment on WAGO WP400 firmware 30.

Original packaging scripts, configuration files, init scripts, helper scripts,
and documentation in this repository are covered by the repository
[MIT License](LICENSE). The third-party executables and shared libraries listed
below retain their upstream licenses and copyright notices.

The package includes these third-party components:

- x11vnc
- LibVNCServer
- LibVNCClient
- OpenSSL 1.1 runtime libraries
- GnuTLS runtime libraries
- Avahi runtime libraries
- Cyrus SASL runtime libraries
- libjpeg runtime libraries
- libgcrypt and libgpg-error
- supporting transitive runtime libraries

Each component remains subject to its respective upstream copyright and
license terms.

Collected Debian copyright files are committed in
[ipk-source/licenses](ipk-source/licenses) and are installed into generated IPK
packages under:

```text
/usr/share/doc/x11vnc-wp400/licenses
```

License summary:

| Component | License family from collected notices |
| --- | --- |
| x11vnc | GPL-2.0-or-later with x11vnc's OpenSSL linking exception |
| LibVNCServer / LibVNCClient | GPL-2+ with additional notices for bundled files |
| OpenSSL 1.1 runtime libraries | OpenSSL and original SSLeay licenses |
| GnuTLS runtime libraries | LGPL/GPL family with additional notices |
| Avahi runtime libraries | LGPL-2.1+ with additional notices |
| Cyrus SASL runtime libraries | BSD-style and GPL-3+ notices |
| libjpeg-turbo runtime libraries | BSD-style, zlib, Expat, NTP, and related notices |
| libgcrypt / libgpg-error | LGPL/GPL family with additional notices |
| Other runtime libraries | See the matching `.copyright` file for each library |

The x11vnc project is maintained separately by LibVNC:

https://github.com/LibVNC/x11vnc

The repository owner does not claim ownership of third-party executables or
libraries included in release assets.
