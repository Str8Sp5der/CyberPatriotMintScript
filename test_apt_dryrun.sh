#!/bin/bash
set -euo pipefail

# Dry-run tester for apt sources generation â€” NO FILES ARE MODIFIED
cd "$(dirname "${BASH_SOURCE[0]}")"

# Source main script (avoid printing its output)
# shellcheck disable=SC1091
. ./CyberPatriot_Hardening.sh

os_info=$(detect_os_and_codename)
IFS='|' read -r distro codename orig_id mint_codename <<< "$os_info"

echo "Detected: $distro $codename (orig: $orig_id) mint_codename: $mint_codename"

echo
echo "Generated candidate sources (dry-run):"
mapfile -t lines < <(generate_apt_sources_lines "$distro" "$codename" "$orig_id" "$mint_codename")
for l in "${lines[@]}"; do
    echo "$l"
done

echo
echo "Check if any candidate lines already declared in /etc/apt (scan):"
for l in "${lines[@]}"; do
    if grep -R --fixed-strings -- "$l" /etc/apt 2>/dev/null >/dev/null; then
        echo "EXISTS: $l"
    else
        echo "MISSING: $l"
    fi
done

echo
echo "Dry-run complete. No changes were made."

echo
echo "Testing write_apt_sources_for_distro in DRY RUN mode (no files modified):"
# Use a temporary directory to avoid touching system files
tmpd=$(mktemp -d)
export CYBERPATRIOT_APT_TARGET="$tmpd/cyberpatriot-sources.list"
echo "Using sandbox target: $CYBERPATRIOT_APT_TARGET"

# Ensure fresh start
rm -f "$CYBERPATRIOT_APT_TARGET" || true

DRY_RUN_MODE="y"
if write_apt_sources_for_distro "$distro" "$codename" "$orig_id" "$mint_codename"; then
    if [[ -f "$CYBERPATRIOT_APT_TARGET" ]]; then
        echo "ERROR: dry-run unexpectedly created $CYBERPATRIOT_APT_TARGET"
        exit 2
    else
        echo "PASS: write_apt_sources_for_distro did not modify $CYBERPATRIOT_APT_TARGET in dry-run"
    fi
else
    echo "WARN: write_apt_sources_for_distro returned non-zero under dry-run"
fi

# If target already exists, dry-run should leave it unchanged
echo "# existing-file" > "$CYBERPATRIOT_APT_TARGET"
orig_content=$(cat "$CYBERPATRIOT_APT_TARGET")
DRY_RUN_MODE="y"
write_apt_sources_for_distro "$distro" "$codename" "$orig_id" "$mint_codename"
after_content=$(cat "$CYBERPATRIOT_APT_TARGET")
if [[ "$orig_content" == "$after_content" ]]; then
    echo "PASS: existing target file unchanged in dry-run"
else
    echo "ERROR: existing target modified during dry-run"
    exit 2
fi

rm -rf "$tmpd"
