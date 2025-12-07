# Contributing to CyberPatriotMintScript

Thank you for wanting to contribute! This repository contains the CyberPatriot Linux Mint hardening script `CyberPatriot_Hardening.sh`. We require careful changes because the script controls system hardening and is used in competition scenarios.

Please follow these rules before submitting changes:

- Run local validation: ./scripts/validate_script.sh [files]
  - Ensures LF line endings, checks bash syntax (bash -n), runs shellcheck, and optionally checks shfmt formatting.
- Make sure CI passes: this repo includes a GitHub Actions workflow (on push & PR) that runs syntax checks, shellcheck, and CRLF detection.
- Preserve interactive menus and modes: edits must not break menu-driven flows, mint-mode, auto-mode, or `main_enhanced` entry points.
- Do not remove guards that ensure safe operation (dry-run support, safe PAM replacement, backup creation, revert functions).
- Avoid forcing system changes unconditionally — prefer idempotent and safe operations guarded by validation.

If you're changing hardening behavior (e.g., adding new sysctl parameters or altering SSH/PAM rules) provide:

- Rationale (security benefit and side-effects)
- A small test plan showing how the change is verified (this is helpful for reviewers)

If you add new scripts, add them to `scripts/validate_script.sh` tests or extend CI to validate them.

Thanks — idea and care make these changes safe for competition environments.
