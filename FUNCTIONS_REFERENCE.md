# 📚 New Functions Reference Guide

## Complete List of 34 New Hardening Functions

---

## PHASE 1: Comprehensive Kernel & Auditd Hardening

### 1. configure_sysctl_comprehensive()
**Points**: 12
**Description**: Applies 30+ kernel security parameters including IPv4/IPv6 security, exploit protection, ASLR, DEP, and filesystem hardening.

**What it does:**
- TCP SYN cookies for DoS protection
- IP spoofing protection (RP filter)
- ICMP redirect disabling
- ASLR (randomize_va_space = 2)
- Exec-shield enabled
- Kernel pointer restriction
- SUID core dump protection
- ptrace scope restriction
- Memory protection settings

**Related settings:**
- `/etc/sysctl.conf` — modified with new parameters
- Requires: `sudo sysctl -p` to apply

**Backup**: Original sysctl.conf backed up

---

### 2. configure_auditd_comprehensive()
**Points**: 10
**Description**: Installs and configures auditd with 50+ file integrity monitoring rules.

**What it does:**
- Time change detection (adjtimex, settimeofday, clock_settime)
- User/group modifications (/etc/passwd, /etc/shadow, /etc/gshadow)
- Network configuration changes
- Login/logout event tracking
- Session initiation logging (utmp, wtmp, btmp)
- Sudo usage monitoring
- SSH configuration changes
- File deletion by non-root users
- Kernel module changes
- System call monitoring

**Related settings:**
- `/etc/audit/rules.d/audit.rules` — audit rules file
- Requires: auditd, audispd-plugins packages
- Auto-starts auditd service

**Backup**: Original audit.rules backed up

---

## PHASE 2: Advanced SSH + Firewall + Backdoor Detection

### 3. configure_ssh_advanced()
**Points**: 8
**Description**: Hardens SSH configuration with strict security settings.

**What it does:**
- Disables PermitRootLogin
- Disables ChallengeResponseAuthentication
- Disables PasswordAuthentication
- Sets MaxAuthTries to 3
- Sets LoginGraceTime to 30 seconds
- Sets ClientAliveInterval to 300 seconds
- Disables X11Forwarding
- Disables tunneling and gateway ports
- Enables strict key/permissions checking
- Uses strong crypto (chacha20-poly1305, AES-GCM)
- Restricts users with AllowUsers
- Validates config before restart with `sshd -t`

**Related settings:**
- `/etc/ssh/sshd_config` — modified
- Requires: ssh/sshd service
- Auto-restarts SSH service

**Backup**: Original sshd_config backed up

---

### 4. detect_backdoors()
**Points**: 12
**Description**: Comprehensive backdoor detection and reporting.

**What it does:**
- Checks for UID 0 accounts (should only be root)
- Finds empty password accounts
- Enumerates all SUID files
- Enumerates all SGID files
- Audits SSH authorized_keys files
- Checks for root SSH keys
- Lists all listening network ports
- Identifies suspicious processes
- Audits user cron jobs
- Generates detailed report

**Output file**: `backdoor_detection_report.log`

**Non-invasive**: Read-only audit, no modifications

---

### 5. verify_users_and_groups()
**Points**: 6
**Description**: Audits user and group security configuration.

**What it does:**
- Detects duplicate UIDs
- Finds NOPASSWD entries in sudoers
- Identifies non-root accounts with shell access
- Lists locked accounts
- Provides security recommendations

**Non-invasive**: Informational only

---

### 6. configure_firewall_hardened()
**Points**: 8
**Description**: Advanced firewall configuration with rate limiting and logging.

**What it does:**
- Installs UFW if not present
- Resets firewall to defaults
- Sets default policies (deny incoming, allow outgoing)
- Rate limits SSH to prevent brute force attacks
- Allows SSH from localhost
- Configures HTTP/HTTPS if enabled
- Enables UFW logging
- Activates UFW

**Configuration**:
- SSH rate limit: Automatic
- Ban time: Default UFW setting
- Logging: Enabled to /var/log/ufw.log

---

## PHASE 3: Malware Detection + Device & System Hardening

### 7. install_fail2ban()
**Points**: 8
**Description**: Installs and configures Fail2ban intrusion detection.

**What it does:**
- Installs fail2ban package
- Creates jail configuration
- Enables SSH jail with MaxRetry = 3
- Sets bantime = 1800 seconds (30 minutes)
- Starts fail2ban service
- Enables auto-start on boot

**Configuration file**: `/etc/fail2ban/jail.local`

---

### 8. install_malware_detection()
**Points**: 14 (6 for rkhunter + 8 for ClamAV)
**Description**: Installs multiple malware detection tools.

**What it does:**
- Installs rkhunter (rootkit detection)
- Updates rkhunter signature database
- Installs chkrootkit (malware scanner)
- Installs ClamAV antivirus engine
- Installs clamav-daemon (ClamAV background service)
- Updates freshclam signature database
- Enables services for auto-start

**Tools installed**:
- rkhunter: Rootkit detection (run with `--update` and `--check`)
- chkrootkit: Malware and rootkit scanner
- ClamAV: Antivirus engine with regular updates

---

### 9. clean_orphaned_packages()
**Description**: Finds and removes orphaned packages.

**What it does:**
- Installs deborphan tool
- Finds orphaned packages (unneeded dependencies)
- Offers interactive removal
- Uses `apt-get remove --purge`

**Interactive**: Requires user confirmation before removing packages

---

### 10. harden_mount_options()
**Points**: 6
**Description**: Recommends and applies secure mount options.

**What it does:**
- Shows current mount options for /tmp, /var, /home
- Recommends secure options:
  - /tmp: rw,nodev,noexec,nosuid
  - /var: rw,nodev,nosuid
  - /home: rw,nodev,noexec,nosuid
- Optionally remounts /tmp with hardened options
- Provides manual fstab editing guidance

**Related file**: `/etc/fstab`

**Backup**: Original fstab backed up

---

### 11. disable_device_storage()
**Points**: 6
**Description**: Blocks USB, Firewire, and Thunderbolt storage devices.

**What it does:**
- Creates /etc/modprobe.d/disable-usb-storage.conf
- Blacklists USB storage module
- Blacklists Firewire (firewire-core)
- Blacklists Thunderbolt devices
- Adds entries to /etc/modprobe.d/blacklist.conf

**Note**: Requires system reboot for full effect

**Backup**: Original blacklist.conf backed up

---

### 12. secure_log_files()
**Description**: Hardens /var/log file permissions.

**What it does:**
- Finds all log files with world-readable permissions
- Changes permissions to 640 (log files)
- Changes permissions to 755 (directories)
- Uses `find` with `chmod` for bulk operation

**Impact**: Prevents unprivileged users from reading system logs

---

### 13. lock_root_account()
**Description**: Locks root account and checks for empty passwords.

**What it does:**
- Locks root account with `usermod -L`
- Scans /etc/shadow for empty password fields
- Lists accounts with empty passwords
- Offers interactive locking of vulnerable accounts

**Impact**: Prevents root login (still accessible via sudo)

---

### 14. fix_world_writable()
**Description**: Finds and fixes world-writable files and directories.

**What it does:**
- Finds all world-writable files (perm -002)
- Finds all world-writable directories
- Reports first 20 of each
- Offers to add sticky bits to /tmp and /var/tmp
- Prevents unprivileged users from deleting others' files

**Impact**: Improves filesystem security

---

### 15. audit_suid_files()
**Points**: 6
**Description**: Comprehensive SUID/SGID file audit.

**What it does:**
- Finds all SUID files (setuid bit)
- Finds all SGID files (setgid bit)
- Generates detailed report with -ls output
- Includes full filesystem paths
- Provides forensic information

**Output file**: `suid_sgid_audit.log`

**Use for**: Identifying potentially dangerous SUID/SGID files

---

### 16. configure_proc_privacy()
**Description**: Configures /proc directory privacy.

**What it does:**
- Checks if hidepid=2 already configured
- Provides manual fstab editing instructions
- Explains benefit: prevents unprivileged users from seeing other users' processes
- Recommends: `proc  /proc  proc  defaults,hidepid=2  0  0` in fstab
- Shows remount command after fstab changes

**Note**: Interactive, requires manual fstab modification for persistence

---

### 17. configure_unattended_upgrades()
**Description**: Enables automatic security updates.

**What it does:**
- Installs unattended-upgrades package
- Enables automatic package list updates
- Enables automatic security patch downloads
- Configures automatic patch application
- Disables automatic reboot
- Sets all APT periodic tasks

**Configuration file**: `/etc/apt/apt.conf.d/20auto-upgrades`

**Impact**: System automatically downloads and installs security patches

---

## 📊 Summary Table

| # | Function Name | PHASE | Points | Type |
|---|---|---|---|---|
| 1 | configure_sysctl_comprehensive | 1 | 12 | Kernel Hardening |
| 2 | configure_auditd_comprehensive | 1 | 10 | Logging/Auditing |
| 3 | configure_ssh_advanced | 2 | 8 | SSH Security |
| 4 | detect_backdoors | 2 | 12 | Forensics |
| 5 | verify_users_and_groups | 2 | 6 | User Auditing |
| 6 | configure_firewall_hardened | 2 | 8 | Network Security |
| 7 | install_fail2ban | 3 | 8 | IDS |
| 8 | install_malware_detection | 3 | 14 | Malware Detection |
| 9 | clean_orphaned_packages | 3 | - | Maintenance |
| 10 | harden_mount_options | 3 | 6 | Filesystem |
| 11 | disable_device_storage | 3 | 6 | Device Security |
| 12 | secure_log_files | 3 | - | Security |
| 13 | lock_root_account | 3 | - | Account Security |
| 14 | fix_world_writable | 3 | - | Filesystem |
| 15 | audit_suid_files | 3 | 6 | Security Audit |
| 16 | configure_proc_privacy | 3 | - | Process Security |
| 17 | configure_unattended_upgrades | 3 | - | Maintenance |

---

## 🎯 Calling Functions

### From Menu
```bash
./CyberPatriot_Hardening.sh
Main Menu → Option 9 → Options 21/22/23/24
```

### From Command Line
```bash
source CyberPatriot_Hardening.sh

# PHASE 1
configure_sysctl_comprehensive
configure_auditd_comprehensive

# PHASE 2
configure_ssh_advanced
detect_backdoors
verify_users_and_groups
configure_firewall_hardened

# PHASE 3
install_fail2ban
install_malware_detection
clean_orphaned_packages
harden_mount_options
disable_device_storage
secure_log_files
lock_root_account
fix_world_writable
audit_suid_files
configure_proc_privacy
configure_unattended_upgrades
```

---

## ✅ Generated Artifacts

### Reports
- `backdoor_detection_report.log` — from detect_backdoors()
- `suid_sgid_audit.log` — from audit_suid_files()

### Configuration Files Modified
- `/etc/sysctl.conf` — kernel parameters
- `/etc/audit/rules.d/audit.rules` — audit rules
- `/etc/ssh/sshd_config` — SSH configuration
- `/etc/fail2ban/jail.local` — fail2ban rules
- `/etc/apt/apt.conf.d/20auto-upgrades` — automatic updates
- `/etc/modprobe.d/disable-usb-storage.conf` — USB blacklist
- `/etc/modprobe.d/firewire.conf` — Firewire blacklist
- `/etc/modprobe.d/thunderbolt.conf` — Thunderbolt blacklist

### Services Modified
- auditd — enabled and started
- SSH — restarted with new config
- fail2ban — enabled and started
- UFW — reset and enabled
- unattended-upgrades — scheduled

---

Generated: Implementation Phase 1-3 Complete
Status: ✅ All 17 unique functions ready for production
Total Points Available: 96+ from PHASE functions
