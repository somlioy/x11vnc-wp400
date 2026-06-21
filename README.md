# x11vnc for WAGO WP400

Firmware-specific `x11vnc` IPK for WAGO WP400 web panels running firmware 30.

Package asset:

```text
x11vnc-wp400_0.9.16-fw30-1_arm64.ipk
```

This package shares the existing physical X11 display on TCP port 5900. It does not create a virtual desktop.

For x11vnc runtime requirements and manual library collection, see [X11VNC_RUNTIME_REQUIREMENTS.md](X11VNC_RUNTIME_REQUIREMENTS.md).

## Validated target

This package has been validated on:

* WAGO WP400
* AArch64
* firmware family 30
* X11 display `:0`
* SysV-style startup

## What the IPK contains

* `x11vnc` 0.9.16 for ARM64
* private runtime libraries under `/opt/x11vnc/lib`
* wrapper script at `/opt/x11vnc/run-x11vnc`
* SysV init script at `/etc/init.d/x11vnc`
* boot link `/etc/rc.d/S99_x11vnc`
* x11vnc rc file `/etc/x11vnc/x11vnc.conf`
* repository and third-party license notices under `/usr/share/doc/x11vnc-wp400`

## Install through WAGO WBM

Open the WP400 Web-Based Management interface and navigate to:

```text
Configuration
\-- Software Uploads
```

![WBM Software Uploads path](images/wbm.png)

Under **Upload new Software**:

1. Select the IPK.
2. Leave **Force install** disabled for a normal first installation or upgrade.
3. Enable **Force install** when reinstalling the same version, downgrading, or resolving file-ownership conflicts.
4. Select **Install**.
5. Wait for the result.

The uploaded IPK is deleted automatically by WBM after installation.

## Install through SSH

Copy the IPK to the panel:

```sh
scp \
    x11vnc-wp400_0.9.16-fw30-1_arm64.ipk \
    root@PANEL_IP:/tmp/
```

Install:

```sh
opkg install \
    /tmp/x11vnc-wp400_0.9.16-fw30-1_arm64.ipk
```

For reinstall, same-version installation, downgrade, or file-ownership conflict:

```sh
opkg install --force-reinstall \
    /tmp/x11vnc-wp400_0.9.16-fw30-1_arm64.ipk
```

This is not an official WAGO package.

## Release naming suggestion

Use one versioned asset and one stable alias for GitHub releases.

Suggested pair:

```text
x11vnc-wp400_0.9.16-fw30-1_arm64.ipk
x11vnc-wp400_latest_arm64.ipk
```

Keep the versioned filename for traceability and the stable alias for scripts or `latest/download` links that should not depend on the build version.

## Use the service

Boot startup is enabled by default.

Disable boot startup if needed:

```sh
/etc/init.d/x11vnc disable
```

Re-enable it with:

```sh
/etc/init.d/x11vnc enable
```

`enable` and `disable` only control whether x11vnc starts automatically at boot. They do not block manual `start`, `stop`, `restart`, or `status` commands.

Optional: create a VNC password.

Run:

```sh
/opt/x11vnc/run-x11vnc \
    -storepasswd \
    /etc/x11vnc/passwd
```

When prompted, enter the password twice and answer `yes` when asked to write the password to `/etc/x11vnc/passwd`.

Then restrict the file:

```sh
chmod 600 /etc/x11vnc/passwd
```

If you do not create a password, x11vnc starts without password authentication.

Start, restart, stop, and check status:

```sh
/etc/init.d/x11vnc start
/etc/init.d/x11vnc restart
/etc/init.d/x11vnc stop
/etc/init.d/x11vnc status
```

The service waits for `/tmp/.X11-unix/X0` and uses display `:0`.

## Configuration notes

`/etc/x11vnc/x11vnc.conf` is installed from the package and registered as an `opkg` conffile.

The VNC password is not included in the IPK and is preserved across normal upgrades.

`opkg remove x11vnc-wp400` removes the boot link, runtime log, password file, and the `/etc/x11vnc` directory if it becomes empty. Because `/etc/x11vnc/x11vnc.conf` is registered as an `opkg` conffile, `opkg` may keep it on uninstall if it was modified on the device.

## License

The MIT License in [LICENSE](LICENSE) applies only to the original packaging, integration, configuration, helper scripts, and documentation in this repository.

Third-party executables and shared libraries distributed in release assets, including `x11vnc` and bundled runtime libraries, are not relicensed by this repository and remain under their respective upstream licenses. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the collected copyright files in [ipk-source/licenses](ipk-source/licenses).
