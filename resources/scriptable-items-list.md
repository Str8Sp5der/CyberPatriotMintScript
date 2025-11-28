# 🤖 SCRIPTABLE CYBERPATRIOT SECURITY TASKS

## ⚠️ CRITICAL NOTE
**Many tasks REQUIRE manual review of the README. DO NOT blindly script everything!**
This list shows what CAN be scripted, not what SHOULD be automated without review.

---

## ✅ SAFE TO AUTOMATE (High Confidence)

### System Updates
```bash
apt-get update
apt-get upgrade -y
apt-get dist-upgrade -y  # CAREFUL - can break things
apt-get autoremove -y
apt-get autoclean -y
```

### Password Policy Configuration
```bash
# Install pwquality package (pwquality is recommended)
apt-get update
apt-get install -y libpam-pwquality

# Configure general password policy (login.defs)
# - PASS_MIN_LEN: minimum characters
# - PASS_MAX_DAYS / PASS_MIN_DAYS / PASS_WARN_AGE: aging/warning
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 90/' /etc/login.defs
sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS 7/' /etc/login.defs
sed -i 's/^PASS_WARN_AGE.*/PASS_WARN_AGE 14/' /etc/login.defs
grep -q "^PASS_MIN_LEN" /etc/login.defs || echo "PASS_MIN_LEN 12" >> /etc/login.defs
sed -i 's/^PASS_MIN_LEN.*/PASS_MIN_LEN 12/' /etc/login.defs

# Configure pwquality (recommended location: /etc/security/pwquality.conf)
# Example settings: adjust as needed for the competition
cat > /etc/security/pwquality.conf <<'EOF'
# Minimum acceptable size for the new password
minlen = 12
# Require at least one digit, one upper, one lower, one other
ucredit = -1
lcredit = -1
dcredit = -1
ocredit = -1
# Number of characters in the new password that must not be present in the old
difok = 3
# Max repeated characters
maxrepeat = 2
EOF

# Note: The script avoids editing PAM files by default. If you need to ensure
# the system's PAM config references pam_pwquality, check it manually:
grep -q "pam_pwquality.so" /etc/pam.d/common-password && echo "pwquality is referenced in PAM" || echo "pwquality NOT found in /etc/pam.d/common-password — add it manually if desired"

# Optional (advanced): if you intentionally want to add the pam_pwquality line
# to PAM, do so manually after review. Automatic PAM edits can cause lockouts.
```

### Lock Root Account
```bash
passwd -l root
usermod -s /usr/sbin/nologin root  # CAREFUL - may cause issues
```

### Firewall Configuration
```bash
apt-get install ufw -y
ufw default deny incoming
ufw default allow outgoing
ufw default deny forward
ufw enable
systemctl enable ufw
```

### Disable Guest Account (Lightdm)
```bash
# Create or modify lightdm config
mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-no-guest.conf << EOF
[SeatDefaults]
allow-guest=false
greeter-hide-users=true
greeter-show-manual-login=true
autologin-user=none
EOF

# For GDM3
if [ -f /etc/gdm3/greeter.dconf-defaults ]; then
    sed -i 's/^# disable-user-list=true/disable-user-list=true/' /etc/gdm3/greeter.dconf-defaults
fi
```

### SSH Hardening
```bash
# Backup original
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

# Modify settings
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/^#*PermitEmptyPasswords.*/PermitEmptyPasswords no/' /etc/ssh/sshd_config
sed -i 's/^#*X11Forwarding.*/X11Forwarding no/' /etc/ssh/sshd_config
sed -i 's/^#*MaxAuthTries.*/MaxAuthTries 3/' /etc/ssh/sshd_config
sed -i 's/^#*ClientAliveInterval.*/ClientAliveInterval 300/' /etc/ssh/sshd_config
sed -i 's/^#*ClientAliveCountMax.*/ClientAliveCountMax 0/' /etc/ssh/sshd_config
sed -i 's/^#*Protocol.*/Protocol 2/' /etc/ssh/sshd_config
sed -i 's/^#*LoginGraceTime.*/LoginGraceTime 60/' /etc/ssh/sshd_config
sed -i 's/^#*IgnoreRhosts.*/IgnoreRhosts yes/' /etc/ssh/sshd_config
sed -i 's/^#*HostbasedAuthentication.*/HostbasedAuthentication no/' /etc/ssh/sshd_config

# Add if not exists
grep -q "^UsePAM" /etc/ssh/sshd_config || echo "UsePAM yes" >> /etc/ssh/sshd_config

# Test config
sshd -t

# Restart if test passes
if [ $? -eq 0 ]; then
    systemctl restart sshd
fi
```

### Kernel Hardening (sysctl.conf)
```bash
# Backup original
cp /etc/sysctl.conf /etc/sysctl.conf.bak

# Add hardening parameters
cat >> /etc/sysctl.conf << 'EOF'

# CyberPatriot Hardening
fs.suid_dumpable = 0
kernel.randomize_va_space = 2
kernel.dmesg_restrict = 1
kernel.kptr_restrict = 2

# Network security
net.ipv4.ip_forward = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 5
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1

# IPv6 disable (if not needed)
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1
EOF

# Apply changes
sysctl -p
sysctl --system
```

### File Permissions (Critical System Files)
```bash
chmod 644 /etc/passwd
chown root:root /etc/passwd

chmod 640 /etc/shadow
chown root:shadow /etc/shadow

chmod 644 /etc/group
chown root:root /etc/group

chmod 640 /etc/gshadow
chown root:shadow /etc/gshadow

chmod 440 /etc/sudoers
chown root:root /etc/sudoers

chmod 600 /etc/ssh/sshd_config
chown root:root /etc/ssh/sshd_config

chmod 600 /boot/grub/grub.cfg 2>/dev/null
chown root:root /boot/grub/grub.cfg 2>/dev/null

chmod 600 /etc/crontab
chmod 700 /etc/cron.d
chmod 700 /etc/cron.daily
chmod 700 /etc/cron.hourly
chmod 700 /etc/cron.monthly
chmod 700 /etc/cron.weekly
```

### Disable Core Dumps
```bash
echo "* hard core 0" >> /etc/security/limits.conf
```

### Set Secure Umask
```bash
# Add to /etc/profile
grep -q "umask 027" /etc/profile || echo "umask 027" >> /etc/profile

# Add to /etc/bash.bashrc
grep -q "umask 027" /etc/bash.bashrc || echo "umask 027" >> /etc/bash.bashrc
```

### Session Timeout
```bash
echo 'export TMOUT=900' >> /etc/profile
echo 'readonly TMOUT' >> /etc/profile
```

### Disable USB Storage
```bash
echo "blacklist usb-storage" >> /etc/modprobe.d/blacklist.conf
echo "install usb-storage /bin/true" >> /etc/modprobe.d/disable-usb-storage.conf
```

### Disable Firewire/Thunderbolt
```bash
echo "blacklist firewire-core" >> /etc/modprobe.d/firewire.conf
echo "blacklist thunderbolt" >> /etc/modprobe.d/thunderbolt.conf
```

### Disable IPv6
```bash
echo 'blacklist ipv6' >> /etc/modprobe.d/blacklist
echo "net.ipv6.conf.all.disable_ipv6=1" > /etc/sysctl.d/disableipv6.conf
```

### Configure Automatic Updates
```bash
apt-get install unattended-upgrades apt-listchanges -y
dpkg-reconfigure -plow unattended-upgrades
```

### Install Security Tools
```bash
apt-get install clamav clamav-daemon clamtk -y
apt-get install rkhunter chkrootkit -y
apt-get install auditd audispd-plugins -y
apt-get install fail2ban -y
apt-get install debsums -y
apt-get install aide -y
```

### Update ClamAV
```bash
systemctl stop clamav-freshclam
freshclam
systemctl start clamav-freshclam
```

### Enable Auditd
```bash
systemctl enable auditd
systemctl start auditd
auditctl -e 1
```

### Configure Login Banners
```bash
cat > /etc/issue << 'EOF'
AUTHORIZED ACCESS ONLY
Unauthorized access is prohibited and will be prosecuted.
All activities are monitored and logged.
EOF

cat > /etc/issue.net << 'EOF'
AUTHORIZED ACCESS ONLY
Unauthorized access is prohibited and will be prosecuted.
All activities are monitored and logged.
EOF

cat > /etc/motd << 'EOF'
AUTHORIZED ACCESS ONLY
All activities are monitored and logged.
EOF
```

### AppArmor Enable
```bash
apt-get install apparmor apparmor-profiles apparmor-utils apparmor-profiles-extra -y
systemctl enable apparmor
systemctl start apparmor
```

### Clear rc.local
```bash
# Only if it contains suspicious content
echo "exit 0" > /etc/rc.local
chmod 755 /etc/rc.local
```

---

## ⚠️ REQUIRES README VERIFICATION (Conditional)

### Remove Unauthorized Users
**MUST check README for authorized users list first!**
```bash
# Example - DO NOT run blindly
# userdel -r unauthorized_user
```

### Remove Admin Rights
**MUST check README for authorized admins first!**
```bash
# Example - verify first
# deluser username sudo
# deluser username adm
```

### Add Users to Groups
**MUST check README for required group memberships!**
```bash
# Example - based on README
# gpasswd -a username groupname
```

### Change User Passwords
**MUST be done manually or with known secure password**
```bash
# Cannot fully automate password entry
# echo "username:NewP@ssw0rd" | chpasswd
```

### Disable Unnecessary Services
**MUST check README for required services!**
```bash
# Examples - VERIFY FIRST
# systemctl disable --now avahi-daemon
# systemctl disable --now bluetooth
# systemctl disable --now cups

# DANGEROUS - Only if NOT required:
# systemctl disable --now nginx
# systemctl disable --now apache2
# systemctl disable --now vsftpd
# systemctl disable --now mysql
```

### Remove Prohibited Software
**MUST check README - some tools may be required!**
```bash
# Games (usually safe)
apt-get remove --purge *games* aisleriot mahjongg -y

# Hacking tools - CHECK README FIRST
# apt-get remove --purge nmap zenmap wireshark john hydra ophcrack -y

# P2P software (usually prohibited)
apt-get remove --purge transmission* deluge* vuze bittorrent* -y

# Remote access (check README)
# apt-get remove --purge tightvncserver x11vnc teamviewer xrdp -y

# Dangerous services (verify first)
# apt-get remove --purge telnetd rsh-server tftpd -y
```

### Allow Firewall Ports
**MUST check README for required services!**
```bash
# Only if services are required:
# ufw allow 22/tcp    # SSH
# ufw allow 80/tcp    # HTTP
# ufw allow 443/tcp   # HTTPS
# ufw allow 3306/tcp  # MySQL
```

---

## ❌ CANNOT BE FULLY AUTOMATED (Manual Required)

### Forensics Questions
- Must be answered manually by reading and investigating
- Each answer is unique per image
- Requires human analysis

### Finding Unauthorized Users
- Must compare against README authorized users list
- Cannot know which users are unauthorized without README

### Finding Prohibited Media Files
- Must check README for what files are work-related
- Location and filenames vary per image
- Requires manual review before deletion

### Backdoor Detection
- Requires analysis of suspicious processes/ports
- Must investigate each finding
- Context-dependent (is nc legitimate or malicious?)

### Cron Job Review
- Must manually review each cron job
- Determine if legitimate or malicious
- Cannot automate without context

### SUID/SGID File Review
- Must compare against list of legitimate SUID files
- Each suspicious file needs investigation
- Cannot blindly remove without analysis

### Service Configuration (Apache/MySQL/PHP)
- Only configure if service is required (check README)
- Configuration varies based on use case
- May break functionality if done wrong

### Package Removal Decisions
- Must verify package is not required
- Some packages may be needed for business operations
- README specifies required software

### Adding Missing Users
- Must know which users are missing (from README)
- Cannot determine without README

### User Group Assignments
- Specific to README requirements
- Varies per scenario

### Password Changes
- Cannot securely automate password entry
- Must be done interactively or with predetermined password

---

## 🔍 CAN AUTOMATE DETECTION, MANUAL REMOVAL

### Find Suspicious Network Connections
```bash
# Detect
netstat -tulpn | grep LISTEN
ss -tulpn
lsof -i -n -P

# Must manually review and kill suspicious processes
```

### Find SUID Files
```bash
# Detect
find / -type f -perm -4000 2>/dev/null

# Must manually review and remove SUID bit from suspicious files
```

### Find World-Writable Files
```bash
# Detect
find / -xdev -type f -perm -002 2>/dev/null

# Must manually review and fix permissions
```

### Find Media Files
```bash
# Detect
find /home -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.avi" \) 2>/dev/null

# Must review before deleting (may be work-related)
```

### Find Large Files
```bash
# Detect
find / -type f -size +100M 2>/dev/null

# Must review to determine if suspicious
```

### Check for UID 0 Users
```bash
# Detect
awk -F: '($3 == "0") {print}' /etc/passwd

# Should only be root - remove others manually after verification
```

### Find Empty Passwords
```bash
# Detect
awk -F: '($2 == "") {print $1}' /etc/shadow

# Set passwords manually
```

### Scan with ClamAV
```bash
# Automate scan
clamscan -r -i /home > ~/clamscan_results.txt

# Must manually review and remove infected files
```

### Scan with RKHunter
```bash
# Automate scan
rkhunter --update
rkhunter --check --skip-keypress > ~/rkhunter_results.txt

# Must manually review warnings
```

---

## 📊 AUTOMATION STRATEGY

### What to Script (Safe Zone)
1. ✅ System updates
2. ✅ Password policy configuration (PAM/login.defs)
3. ✅ Lock root account
4. ✅ Firewall installation and basic setup
5. ✅ SSH hardening (basic settings)
6. ✅ Kernel hardening (sysctl)
7. ✅ File permission fixes (system files)
8. ✅ Disable guest account
9. ✅ Security tool installation
10. ✅ Disable dangerous modules (USB/Firewire)
11. ✅ Audit configuration
12. ✅ Login banners
13. ✅ Session timeouts
14. ✅ Core dump disable

### What to Semi-Automate (Detection Scripts)
1. 🔍 Find unauthorized users (compare with README manually)
2. 🔍 Find SUID files (review list manually)
3. 🔍 Find media files (verify before delete)
4. 🔍 Find listening ports (investigate manually)
5. 🔍 Find large files (review manually)
6. 🔍 Malware scans (review results)
7. 🔍 Package audits (determine what to remove)
8. 🔍 Cron job listing (review each)

### What NOT to Script (Manual Only)
1. ❌ Forensics question answers
2. ❌ User deletion (without README verification)
3. ❌ Password changes (interactive required)
4. ❌ Service removal (without README check)
5. ❌ Firewall port allowances (without README)
6. ❌ Backdoor removal (context needed)
7. ❌ Critical service configuration
8. ❌ File deletion (without verification)

---

## 🎯 RECOMMENDED AUTOMATION APPROACH

### Phase 1: Safe Automation (Run Immediately)
```bash
# Script these together safely:
- System updates
- Password policies
- Lock root
- Install firewall (don't configure ports yet)
- SSH hardening (basic)
- Kernel hardening
- File permissions
- Security tools installation
- Disable USB/Firewire
- AppArmor enable
```

### Phase 2: Detection Scripts (Review Results)
```bash
# Generate reports for manual review:
- List all users > users.txt
- Find SUID files > suid_files.txt
- Find media files > media_files.txt
- List listening ports > listening_ports.txt
- List installed packages > packages.txt
- Run malware scans > scan_results.txt
```

### Phase 3: Manual Review + Execute
```bash
# After reading README:
- Remove unauthorized users (from Phase 2 list)
- Remove prohibited software (from Phase 2 list)
- Delete prohibited files (from Phase 2 list)
- Configure firewall ports (based on README)
- Change passwords manually
- Answer forensics questions
```

---

## ⚡ SAMPLE SAFE AUTOMATION SCRIPT STRUCTURE

```bash
#!/bin/bash

# Phase 1: Safe automations
echo "Running safe hardening tasks..."

# Updates
apt-get update && apt-get upgrade -y

# Password policies
# (insert commands from above)

# Lock root
passwd -l root

# Firewall
apt-get install ufw -y
ufw default deny incoming
ufw default allow outgoing
ufw enable

# SSH hardening
# (insert commands from above)

# Kernel hardening
# (insert sysctl commands from above)

# File permissions
# (insert chmod/chown commands from above)

# Phase 2: Generate detection reports
echo "Generating detection reports..."

echo "=== Users with UID >= 1000 ===" > audit_report.txt
awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3}' /etc/passwd >> audit_report.txt

echo "=== SUID Files ===" >> audit_report.txt
find / -type f -perm -4000 2>/dev/null >> audit_report.txt

echo "=== Media Files ===" >> audit_report.txt
find /home -type f \( -name "*.mp3" -o -name "*.mp4" \) 2>/dev/null >> audit_report.txt

echo "=== Listening Ports ===" >> audit_report.txt
ss -tulpn >> audit_report.txt

echo "Automation complete. Review audit_report.txt and README before Phase 3."
```

---

## 🚨 CRITICAL WARNINGS

1. **NEVER run a script blindly without reading README first**
2. **Removing required services = PENALTIES**
3. **Removing required software = PENALTIES**
4. **Removing authorized users = PENALTIES**
5. **Test scripts on practice images first**
6. **Keep backup of original configs**
7. **Verify sudo access after PAM changes**
8. **Always have escape route (recovery mode)**

---

## 💡 BEST PRACTICE

**Use scripts for safe hardening, manual work for everything else.**

The highest-scoring teams combine:
- Fast automation of safe tasks (saves time)
- Careful manual review of README
- Thorough investigation of suspicious items
- Testing after each major change

**Don't sacrifice accuracy for speed. Missing README requirements costs more than speed saves.**