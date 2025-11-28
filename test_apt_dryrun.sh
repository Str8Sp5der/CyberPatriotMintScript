#!/bin/bash
set -euo pipefail

# Dry-run tester for apt sources generation — NO FILES ARE MODIFIED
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
