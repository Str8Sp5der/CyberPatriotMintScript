#!/usr/bin/env bash
# Normalize line endings to LF and ensure shebang is correct for Bash
# Usage: sudo ./scripts/normalize_line_endings.sh ./CyberPatriot_Hardening.sh

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <script-file>"
  exit 2
fi

file="$1"

if [[ ! -f "$file" ]]; then
  echo "File not found: $file"
  exit 2
fi

echo "Normalizing line endings for: $file"

# Ensure we have permission to write
if [[ ! -w "$file" ]]; then
  echo "Attempting to use sudo to modify $file"
  sudo bash -c "sed -i 's/\r$//' '$file'"
else
  sed -i 's/\r$//' "$file"
fi

# Ensure first line is a portable shebang
first_line=$(head -n1 "$file" || true)
if [[ "$first_line" != '#!/usr/bin/env bash' ]]; then
  echo "Fixing shebang to '#!/usr/bin/env bash'"
  # Replace first line
  if [[ ! -w "$file" ]]; then
    sudo bash -c "(echo '#!/usr/bin/env bash'; tail -n +2 '$file') > '$file.tmp' && mv '$file.tmp' '$file'"
  else
    (echo '#!/usr/bin/env bash'; tail -n +2 "$file") > "$file.tmp" && mv "$file.tmp" "$file"
  fi
fi

chmod +x "$file"
echo "Done. You can now run: $file"
