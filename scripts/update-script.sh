#!/bin/sh
# Safe R3 Mini system-image updater. Bootloader/recovery are deliberately excluded.
set -eu
umask 077
die() { printf '%s\n' "ERROR: $*" >&2; exit 1; }
usage() {
    cat <<'EOF'
Usage: bananawrt-update ota DIRECTORY [--key TRUSTED_PUBLIC_KEY] [--dry-run] [--reset]
       bananawrt-update fota HTTPS_BUILD_DIRECTORY [--key TRUSTED_PUBLIC_KEY] [--dry-run] [--reset]
The directory must contain firmware-info.json, firmware-info.json.sig and the
R3 Mini sysupgrade image. The signature must match an independently trusted usign
public key (default /etc/bananawrt/firmware.pub). No boot partitions are written.
EOF
    exit 2
}
[ "$#" -ge 2 ] || usage
mode="$1"; source="$2"; shift 2
case "$mode" in ota|fota) ;; *) usage;; esac
key=/etc/bananawrt/firmware.pub
dry=0; reset=0
while [ "$#" -gt 0 ]; do
    case "$1" in
        --key) [ "$#" -ge 2 ] || usage; key="$2"; shift ;;
        --dry-run) dry=1 ;;
        --reset) reset=1 ;;
        *) usage ;;
    esac
    shift
done
for tool in jq usign sha256sum stat sysupgrade; do
    command -v "$tool" >/dev/null 2>&1 || die "$tool is required"
done
[ -f "$key" ] && [ ! -L "$key" ] || die "Provision an independent trusted release key first"
[ "$mode" != fota ] || command -v curl >/dev/null 2>&1 || die "curl is required for FOTA"
case "$mode" in
    ota) [ -d "$source" ] || die "Local release directory is missing" ;;
    fota) case "$source" in https://*) ;; *) die "FOTA requires HTTPS";; esac
          case "$source" in *'?'*|*'#'*|*'@'*|*[[:space:]]*) die "Invalid release URL";; esac ;;
esac
stage=$(mktemp -d /tmp/bananawrt-update.XXXXXX) || die "Unable to create staging directory"
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM
fetch() {
    name="$1"; maximum="$2"
    if [ "$mode" = ota ]; then
        [ -f "$source/$name" ] && [ ! -L "$source/$name" ] || die "Missing or unsafe local file: $name"
        [ "$(stat -c %s "$source/$name")" -le "$maximum" ] || die "File too large: $name"
        cp -- "$source/$name" "$stage/$name"
    else
        curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
            --connect-timeout 15 --max-time 1800 --max-filesize "$maximum" \
            --output "$stage/$name" "${source%/}/$name" || die "Download failed: $name"
    fi
    [ "$(stat -c %s "$stage/$name")" -le "$maximum" ] || die "File too large: $name"
}
fetch firmware-info.json 1048576
fetch firmware-info.json.sig 65536
usign -V -p "$key" -m "$stage/firmware-info.json" -x "$stage/firmware-info.json.sig" || die "Untrusted release manifest"
manifest="$stage/firmware-info.json"
# Match exactly one board-specific image; prohibit paths and shell metacharacters.
image=$(jq -er '
  .files | objects | keys | map(select(test("^[A-Za-z0-9][A-Za-z0-9._-]*bananapi_bpi-r3-mini[^/]*-squashfs-sysupgrade\\.itb$"))) |
  if length == 1 then .[0] else error("Expected exactly one R3 Mini system image") end
' "$manifest") || die "Missing or ambiguous R3 Mini sysupgrade image"
case "$image" in *[!A-Za-z0-9._-]*|.*) die "Unsafe filename";; esac
hash=$(jq -er --arg image "$image" '.files[$image].sha256 | strings | select(test("^[a-f0-9]{64}$"))' "$manifest") || die "Invalid signed SHA-256"
size=$(jq -er --arg image "$image" '.files[$image].size | numbers | select(. == floor and . > 0 and . <= 536870912)' "$manifest") || die "Invalid signed image size"
fetch "$image" "$size"
[ "$(stat -c %s "$stage/$image")" = "$size" ] || die "Image size mismatch"
actual=$(sha256sum "$stage/$image"); actual=${actual%% *}
[ "$actual" = "$hash" ] || die "Image hash mismatch"
[ "$(cat /tmp/sysinfo/board_name 2>/dev/null || true)" = "bananapi,bpi-r3-mini" ] || die "Unsupported board (expected BPI-R3 Mini)"
sysupgrade -T "$stage/$image" || die "Compatibility test failed; nothing was flashed"
printf '%s\n' "Verified $image (signature, size, hash and sysupgrade compatibility)."
[ "$dry" -eq 0 ] || { printf '%s\n' "Dry-run: no partitions changed."; exit 0; }
[ "$(id -u)" -eq 0 ] || die "System upgrade requires root"
# Explicit consent; never change compat_version or force an upgrade.
printf '%s' "Type UPGRADE to install the verified system image: "
read -r answer || die "Upgrade cancelled"
[ "$answer" = UPGRADE ] || die "Upgrade cancelled"
if [ "$reset" -eq 1 ]; then
    sysupgrade -n "$stage/$image"
else
    sysupgrade "$stage/$image"
fi
