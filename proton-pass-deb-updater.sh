#!/usr/bin/env bash

set -Eeuo pipefail

readonly DEB_URL="https://proton.me/download/PassDesktop/linux/x64/ProtonPass.deb"
readonly CHECKSUMS_URL="https://proton.me/download/PassDesktop/linux/x64/version.json"
readonly DEB_FILE="/tmp/ProtonPass.deb"
readonly CHECKSUMS_FILE="/tmp/version.json"

die() {
    printf 'Error: %s\n' "$1" >&2
    exit 1
}

command -v curl >/dev/null 2>&1 || die "curl is required."
command -v sha512sum >/dev/null 2>&1 || die "sha512sum is required."
command -v python3 >/dev/null 2>&1 || die "python3 is required."
command -v sudo >/dev/null 2>&1 || die "sudo is required."
command -v dpkg >/dev/null 2>&1 || die "dpkg is required."
command -v dpkg-deb >/dev/null 2>&1 || die "dpkg-deb is required."

installed_version="$(dpkg-query -W -f='${Version}' proton-pass 2>/dev/null || true)"
if [[ -n "$installed_version" ]]; then
    printf 'Currently installed Proton Pass version: %s\n' "$installed_version"
else
    printf 'Currently installed Proton Pass version: not installed\n'
fi

printf 'Downloading Proton Pass package to %s...\n' "$DEB_FILE"
curl --fail --location --retry 3 --silent --show-error \
    --output "$DEB_FILE" "$DEB_URL" \
    || die "could not download the Proton Pass package."
printf 'Downloaded DEB: %s bytes\n' "$(stat --format='%s' "$DEB_FILE")"
printf 'Downloaded DEB SHA-512: %s\n' "$(sha512sum "$DEB_FILE" | awk '{print $1}')"

printf 'Downloading checksum metadata to %s...\n' "$CHECKSUMS_FILE"
curl --fail --location --retry 3 --silent --show-error \
    --output "$CHECKSUMS_FILE" "$CHECKSUMS_URL" \
    || die "could not download the checksum metadata."
printf 'Downloaded JSON: %s bytes\n' "$(stat --format='%s' "$CHECKSUMS_FILE")"
printf 'Downloaded JSON SHA-512: %s\n' "$(sha512sum "$CHECKSUMS_FILE" | awk '{print $1}')"

checksum="$(python3 - "$CHECKSUMS_FILE" <<'PY'
import json
import re
import sys

try:
    with open(sys.argv[1], encoding="utf-8") as checksums_file:
        metadata = json.load(checksums_file)

    for release in metadata["Releases"]:
        if release.get("CategoryName") != "Stable":
            continue
        for package in release.get("File", []):
            identifier = package.get("Identifier", "")
            checksum = package.get("Sha512CheckSum", "")
            if ".deb" in identifier and re.fullmatch(r"[0-9a-fA-F]{128}", checksum):
                print(checksum.lower())
                raise SystemExit(0)
except (OSError, KeyError, TypeError, ValueError, json.JSONDecodeError) as error:
    print(f"invalid checksum metadata: {error}", file=sys.stderr)

raise SystemExit("no stable DEB SHA-512 checksum found")
PY
)" || die "could not read a valid DEB checksum from $CHECKSUMS_FILE."

printf 'Latest stable DEB SHA-512 from JSON: %s\n' "$checksum"
printf '%s  %s\n' "$checksum" "$DEB_FILE" \
    | sha512sum --check --status - \
    || die "checksum verification failed; the package will not be installed."
printf 'Checksum verification passed.\n'

package_name="$(dpkg-deb --field "$DEB_FILE" Package)" \
    || die "could not read the package name from $DEB_FILE."
target_version="$(dpkg-deb --field "$DEB_FILE" Version)" \
    || die "could not read the package version from $DEB_FILE."
printf 'Proton Pass version to install: %s\n' "$target_version"

printf 'Checksum verified successfully. Install or update Proton Pass now? [y/N] '
read -r answer
case "$answer" in
    [yY]|[yY][eE][sS])
        sudo dpkg -i "$DEB_FILE"
        installed_version="$(dpkg-query -W -f='${Version}' "$package_name" 2>/dev/null || true)"
        if [[ -n "$installed_version" ]]; then
            printf 'Proton Pass version installed after update: %s\n' "$installed_version"
        else
            die "the package was installed, but its installed version could not be determined."
        fi
        ;;
    *)
        printf 'Installation cancelled. The verified package remains at %s.\n' "$DEB_FILE"
        ;;
esac