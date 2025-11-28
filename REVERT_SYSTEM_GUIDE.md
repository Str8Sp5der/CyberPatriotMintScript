# 🔄 REVERT SYSTEM DOCUMENTATION

## Overview

The CyberPatriot Hardening script includes a **comprehensive revert system** with special emphasis on **PAM (Pluggable Authentication Modules) safety and integrity**.

---

## 🛡️ PAM Safety Features

### Backup Strategy

**Before PAM Changes Are Made:**
1. `backup_pam_files()` creates timestamped backups of:
   - `/etc/pam.d/common-auth`
   - `/etc/pam.d/common-password`
   - `/etc/pam.d/common-account`
   - `/etc/pam.d/common-session`
   - `/etc/pam.d/sshd`
   - `/etc/pam.d/login`

2. Each backup is named: `<filename>_<timestamp>`
   - Stored in `./backups/` directory
   - Can be restored individually or as a set

**Safe Replacement Process:**
- `safe_replace_pam_file()` validates files before replacement
- Ensures essential modules remain present:
  - `pam_unix.so` (core authentication)
  - `pam_pwquality.so` or `pam_cracklib.so` (password quality)
- Performs rollback if validation fails
- Prevents lockout scenarios

---

## 📋 Revert Menu Options

### Revert Menu Structure (12 Options)

```
Main Menu → Option 12: Revert Hardening Tasks
├── 1. Revert Password Policies (includes PAM)
├── 2. Revert Network Security Settings
├── 3. Revert File Permissions
├── 4. Revert Service Changes
├── 5. Revert SSH Configuration
├── 6. Revert Firewall Settings
├── 7. Revert AppArmor Settings
├── 8. Revert Auditd Configuration
├── 9. Verify PAM Integrity
├── 10. Revert All Changes
└── 11. Back to Main Menu
```

---

## 🔧 Detailed Revert Functions

### 1. `revert_password_policies()`
**Reverts:** PAM files + login.defs password settings

**Files Reverted:**
- `/etc/login.defs` (password age, length, complexity)
- `/etc/pam.d/common-password` (password quality)
- `/etc/pam.d/common-auth` (authentication method)

**Process:**
1. Finds newest backup for each file
2. Creates timestamp of current (modified) version
3. Restores from backup with permissions fixed
4. Verifies sudo still works
5. Displays summary with counts

**Output:**
```
=== Password Policy Revert Summary ===
Successfully reverted: X files
Failed reversions: Y
```

### 2. `verify_pam_integrity()` - NEW
**Purpose:** Check PAM files aren't corrupted or missing critical modules

**Checks:**
- ✓ `common-auth` contains `pam_unix.so`
- ✓ `common-password` has `pam_unix.so` or `pam_cracklib.so`
- ✓ `common-session` contains `pam_unix.so`
- ✓ Tests sudo access (critical functionality test)

**Exit Codes:**
- `0` = All checks passed ✅
- `1` = Issues found ❌
- Returns specific warnings for each issue

**Usage:** 
Run after any PAM changes to verify system is still usable

### 3. `revert_all_changes()` - ENHANCED
**Purpose:** Comprehensive revert of ALL hardening changes

**New Features:**
- ✅ Requires explicit confirmation (`REVERT_ALL` string)
- ✅ Creates timestamped revert log
- ✅ Multi-step process with visual progress
- ✅ Final PAM verification
- ✅ Recovery instructions if lockout occurs
- ✅ Detailed logging to file

**Process (8 Steps):**
```
[1/8] Reverting Password Policies (PAM + login.defs)
[2/8] Reverting SSH Configuration
[3/8] Reverting Network Security Settings
[4/8] Reverting Firewall Settings
[5/8] Reverting File Permissions
[6/8] Reverting AppArmor Settings
[7/8] Reverting Auditd Configuration
[8/8] Reverting Service Changes
```

**Final Verification:**
- Checks PAM integrity
- Displays recovery instructions
- Saves detailed log for troubleshooting

---

## 🔄 PAM-Specific Revert Workflow

### `revert_pam_changes()` - Enhanced

**Enhanced Features:**
1. **Explicit PAM File List**
   - Only reverts known PAM files
   - Skips files that don't exist on system
   - Prevents errors on minimal systems

2. **Per-File Status Reporting**
   ```
   Restoring: common-auth
   Restoring: common-password
   Saved current (modified) version to: backups/common-auth_modified_1234567890
   Restored common-auth from: common-auth_1234567000
   ```

3. **Summary Output**
   ```
   === PAM Revert Summary ===
   Successfully reverted: 3 files
   Failed reversions: 0
   ```

4. **Smart Warnings**
   - If no backups found: warns instead of failing
   - If partial restore: returns exit code 2 (partial success)
   - Suggests console access if SSH might be unavailable

---

## 🆘 Emergency Recovery

### If You Lose SSH Access After PAM Changes

**Option 1: Physical Console**
```bash
# Boot into recovery mode
# Mount /root or / filesystem
# Manually restore PAM files:
sudo cp /backups/common-auth_<timestamp> /etc/pam.d/common-auth
sudo cp /backups/common-password_<timestamp> /etc/pam.d/common-password
sudo chmod 644 /etc/pam.d/common-*
sudo reboot
```

**Option 2: GRUB Recovery Menu**
1. Reboot system
2. Hold SHIFT during boot to access GRUB menu
3. Select recovery mode
4. Mount filesystem read-write
5. Navigate to backups and restore manually

---

## 📊 Revert Log Format

Revert logs are saved as: `./backups/revert_log_<timestamp>.txt`

**Contents:**
```
CyberPatriot Hardening - Revert Log
Started: Wed Nov 13 12:34:56 UTC 2024
========================================

[Output from each revert step]

========================================
Completed: Wed Nov 13 12:45:30 UTC 2024
```

---

## ✅ Backup File Organization

```
./backups/
├── common-auth_1700000000              # PAM backup
├── common-password_1700000100          # PAM backup
├── login.defs_1700000200               # System config backup
├── sshd_config_1700000300              # SSH config backup
├── sysctl.conf_1700000400              # Kernel params backup
├── revert_log_1700000500.txt           # Revert execution log
└── ...
```

**Naming Convention:**
- `<filename>_<unix_timestamp>`
- Easy to identify and sort chronologically
- Multiple backups kept for safety

---

## 🎯 Best Practices

### Before Making Major PAM Changes

```bash
# 1. Verify current system state
sudo ./preflight_check.sh

# 2. Check PAM integrity
# (From Revert Menu → Option 9)

# 3. Verify sudo works
sudo -v

# 4. Have console access or recovery plan ready
```

### After Making PAM Changes

```bash
# 1. Test authentication still works
# - Login as different user
# - Test sudo

# 2. Verify PAM integrity
# (From Revert Menu → Option 9)

# 3. If issues: immediate revert
# (From Revert Menu → Option 1 or 10)
```

### During Competitions

```bash
# Keep backups accessible
ls -la ./backups/ | grep common-

# Monitor for lockout issues
who  # Check who's logged in

# Have recovery steps documented
cat << 'EOF' > recovery.txt
If locked out:
1. Boot recovery mode
2. Mount filesystem
3. Restore: cp backups/common-auth_* /etc/pam.d/common-auth
EOF
```

---

## 🚨 Safety Guarantees

### What's Protected

✅ **PAM Authentication**
- Safe replace validation before committing
- Automatic rollback on invalid files
- Per-file verification before restore

✅ **System Accessibility**
- Checks if sudo still works after changes
- Warns about recovery procedures
- Provides detailed recovery instructions

✅ **Audit Trail**
- All backups timestamped
- Revert operations logged
- Backup verification on creation

### What's NOT Protected

❌ Data loss (use system-level backups)  
❌ Kernel panic (system-level recovery needed)  
❌ Network disconnection during SSH change (requires console)  

---

## 📞 Troubleshooting

### Q: "Failed to restore PAM file" error

**A:** Check backup exists:
```bash
ls -la ./backups/common-*
```

If missing, revert may not be possible - try recovery mode.

### Q: SSH access lost after PAM change

**A:** This is expected. Options:
1. Use physical console to restore
2. Boot recovery mode to restore manually
3. Access via different method (console port, IPMI, etc.)

### Q: Sudo requires password after revert

**A:** Normal - authentication system was reset. Reset with:
```bash
sudo -k   # Clear sudo cache
sudo whoami  # Re-authenticate
```

### Q: "PAM integrity check found issues"

**A:** Don't ignore this! The system may be partially locked:
1. Verify you can still login as regular user
2. Test sudo works
3. If issues: revert immediately

---

## 📈 Revert Effectiveness

### Success Criteria

✅ Users can still login  
✅ sudo works  
✅ SSH authentication works  
✅ New password policies removed  
✅ Original settings restored  

### Verification Commands

```bash
# Test local login works
# Test sudo
sudo whoami

# Test SSH (from another machine)
ssh user@system

# Check PAM settings restored
sudo grep "^password" /etc/pam.d/common-password

# Check password settings
sudo grep "PASS_" /etc/login.defs
```

---

## 🎓 Key Takeaways

1. **PAM is critical** - improper changes can lock out users
2. **Backups are essential** - always created before changes
3. **Verification is built-in** - system checks before committing
4. **Recovery is documented** - step-by-step instructions provided
5. **Revert is comprehensive** - full rollback in one command if needed

**Remember:** A system that can be reverted quickly is a system that's safe to harden! 🛡️

---

*Last Updated: November 13, 2025*
*CyberPatriot Hardening Script v3.3+*
