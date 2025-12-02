Problem: When a shell script has Windows CRLF line endings, the kernel sees a trailing CR (\r) in the shebang and in other lines. Errors look like:

  /usr/bin/env: ‘bash\r’: No such file or directory
  $'\r': command not found

Quick fixes (choose one that fits your environment):

1) On Linux / WSL (recommended):

   # convert and make executable
   sed -i 's/\r$//' CyberPatriot_Hardening.sh
   chmod +x CyberPatriot_Hardening.sh

   # syntax check
   bash -n CyberPatriot_Hardening.sh

2) If you have dos2unix available:

   dos2unix CyberPatriot_Hardening.sh
   chmod +x CyberPatriot_Hardening.sh

3) From Windows PowerShell (keeps UTF-8 encoding):

   # run from repo directory in PowerShell
   (Get-Content -Raw .\CyberPatriot_Hardening.sh) -replace "`r`n", "`n" | Set-Content -Encoding utf8 .\CyberPatriot_Hardening.sh

4) Use the included helper script (Linux/WSL):

   sudo ./scripts/normalize_line_endings.sh ./CyberPatriot_Hardening.sh

Notes:
- I added a .gitattributes file to this repo to try to prevent new CRLF commits for `*.sh` files. If collaborators already committed CRLF versions, consider running:

   git add --renormalize .
   git commit -m "chore: normalize line endings"

after you've converted the files locally.

If you still see the `/usr/bin/env: use -[v]S to pass options in shebang lines` message, it likely came from an earlier (now-fixed) malformed shebang that passed options incorrectly to env. That should disappear after converting line endings and restoring the shebang to `#!/usr/bin/env bash`.
