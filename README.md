[![Author](https://img.shields.io/badge/Author-Vadim%20Starichkov-blue?style=for-the-badge)](https://github.com/starichkov)
[![License](https://img.shields.io/github/license/starichkov/proton-pass-deb-updater?style=for-the-badge)](https://github.com/starichkov/proton-pass-deb-updater/blob/main/LICENSE.md)

# Proton Pass DEB Updater

Interactive Bash script for downloading, verifying, and installing the latest Proton Pass DEB package on Debian-based Linux systems.

## Requirements

The following commands must be available:

- `bash`
- `curl`
- `sha512sum`
- `python3`
- `sudo`
- `dpkg`
- `dpkg-deb`

## Usage

Make the script executable if needed:

```shell
chmod +x proton-pass-deb-updater.sh
```

Run it from the project directory:

```shell
./proton-pass-deb-updater.sh
```

The script:

1. Reports the currently installed Proton Pass version.
2. Downloads the latest DEB package to `/tmp/ProtonPass.deb`.
3. Downloads Proton's checksum metadata to `/tmp/version.json`.
4. Displays the downloaded files' sizes and SHA-512 checksums.
5. Reads the expected SHA-512 checksum for the latest stable DEB package.
6. Verifies the downloaded package before installation.
7. Shows the version contained in the verified package.
8. Asks for confirmation before running `sudo dpkg -i`.
9. Reports the installed version after a successful update.

If checksum verification fails, the script stops and does not install the package.

## Downloads and verification

The package and checksum metadata are downloaded from Proton's official endpoints:

- [Proton Pass DEB package](https://proton.me/download/PassDesktop/linux/x64/ProtonPass.deb)
- [Proton Pass version metadata](https://proton.me/download/PassDesktop/linux/x64/version.json)

For installation details, see Proton's [Linux setup instructions](https://proton.me/support/set-up-proton-pass-linux).

## License

See the [LICENSE](LICENSE.md) file for license rights and limitations (MIT).