#!/usr/bin/env bash
# Local validator for shell scripts in this repo
# Usage: ./scripts/validate_script.sh [file1.sh file2.sh ...]
# If no arguments are given, it will validate all tracked '*.sh' files.

set -euo pipefail

FILES=()
if [[ $# -gt 0 ]]; then
  FILES=("$@")
else
  # Find tracked shell scripts
  mapfile -t FILES < <(git ls-files -- '*.sh' || true)
fi

if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "No shell scripts to validate."
  exit 0
fi

RET=0
for f in "${FILES[@]}"; do
  # Skip backups or reverts
  case "$f" in
    backups/*|reverts/*) echo "Skipping $f"; continue ;;
  esac

  echo "\n=== Validating $f ==="

  # Check file exists
  if [[ ! -f "$f" ]]; then
    echo "WARN: $f not found (skipping)"
    continue
  fi

  # Ensure LF line endings
  if grep -q $'\r' "$f"; then
    echo "ERROR: Found CRLF line endings in $f. Convert to LF (dos2unix)"
    RET=1
  else
    echo "LF check: OK"
  fi

  # Bash syntax check
  if bash -n "$f" 2>/dev/null; then
    echo "Syntax check: OK"
  else
    echo "ERROR: syntax check failed for $f"
    bash -n "$f" || true
    RET=1
  fi

  # Shellcheck if installed
  if command -v shellcheck >/dev/null 2>&1; then
    echo "Running shellcheck on $f"
    shellcheck -x "$f" || RET=$?
  else
    echo "shellcheck not installed; skipping shellcheck"
  fi

  # Optional shfmt check
  if command -v shfmt >/dev/null 2>&1; then
    echo "Checking formatting with shfmt (diff-only)"
    if ! shfmt -d "$f" >/dev/null 2>&1; then
      echo "shfmt suggests changes for $f"
      shfmt -d "$f" || true
      RET=1
    else
      echo "shfmt check: OK"
    fi
  else
    echo "shfmt not installed; skipping style check"
  fi
done

exit $RET
