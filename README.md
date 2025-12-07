# CyberPatriot Linux Mint Hardening — Enhanced Edition

A focused and safe hardening toolkit designed for the AFA CyberPatriot competition and derived Linux Mint / Ubuntu systems. This repository contains:

- CyberPatriot_Hardening.sh — the main hardening script (conservative defaults + advanced options)
- cp_verify_script.sh — a verification helper that checks the system for applied protections
- test_apt_dryrun.sh — dry-run tests for apt sources handling
- .github/workflows/ci.yml — CI checks (syntax, shellcheck, dry-run test)

Status: actively maintained — the script aims to be safe for competition VMs (avoid irreversible PAM/lockout changes by default) and provides revert helpers/backups.

---

## Quick start (safe workflow)

1. Make the script executable and inspect it locally:

```bash
chmod +x CyberPatriot_Hardening.sh
less CyberPatriot_Hardening.sh
```

2. Run in DRY-RUN first to see planned changes (recommended):

```bash
./CyberPatriot_Hardening.sh --dry-run
```

3. When comfortable, run interactively or with --auto on a VM or snapshot:

```bash
# Interactive (guided)
./CyberPatriot_Hardening.sh

# Non-interactive (auto mode) — honours conservative defaults
sudo ./CyberPatriot_Hardening.sh --auto
```

4. Verify results with the verification helper (safe, read-only checks):

```bash
chmod +x cp_verify_script.sh
sudo bash ./cp_verify_script.sh
```

---

## What this repository enforces (high level)

- Safe, idempotent changes: backups are created and changes are designed to be reversible.
- DRY-RUN support for most operations to preview actions without applying them.
- Distro-aware: special handling to remain compatible with Linux Mint and Ubuntu derivatives.
- Focus areas: password policy, SSH hardening, apt sources & unattended-upgrades, sysctl/kernel network hardening, AppArmor, auditd, malware detection integration (ClamAV), device/module blacklisting, and file permission hygiene.

---

## Tests & CI

This repository includes a GitHub Actions workflow that performs the following on push/PR:

- shell syntax checks (bash -n) for `CyberPatriot_Hardening.sh` and `test_apt_dryrun.sh`
- runs `shellcheck` on the scripts
- executes `test_apt_dryrun.sh` (safe — uses sandbox target and DRY_RUN)

To run the dry-run test locally:

```bash
bash ./test_apt_dryrun.sh
```

---

## Contributing

Contributions are welcome. Suggested best practices:

- Open issues for bug reports or feature requests.
- Provide small PRs that change one thing at a time.
- Include reproducible steps and tests when proposing code changes.

If you're adding checks or hardening logic, prefer a non-destructive default (DRY_RUN) and add a verification test in `test_apt_dryrun.sh` or new test scripts under the repo.

### Enabling local git pre-commit hooks

This repo includes a convenience pre-commit hook in `.githooks/pre-commit` (it runs `scripts/validate_script.sh` on staged `.sh` files and will call `shellcheck`/`shfmt` if available).

To enable hooks for your local clone run:

```bash
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit
```

Now staged shell scripts will be validated before commit.

---

## Safety & recommendations

- Always test on a VM or snapshot — this script modifies system configuration and services.
- Keep a backup/snapshot before running in non-dry-run mode.
- Use `--dry-run` to preview actions and the `cp_verify_script.sh` to validate results.

---

If you'd like, I can:

- Add `cp_verify_script.sh` to CI so PRs validate verification checks too.
- Add a safe non-dry-run sandbox test that validates backups and atomic writes inside `/tmp`.

Last updated: 2025-12-05
