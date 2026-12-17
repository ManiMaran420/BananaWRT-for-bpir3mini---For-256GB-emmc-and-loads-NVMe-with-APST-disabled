#!/bin/sh
# Offline unit test: real jq/hash/file handling, mock signature and sysupgrade.
# No calls to real sysupgrade, hardware devices, network or signing infrastructure.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/release"
export LOG="$tmp/upgrade.log"
export PATH="$tmp/bin:$PATH"
# Mock hardware reads only; pass all other cat calls to actual cat.
cat > "$tmp/bin/cat" <<'EOF'
#!/bin/sh
if [ "$1" = /tmp/sysinfo/board_name ]; then
    printf '%s\n' "${TEST_BOARD:-bananapi,bpi-r3-mini}"
else
    exec /bin/cat "$@"
fi
EOF
cat > "$tmp/bin/usign" <<'EOF'
#!/bin/sh
[ "${TEST_SIGNATURE:-good}" = good ]
EOF
cat > "$tmp/bin/sysupgrade" <<'EOF'
#!/bin/sh
printf '%s\n' "$1" >> "$LOG"
[ "$1" = -T ] || { echo "Unexpected real upgrade attempt" >&2; exit 99; }
[ "${TEST_COMPAT:-good}" = good ]
EOF
chmod +x "$tmp/bin/"*
key="$tmp/test.pub"; touch "$key"
name=immortalwrt-test-mediatek-filogic-bananapi_bpi-r3-mini-squashfs-sysupgrade.itb
printf '%s\n' 'not a firmware image' > "$tmp/release/$name"
sha=$(sha256sum "$tmp/release/$name"); sha=${sha%% *}
size=$(stat -c %s "$tmp/release/$name")
jq -n --arg name "$name" --arg hash "$sha" --argjson size "$size" '{files:{($name):{sha256:$hash,size:$size}}}' > "$tmp/release/firmware-info.json"
touch "$tmp/release/firmware-info.json.sig"
run() { sh "$root/scripts/update-script.sh" ota "$tmp/release" --key "$key" --dry-run; }
reject() { if run > "$tmp/result" 2>&1; then echo "Unexpected acceptance" >&2; exit 1; fi; }
run
[ "$(cat "$LOG")" = -T ]
: > "$LOG"
TEST_SIGNATURE=bad reject
[ ! -s "$LOG" ]
TEST_BOARD=wrong reject
[ ! -s "$LOG" ]
TEST_COMPAT=bad reject
[ "$(cat "$LOG")" = -T ]
: > "$LOG"
printf '%s\n' 'tampered image' > "$tmp/release/$name"
reject
[ ! -s "$LOG" ]
echo 'PASS: trusted dry-run, signature, board, compatibility and tamper gates'
