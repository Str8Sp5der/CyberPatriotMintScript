# Comprehensive Linux Security Hardening Checklist

## ⚠️ CRITICAL FIRST STEPS
- [ ] **READ THE README THOROUGHLY** - Check for required services, authorized users, and forensics questions
- [ ] **Take a system snapshot/backup** before making changes
- [ ] **Answer all forensics questions** in the README
- [ ] **Document all changes** you make

---

## 🛠️ ADDITIONAL TOOLS & UTILITIES

### Useful Security Tools to Install
- [ ] **nmap**: Network scanning (may be prohibited - check README): `sudo apt-get install nmap`
- [ ] **htop**: Better process viewer: `sudo apt-get install htop`
- [ ] **tree**: Directory structure viewer: `sudo apt-get install tree`
- [ ] **iftop**: Network bandwidth monitoring: `sudo apt-get install iftop`
- [ ] **deborphan**: Find orphaned packages: `sudo apt-get install deborphan`
- [ ] **BUM (Boot-Up Manager)**: GUI service manager: `sudo apt-get install bum`
- [ ] **Synaptic**: GUI package manager: `sudo apt-get install synaptic`
- [ ] **Bastille**: System hardening tool: `sudo apt-get install bastille`
- [ ] **LinPEAS**: Linux privilege escalation scanner (for testing)

### Using Deborphan
- [ ] Search for unnecessary packages: `deborphan --guess-all`
- [ ] Delete unnecessary data packages: `deborphan --guess-data | xargs sudo apt-get -y remove --purge`
- [ ] Delete unnecessary libraries: `deborphan | xargs sudo apt-get -y remove --purge`

### Quick Security Scripts
```bash
# Find all users with bash/sh shells
awk -F: '$7 ~ /bash|sh/ {print $1}' /etc/passwd

# List all non-system users (UID >= 1000)
awk -F: '$3 >= 1000 {print $1}' /etc/passwd

# Find files owned by deleted users
find / -nouser -ls 2>/dev/null

# Find files with no group
find / -nogroup -ls 2>/dev/null

# Search for files containing passwords
grep -r "password" /home 2>/dev/null

# Find large files (> 100MB)
find / -type f -size +100M 2>/dev/null

# Check for files modified in last hour
find / -mmin -60 -type f 2>/dev/null
```

---

## 1️⃣7️⃣ BACKDOOR DETECTION & REMOVAL

### SSH Backdoors
- [ ] **Check authorized_keys files** for all users:
  - `find /home -name authorized_keys -exec cat {} \;`
  - `sudo cat /root/.ssh/authorized_keys`
  - Look for unfamiliar keys or keys with suspicious hostnames
- [ ] Remove unauthorized SSH keys from `~/.ssh/authorized_keys`
- [ ] Check SSH configuration for backdoor settings in `/etc/ssh/sshd_config`
- [ ] Look for SSH wrappers or modified SSH binaries

### Hidden Users & UID 0 Backdoors
- [ ] **Find all UID 0 accounts**: `awk -F: '($3 == "0") {print}' /etc/passwd`
  - Only root should have UID 0!
- [ ] Check for hidden users in `/etc/passwd`:
  - Users with names starting with `.` or spaces
  - Users with unusual shells
  - Users with UID < 1000 that aren't system accounts
- [ ] Look for accounts with no password: `awk -F: '($2 == "") {print}' /etc/shadow`
- [ ] **Check for duplicate UIDs**: Look for multiple users with same UID
- [ ] Verify `/etc/passwd` format: `awk -F: 'NF != 7 {print "Malformed entry: " $0}' /etc/passwd`

### Service & Process Backdoors
- [ ] **Check for backdoor services**:
  - `sudo systemctl list-unit-files --type=service --state=enabled | grep -v "systemd\|dbus"`
  - Sort by date modified: `find /lib/systemd/system -type f -name '*.service' -printf '%T+ %p\n' | sort`
  - Look in `/etc/systemd/system/` for custom services
- [ ] **Find listening network services**: `sudo ss -tulpn` or `sudo netstat -tulpn`
  - Compare with README - any unexpected ports?
  - Use `lsof -i :[port]` to identify program using suspicious port
- [ ] **Check for processes binding to localhost**: Services on `127.0.0.1:*` are usually safe
- [ ] Investigate suspicious processes:
  ```bash
  # Find what's listening on port
  sudo lsof -i :PORT_NUMBER
  # Find binary location
  whereis PROGRAM_NAME
  # Find owning package
  dpkg -S /path/to/binary
  # If no package owns it, likely malicious!
  ```

### SUID/SGID Backdoors
- [ ] **Search for suspicious SUID binaries**:
  - Standard search: `find / -type f -perm /4000 2>/dev/null`
  - Include hidden files: `find / -type f -perm /4000 -name ".*" 2>/dev/null`
- [ ] Common backdoor SUID names: `.root_shell`, `...`, `.bash`, hidden in `/tmp`, `/var/tmp`, `/dev/shm`
- [ ] **Verify legitimate SUID files** - Should include: su, sudo, passwd, mount, umount, ping, cron
- [ ] Remove SUID from suspicious files: `chmod u-s /path/to/file`
- [ ] **Check recently modified SUID files**: `find / -type f -perm /4000 -mtime -7 2>/dev/null`

### File-Based Backdoors
- [ ] **Check /etc/hosts** for suspicious entries:
  - Should only have localhost entries
  - Remove malicious redirects
- [ ] **Check PHP backdoors** (if web server present):
  - Search for PHP shells: `find /var/www -name "*.php" -exec grep -l "shell_exec\|system\|passthru\|exec" {} \;`
  - Look for base64 encoded code
  - Check file modification times: `find /var/www -type f -printf '%T+ %p\n' | sort`
- [ ] **Check `.bashrc`, `.bash_profile`, `.profile`** in all user home directories:
  - Look for suspicious commands, reverse shells, or aliases
  - Check for LD_PRELOAD injections
- [ ] **Check `/etc/ld.so.preload`** - Should be empty or not exist
  - If present, investigate loaded libraries
- [ ] **Look for hidden files** in user directories: `find /home -name ".*" -type f`

### Cron & Startup Backdoors  
- [ ] **Check for backdoor cron jobs** (already covered in section 10, but verify again)
- [ ] Check `/etc/profile`, `/etc/bash.bashrc` for malicious commands
- [ ] Check `/etc/environment` for suspicious variables
- [ ] Look in `/etc/profile.d/` for backdoor scripts

### Network Backdoors
- [ ] **Check for backdoor network connections**:
  - `sudo netstat -antp | grep ESTABLISHED`
  - Look for connections to unusual IPs or ports
- [ ] **Monitor unusual DNS queries** (if possible)
- [ ] Check `/etc/resolv.conf` for DNS hijacking
- [ ] Verify firewall rules: `sudo iptables -L -n -v` or `sudo ufw status verbose`

### Kernel-Level Backdoors (Advanced)
- [ ] Check loaded kernel modules: `lsmod`
- [ ] Look for suspicious modules: Modules not in `/lib/modules/$(uname -r)/`
- [ ] Check for rootkits: Use rkhunter and chkrootkit (see section 9)
- [ ] Verify kernel integrity (if possible): Compare checksums

### Package & Binary Tampering
- [ ] **Use debsums** to verify package integrity: `sudo debsums -c`
- [ ] **Check for trojaned binaries**:
  - Common targets: `ls`, `ps`, `netstat`, `find`, `grep`
  - Compare with package manager: `dpkg -V` (Debian) or `rpm -Va` (RHEL)
- [ ] Look for modified system utilities: `find /bin /sbin /usr/bin /usr/sbin -type f -mtime -7`

### Log Analysis for Backdoors
- [ ] **Check authentication logs**:
  - `/var/log/auth.log` (Debian/Ubuntu)
  - `/var/log/secure` (RHEL/CentOS)
  - Look for: Successful logins from unknown IPs, unusual login times, multiple failed attempts
- [ ] **Check system logs**: `/var/log/syslog` or `/var/log/messages`
- [ ] **Check daemon logs**: `/var/log/daemon.log`
- [ ] **Check kernel logs**: `/var/log/kern.log` or `dmesg`
- [ ] **Check boot logs**: `/var/log/boot.log`
- [ ] Look for gaps in logs (attacker may have deleted entries)

### General Backdoor Indicators
- [ ] Unexpected open ports
- [ ] Unfamiliar processes running as root
- [ ] Unusual system resource usage (CPU, memory, network)
- [ ] Modified timestamps on critical system files
- [ ] Files owned by unexpected users
- [ ] Unusual network traffic patterns
- [ ] New or modified system users
- [ ] Unexpected sudoers entries

### Removal Steps
1. **Document everything** before removing
2. Kill malicious processes
3. Remove malicious files, scripts, and binaries
4. Remove unauthorized users and SSH keys
5. Disable malicious services
6. Remove cron jobs and startup scripts
7. Fix file permissions
8. Clear malicious iptables/firewall rules
9. Review and revert configuration changes
10. Run security scans again to verify removal

---

## 1️⃣ INITIAL SYSTEM ASSESSMENT

### System Updates
- [ ] Run `sudo apt-get update` (Debian/Ubuntu) or `sudo yum update` (RHEL/CentOS)
- [ ] Run `sudo apt-get upgrade` or `sudo apt-get dist-upgrade`
- [ ] Enable automatic security updates
- [ ] Check for and install kernel updates (may require reboot)

### User Account Audit
- [ ] Check `/etc/passwd` for unauthorized users
- [ ] Check `/etc/shadow` for users without passwords
- [ ] Check `/etc/group` for unauthorized group memberships
- [ ] Verify all authorized users from README are present
- [ ] Check for users with UID 0 (should only be root): `awk -F: '($3 == "0") {print}' /etc/passwd`

---

## 2️⃣ USER MANAGEMENT & AUTHENTICATION

### Remove/Disable Unauthorized Users
- [ ] Delete unauthorized user accounts: `sudo userdel -r [username]`
- [ ] Disable guest account if present
- [ ] Remove users not in README
- [ ] Check for hidden users (UID < 1000 that aren't system accounts)

### Manage Authorized Users
- [ ] Add any missing authorized users from README
- [ ] Verify all authorized administrators are in sudo/wheel group
- [ ] Remove unauthorized administrators from sudo group
- [ ] Change ALL user passwords to meet complexity requirements: `sudo passwd [username]`
- [ ] Lock the root account: `sudo passwd -l root`
- [ ] Disable root login: Check that root shell is `/sbin/nologin`

### Password Policies (PAM Configuration)
**IMPORTANT: Install cracklib BEFORE modifying PAM files!**

- [ ] Install password quality checking: `sudo apt-get install libpam-cracklib` or `libpam-pwquality`
- [ ] Edit `/etc/pam.d/common-password` (Debian/Ubuntu) or `/etc/pam.d/system-auth` and `/etc/pam.d/password-auth` (RHEL/CentOS)
- [ ] **Enhanced password complexity** - Add these lines to `/etc/pam.d/common-password`:
  - `password required pam_unix.so obscure sha512 remember=12 use_authtok`
  - `password required pam_cracklib.so retry=3 minlen=13 difok=4 dcredit=-1 ucredit=-1 ocredit=-1 lcredit=-1 maxrepeat=3`
  - Alternative: `password requisite pam_pwquality.so retry=3 minlen=12 difok=3 ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1 maxrepeat=2 reject_username`
- [ ] Configure password aging in `/etc/login.defs`:
  - `PASS_MAX_DAYS 30` (or 90)
  - `PASS_MIN_DAYS 7`
  - `PASS_WARN_AGE 12` (or 14)
  - `PASS_MIN_LEN 8`
- [ ] Apply password aging to existing users: `sudo chage -M 30 -m 7 -W 12 [username]`
- [ ] **Account lockout policy** - Add to `/etc/pam.d/common-auth` (MUST BE FIRST LINE):
  - **pam_tally2** (older systems): `auth required pam_tally2.so deny=5 audit unlock_time=1800 onerr=fail even_deny_root`
  - **pam_faillock** (newer systems - RHEL7+, Ubuntu 20+): 
    - `auth required pam_faillock.so preauth silent audit deny=5 unlock_time=1800 even_deny_root`
    - `auth [default=die] pam_faillock.so authfail audit deny=5 unlock_time=1800`
    - Add to account section: `account required pam_faillock.so`
  - For SSH lockouts, ensure `/etc/ssh/sshd_config` has: `UsePAM yes` and `ChallengeResponseAuthentication yes`
- [ ] Verify all passwords are set: `sudo passwd -a -S`

### Account Security
- [ ] Disable accounts with empty passwords: `sudo passwd -l [username]`
- [ ] Set account inactivity timeout in `/etc/default/useradd`:
  - `EXPIRE=30`
  - `INACTIVE=30`
- [ ] Configure automatic logout for inactive sessions:
  - Add to `/etc/profile` or `/etc/bash.bashrc`: `export TMOUT=900` (15 minutes)
- [ ] Check for hidden root users (UID 0): `awk -F: '($3 == "0") {print}' /etc/passwd`
- [ ] Look for users with empty passwords: `awk -F: '($2 == "") {print}' /etc/shadow`
- [ ] Check for malformed entries in `/etc/passwd`: `awk -F: 'NF != 7 || $3 == 0 || $2 == "" {print $1 " " $2 " " $3}' /etc/passwd`
- [ ] Verify no unauthorized users have GID 0: Check `/etc/group`
- [ ] Use `chage -l [username]` to view password aging info for each user

---

## 3️⃣ SUDO & PRIVILEGE MANAGEMENT

### Sudoers Configuration
- [ ] Verify `/etc/sudoers` file syntax: `sudo visudo`
- [ ] Remove unauthorized users from sudoers
- [ ] Ensure only authorized admins have sudo access
- [ ] Check files in `/etc/sudoers.d/` directory
- [ ] Remove insecure sudo configurations (e.g., NOPASSWD)
- [ ] Require password for sudo: Comment out any `NOPASSWD` entries

---

## 4️⃣ SSH HARDENING

### SSH Configuration (`/etc/ssh/sshd_config`)
- [ ] Disable root login: `PermitRootLogin no`
- [ ] Disable empty passwords: `PermitEmptyPasswords no`
- [ ] Change default port (optional): `Port 2222` (or another non-standard port)
- [ ] Disable password authentication (use keys): `PasswordAuthentication no` (be careful!)
- [ ] Enable public key authentication: `PubkeyAuthentication yes`
- [ ] Disable challenge-response: `ChallengeResponseAuthentication no`
- [ ] Disable PAM if using keys only: `UsePAM no` (or keep yes for password policies)
- [ ] Disable X11 forwarding: `X11Forwarding no`
- [ ] Set client alive interval: `ClientAliveInterval 300` and `ClientAliveCountMax 0`
- [ ] Disable rhosts: `IgnoreRhosts yes`
- [ ] Limit users who can SSH: `AllowUsers [user1] [user2]` or `AllowGroups ssh-users`
- [ ] Disable SSH protocol 1: `Protocol 2`
- [ ] Set maximum authentication tries: `MaxAuthTries 3`
- [ ] Disable host-based authentication: `HostbasedAuthentication no`
- [ ] Test configuration before restarting: `sudo sshd -t`
- [ ] Restart SSH service: `sudo systemctl restart sshd`

---

## 5️⃣ FIREWALL CONFIGURATION

### UFW (Uncomplicated Firewall) - Ubuntu/Debian
- [ ] Install UFW: `sudo apt-get install ufw`
- [ ] Set default policies:
  - `sudo ufw default deny incoming`
  - `sudo ufw default allow outgoing`
  - `sudo ufw default deny forward`
- [ ] Allow necessary services (based on README):
  - SSH: `sudo ufw allow 22/tcp` (or custom SSH port)
  - HTTP: `sudo ufw allow 80/tcp`
  - HTTPS: `sudo ufw allow 443/tcp`
  - Check README for other required services
- [ ] Enable UFW: `sudo ufw enable`
- [ ] Check status: `sudo ufw status verbose`
- [ ] Enable UFW on boot: `sudo systemctl enable ufw`

### IPTables (Alternative)
- [ ] Set default DROP policies for INPUT, FORWARD chains
- [ ] Allow loopback traffic
- [ ] Allow established connections
- [ ] Allow specific required services
- [ ] Block common attack vectors
- [ ] Save rules: `sudo iptables-save > /etc/iptables/rules.v4`

---

## 6️⃣ NETWORK SECURITY

### Kernel Network Parameters (`/etc/sysctl.conf`)
- [ ] Disable IP forwarding: `net.ipv4.ip_forward = 0`
- [ ] Disable source routing: 
  - `net.ipv4.conf.all.accept_source_route = 0`
  - `net.ipv4.conf.default.accept_source_route = 0`
- [ ] Disable ICMP redirects:
  - `net.ipv4.conf.all.accept_redirects = 0`
  - `net.ipv4.conf.default.accept_redirects = 0`
  - `net.ipv4.conf.all.send_redirects = 0`
  - `net.ipv4.conf.default.send_redirects = 0`
- [ ] Disable secure ICMP redirects:
  - `net.ipv4.conf.all.secure_redirects = 0`
  - `net.ipv4.conf.default.secure_redirects = 0`
- [ ] Enable SYN cookies: `net.ipv4.tcp_syncookies = 1`
- [ ] Ignore ICMP broadcasts: `net.ipv4.icmp_echo_ignore_broadcasts = 1`
- [ ] Ignore bogus ICMP errors: `net.ipv4.icmp_ignore_bogus_error_responses = 1`
- [ ] Enable reverse path filtering:
  - `net.ipv4.conf.all.rp_filter = 1`
  - `net.ipv4.conf.default.rp_filter = 1`
- [ ] Disable IPv6 (if not needed):
  - `net.ipv6.conf.all.disable_ipv6 = 1`
  - `net.ipv6.conf.default.disable_ipv6 = 1`
- [ ] Apply changes: `sudo sysctl -p`

### Network Service Audit
- [ ] List open ports: `ss -tulpn` or `netstat -tulpn`
- [ ] Close unnecessary ports/services
- [ ] Disable unused network protocols

---

## 7️⃣ SERVICE MANAGEMENT

### Disable Unnecessary Services
- [ ] List all running services: `sudo systemctl list-units --type=service`
- [ ] Disable Bluetooth (if not needed): `sudo systemctl disable bluetooth`
- [ ] Disable Avahi daemon: `sudo systemctl disable avahi-daemon`
- [ ] Disable CUPS (printing): `sudo systemctl disable cups`
- [ ] Disable NFS: `sudo systemctl disable nfs-server`
- [ ] Disable Samba (if not needed): `sudo apt-get remove --purge samba`
- [ ] Disable FTP (if not required by README): `sudo systemctl disable vsftpd`
- [ ] Disable Telnet: `sudo apt-get remove --purge telnetd`
- [ ] Remove rsh/rlogin: `sudo apt-get remove --purge rsh-client rsh-server`
- [ ] Disable unnecessary daemons in `/etc/init.d/`

### Secure Required Services

#### Apache/HTTP (if required)
- [ ] Check `/etc/apache2/apache2.conf` or `/etc/httpd/conf/httpd.conf`
- [ ] Disable directory listing: `Options -Indexes`
- [ ] Hide Apache version: `ServerTokens Prod` and `ServerSignature Off`
- [ ] Disable unnecessary modules
- [ ] Enable HTTPS/SSL
- [ ] Update to latest version
- [ ] Check for unauthorized files in `/var/www/`

#### MySQL/MariaDB (if required)
- [ ] Run security script: `sudo mysql_secure_installation`
- [ ] Remove anonymous users
- [ ] Disable remote root login
- [ ] Remove test database
- [ ] Set strong root password
- [ ] Check for default credentials

#### FTP/VSFTPD (if required)
- [ ] Edit `/etc/vsftpd.conf`
- [ ] Disable anonymous FTP: `anonymous_enable=NO`
- [ ] Disable anonymous uploads: `anon_upload_enable=NO`
- [ ] Enable chroot for local users: `chroot_local_user=YES`
- [ ] Disable write access: `write_enable=NO` (or limit)
- [ ] Restart service: `sudo systemctl restart vsftpd`

#### Postfix/Sendmail (if required)
- [ ] Configure to only listen on localhost if not mail server
- [ ] Update to latest version
- [ ] Disable open relay

---

## 8️⃣ FILE SYSTEM SECURITY

### Critical File Permissions
- [ ] Check `/etc/passwd` permissions: `chmod 644 /etc/passwd`
- [ ] Check `/etc/shadow` permissions: `chmod 640 /etc/shadow` or `chmod 000 /etc/shadow` (depending on requirements)
- [ ] Check `/etc/group` permissions: `chmod 644 /etc/group`
- [ ] Check `/etc/gshadow` permissions: `chmod 640 /etc/gshadow`
- [ ] Check `/etc/sudoers` permissions: `chmod 440 /etc/sudoers`
- [ ] Secure SSH configuration: `chmod -R 444 /etc/ssh` or `chmod 600 /etc/ssh/sshd_config`
- [ ] Check `/boot` permissions: `chmod 700 /boot`
- [ ] Secure cron directories:
  - `chmod 700 /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.monthly /etc/cron.weekly`
  - `chmod 600 /etc/crontab`
- [ ] Secure log directory: `chmod -R 444 /var/log` (read-only for everyone) or `chmod 640 /var/log/*`
- [ ] Set home directory permissions: `chmod -R 750 /home/*` (for all user home directories)

### World-Writable Files
- [ ] Find world-writable files: `sudo find / -xdev -type f -perm -002 -ls 2>/dev/null`
- [ ] Review and fix permissions on world-writable files
- [ ] Find world-writable directories: `sudo find / -xdev -type d -perm -002 -ls 2>/dev/null`
- [ ] Add sticky bit to world-writable directories: `chmod +t [directory]`
- [ ] Check `/tmp` has sticky bit set: `ls -ld /tmp` (should show `drwxrwxrwt`)

### Find SUID/SGID Files
- [ ] List SUID files: `sudo find / -perm -4000 -type f 2>/dev/null`
- [ ] List SGID files: `sudo find / -perm -2000 -type f 2>/dev/null`
- [ ] **Better SUID search** (catches all variations): `sudo find / -type f -perm /4000 2>/dev/null`
- [ ] Review and remove unnecessary SUID/SGID bits from suspicious files
- [ ] Remove SUID bit: `chmod u-s [file]`
- [ ] Common legitimate SUID files: `/bin/su`, `/bin/sudo`, `/usr/bin/passwd`, `/bin/mount`, `/bin/ping`
- [ ] **Check for hidden SUID backdoors**: Look for files starting with dots (`.`)

### File Integrity
- [ ] Install AIDE: `sudo apt-get install aide`
- [ ] Initialize AIDE database: `sudo aideinit`
- [ ] Configure AIDE monitoring
- [ ] Schedule regular integrity checks

---

## 9️⃣ MALWARE & ROOTKIT DETECTION

### Scan for Malware
- [ ] Install ClamAV: `sudo apt-get install clamav clamav-daemon`
- [ ] Update virus definitions: `sudo freshclam`
- [ ] Run full system scan: `sudo clamscan -r -i /`
- [ ] Scan home directories: `sudo clamscan -r -i /home`
- [ ] **Try ClamTK** (GUI frontend): `sudo apt-get install clamtk` - May get points when CLI doesn't

### Rootkit Detection
- [ ] Install rkhunter: `sudo apt-get install rkhunter`
- [ ] Update rkhunter: `sudo rkhunter --update`
- [ ] Update properties: `sudo rkhunter --propupd`
- [ ] Run rootkit scan: `sudo rkhunter --check --skip-keypress` or `sudo rkhunter -c --enable all --disable none`
- [ ] Check rkhunter log: `grep -E 'warning|suggestion' /var/log/rkhunter.log`
- [ ] Install chkrootkit: `sudo apt-get install chkrootkit`
- [ ] Run chkrootkit: `sudo chkrootkit -q` (quiet mode - only show problems)

### Check for Suspicious Processes
- [ ] List all processes: `ps aux` or `ps -ef`
- [ ] Check for known keyloggers: lkl, uberkey, THC-vlogger, PyKeylogger, logkeys
- [ ] Check for suspicious process names or unusual CPU/memory usage
- [ ] Kill suspicious processes: `sudo kill -9 [PID]` or `sudo killall -9 [process_name]`
- [ ] Remove malicious packages: `sudo apt-get remove --purge [package]`

### Verify Binary Integrity
- [ ] Install debsums: `sudo apt-get install debsums`
- [ ] Generate checksums for packages without them: `sudo debsums -g`
- [ ] Verify all binaries: `sudo debsums -c` (only show mismatches)
- [ ] Verify binaries and config files: `sudo debsums -a` (may show false positives for your changes)

### Audit System with Lynis
- [ ] Install Lynis:
  ```bash
  cd /usr/local
  sudo git clone https://github.com/CISOfy/lynis
  sudo chown -R 0:0 /usr/local/lynis
  ```
- [ ] Run Lynis audit: `cd /usr/local/lynis && sudo ./lynis audit system`
- [ ] Check results: `grep -E 'warning|suggestion' /var/log/lynis-report.dat | sed -e 's/warning\[\]\=//g' | sed -e 's/suggestion\[\]\=//g'`

---

## 🔟 SCHEDULED TASKS & STARTUP

### Cron Jobs
- [ ] Check system crontab: `sudo cat /etc/crontab`
- [ ] Check user crontabs: `sudo crontab -l -u [username]` for each user
- [ ] **List ALL user crontabs**: `for user in $(cut -f1 -d: /etc/passwd); do echo $user; sudo crontab -u $user -l 2>/dev/null; done`
- [ ] Check cron directories:
  - `/etc/cron.d/`
  - `/etc/cron.daily/`
  - `/etc/cron.hourly/`
  - `/etc/cron.monthly/`
  - `/etc/cron.weekly/`
- [ ] Look through `/var/spool/cron/crontabs/`
- [ ] Remove unauthorized or malicious cron jobs
- [ ] Check at jobs: `sudo atq` and `sudo at -c [job_number]`
- [ ] Remove at jobs: `sudo atrm [job_number]`
- [ ] **Deny cron access**: Add `ALL` to `/etc/cron.deny` to prevent non-root users from using cron

### Startup Scripts
- [ ] **Check `/etc/rc.local`** - Should ONLY contain `exit 0` or be empty
- [ ] Clear rc.local if needed: `echo "exit 0" | sudo tee /etc/rc.local`
- [ ] Check systemd services: `sudo systemctl list-unit-files --type=service --state=enabled`
- [ ] Disable malicious startup services: `sudo systemctl disable [service]`
- [ ] Check `/etc/init.d/` for suspicious scripts
- [ ] Check `/etc/init/` for upstart jobs (older systems)
- [ ] Look for services sorted by modification time: `find /lib/systemd -type f -iname '*.service' -exec ls -lrt "{}" +`

---

## 1️⃣1️⃣ LOGGING & AUDITING

### Enable System Logging
- [ ] Ensure rsyslog is running: `sudo systemctl status rsyslog`
- [ ] Enable rsyslog: `sudo systemctl enable rsyslog`
- [ ] Check log files in `/var/log/`
- [ ] Configure log rotation in `/etc/logrotate.conf`
- [ ] Review auth logs: `sudo cat /var/log/auth.log` or `/var/log/secure`
- [ ] Review system logs: `sudo cat /var/log/syslog` or `/var/log/messages`

### Install and Configure Auditd
- [ ] Install auditd: `sudo apt-get install auditd`
- [ ] Enable auditd: `sudo systemctl enable auditd`
- [ ] Configure audit rules in `/etc/audit/rules.d/audit.rules`
- [ ] Monitor critical files and directories
- [ ] Start auditd: `sudo systemctl start auditd`

### Log Monitoring Tools
- [ ] Install logwatch: `sudo apt-get install logwatch`
- [ ] Configure logwatch for daily reports
- [ ] Install fail2ban for brute force protection:
  - `sudo apt-get install fail2ban`
  - Configure jails in `/etc/fail2ban/jail.local`
  - Enable for SSH, Apache, etc.

---

## 1️⃣2️⃣ APPLICATION SECURITY

### Remove Prohibited Software
- [ ] Check README for prohibited applications
- [ ] List installed packages: `dpkg -l` or `apt list --installed` or `rpm -qa`
- [ ] **MEGA BAD STUFF** (Immediate removal):
  - `telnet`, `telnetd`
  - `rlogind`, `rshd`, `rcmd`, `rexecd`, `rbootd`, `rquotad`, `rstatd`, `rusersd`, `rwalld`, `rexd`
  - `fingerd`
  - `tftpd`
  - Remove: `sudo apt-get remove --purge telnet telnetd rsh-client rsh-server`
- [ ] **Hacking & Pentesting Tools**:
  - `john`, `john-the-ripper` (password cracker)
  - `hydra`, `medusa`, `truecrack`, `ophcrack` (password crackers)
  - `nmap`, `zenmap` (network scanner - may be needed, check README!)
  - `nikto` (web scanner)
  - `wireshark`, `tcpdump`, `tshark` (packet sniffers - may be needed)
  - `aircrack-ng` (wireless cracking)
  - `kismet` (wireless detector)
  - `netcat`, `nc`, `netcat-traditional`, `cryptcat` (networking tools)
  - `burpsuite`
  - `metasploit`
  - Remove: `sudo apt-get remove --purge nmap zenmap john hydra ophcrack nikto wireshark netcat-traditional`
- [ ] **P2P & File Sharing**:
  - `vuze`, `frostwire`, `limewire`
  - `transmission`, `transmission-gtk`, `transmission-cli`
  - `deluge`, `bittorrent`, `ktorrent`
  - `amule`
  - Remove: `sudo apt-get remove --purge transmission* deluge* vuze frostwire bittorrent*`
- [ ] **Games**:
  - `freeciv`, `minetest`, `minetest-server`
  - `gnome-games`, `kdegames`
  - All solitaire games
  - Remove: `sudo apt-get remove --purge *games* *solitaire* freeciv minetest*`
- [ ] **Remote Access** (if not authorized):
  - `tightvncserver`, `x11vnc`, `vnc4server`
  - `teamviewer`
  - `xrdp`
  - Remove: `sudo apt-get remove --purge vnc* teamviewer xrdp`
- [ ] **Potentially Problematic Services** (check README first!):
  - `samba`, `smbd`, `nmbd` (file sharing)
  - `nfs-kernel-server`, `nfs-common` (network file system)
  - `postgresql` (database)
  - `vsftpd`, `proftpd`, `pure-ftpd` (FTP servers)
  - `apache2`, `nginx`, `lighttpd` (web servers)
  - `mysql-server`, `mariadb-server` (databases)
  - `php`, `php7.*`, `php8.*` (scripting)
  - `snmp`, `snmpd` (monitoring)
  - `sendmail`, `postfix` (mail servers)
  - `dovecot` (mail server)
  - `bind9` (DNS server)
  - Only remove if NOT required by README!
- [ ] **Check for suspicious packages**:
  - Look for recently installed packages: `grep "install" /var/log/dpkg.log`
  - Check for packages with suspicious names
  - Use `apt-cache policy [package]` to check package details

### Verify Services Are Required
- [ ] List all running services: `service --status-all` or `systemctl list-units --type=service --state=running`
- [ ] Cross-reference with README requirements
- [ ] Stop and disable unnecessary services: `sudo systemctl stop [service] && sudo systemctl disable [service]`

---

## 1️⃣3️⃣ MEDIA FILES & PROHIBITED CONTENT

### Find and Remove Prohibited Files
- [ ] Search for media files in home directories:
  - Music: `sudo find /home -name "*.mp3" -o -name "*.wav" -o -name "*.flac"`
  - Videos: `sudo find /home -name "*.mp4" -o -name "*.avi" -o -name "*.mkv" -o -name "*.mov"`
  - Images: `sudo find /home -name "*.jpg" -o -name "*.png" -o -name "*.gif"`
- [ ] Check README for which files are allowed/prohibited
- [ ] Remove unauthorized media files
- [ ] Check Downloads folders: `ls -la /home/*/Downloads/`
- [ ] Check for hidden files: `ls -la /home/*/`

### Hacking Tools & Scripts
- [ ] Search for suspicious scripts: `sudo find /home -name "*.sh" -o -name "*.py" -o -name "*.pl"`
- [ ] Review and remove unauthorized scripts
- [ ] Check for password lists or wordlists
- [ ] Remove exploit code or hacking tools

---

## 1️⃣4️⃣ DESKTOP ENVIRONMENT SECURITY

### GUI Settings (Ubuntu Desktop)
- [ ] Disable guest account
- [ ] Disable automatic login
- [ ] Enable screen lock: Set in Settings > Privacy > Screen Lock
- [ ] Set screen lock timeout: 5-10 minutes
- [ ] Require password after suspend
- [ ] Disable screen sharing: Settings > Sharing > Screen Sharing (Off)
- [ ] Configure automatic updates: Settings > Software & Updates

### Browser Security
- [ ] Open Firefox/Chrome settings
- [ ] Enable pop-up blocker
- [ ] Enable safe browsing/warn on dangerous sites
- [ ] Block dangerous downloads
- [ ] Enable automatic updates
- [ ] Clear browsing history, cookies, cache (optional)
- [ ] Check for malicious extensions

---

## 1️⃣5️⃣ ADDITIONAL HARDENING

### System Hardening
- [ ] Set GRUB password to prevent boot parameter modification
- [ ] Disable USB storage (if required): Blacklist usb-storage module
- [ ] Set message of the day: Edit `/etc/motd`
- [ ] Configure login banner: Edit `/etc/issue` and `/etc/issue.net`
- [ ] Disable core dumps: Add `* hard core 0` to `/etc/security/limits.conf`
- [ ] Set secure umask: `umask 027` in `/etc/profile`

### SELinux/AppArmor
- [ ] Check SELinux status: `sestatus` (RHEL/CentOS)
- [ ] Enable SELinux if disabled (set to enforcing mode)
- [ ] Check AppArmor status: `sudo aa-status` (Ubuntu/Debian)
- [ ] Enable AppArmor profiles
- [ ] Put profiles in enforce mode

### Kernel Security
- [ ] Edit `/etc/sysctl.conf` with comprehensive hardening settings:
```bash
# File system hardening
fs.file-max = 65535
fs.protected_fifos = 2
fs.protected_regular = 2
fs.suid_dumpable = 0

# Kernel hardening
kernel.core_uses_pid = 1
kernel.dmesg_restrict = 1
kernel.exec-shield = 1
kernel.sysrq = 0
kernel.randomize_va_space = 2
kernel.pid_max = 65536
kernel.kptr_restrict = 2

# Network core settings
net.core.rmem_max = 8388608
net.core.wmem_max = 8388608
net.core.netdev_max_backlog = 5000

# IPv4 hardening
net.ipv4.tcp_rmem = 10240 87380 12582912
net.ipv4.tcp_wmem = 10240 87380 12582912
net.ipv4.tcp_window_scaling = 1
net.ipv4.tcp_timestamps = 0
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 5
net.ipv4.ip_forward = 0
net.ipv4.ip_local_port_range = 2000 65000

# IPv4 security settings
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

# ICMP hardening
net.ipv4.icmp_echo_ignore_all = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1

# IPv6 settings (disable if not needed)
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1

# If IPv6 is needed, use these instead
net.ipv6.conf.default.router_solicitations = 0
net.ipv6.conf.default.accept_ra_rtr_pref = 0
net.ipv6.conf.default.accept_ra_pinfo = 0
net.ipv6.conf.default.accept_ra_defrtr = 0
net.ipv6.conf.default.autoconf = 0
net.ipv6.conf.default.dad_transmits = 0
net.ipv6.conf.default.max_addresses = 1
```
- [ ] Load new sysctl settings: `sudo sysctl -p`
- [ ] Verify settings: `sudo sysctl -a | grep [setting]`
- [ ] Enable ASLR: `echo 2 | sudo tee /proc/sys/kernel/randomize_va_space`

---

## 1️⃣6️⃣ FORENSICS & VERIFICATION

### Answer README Questions
- [ ] Read all forensics questions carefully
- [ ] Document answers with evidence (command outputs, file paths)
- [ ] Double-check answers before submitting

### Final Verification
- [ ] Re-read README to ensure all requirements are met
- [ ] Verify all authorized users can still log in
- [ ] Verify all required services are running
- [ ] Test system functionality
- [ ] Run Scoring Report to check points

### Documentation
- [ ] Document all changes made
- [ ] Note any issues or uncertainties
- [ ] Save command history: `history > changes.txt`

---

## ⚡ QUICK WINS PRIORITY LIST

**Do These First for Maximum Points:**
1. ✅ Answer all forensics questions
2. ✅ Update system and packages
3. ✅ Change all passwords
4. ✅ Remove unauthorized users
5. ✅ Configure password policies (PAM)
6. ✅ Enable and configure firewall
7. ✅ Disable root login
8. ✅ Remove prohibited software/games
9. ✅ Secure SSH configuration
10. ✅ Remove prohibited media files

---

## 📝 USEFUL COMMANDS REFERENCE

### System Information
- `uname -a` - Kernel version
- `lsb_release -a` - Distribution info
- `hostnamectl` - System hostname and details
- `uptime` - System uptime and load
- `w` - Who is logged in and what they're doing

### User & Authentication
- `id [username]` - Show user UID, GID, and groups
- `getent passwd [username]` - Get user info from passwd database
- `lastlog` - Show last login for all users
- `last` - Show login history
- `who` - Show who is currently logged in
- `w` - Show who is logged in and their activity

### Package Management
- **Debian/Ubuntu**: `apt-get`, `apt-cache`, `dpkg`, `apt list --installed`
- **RHEL/CentOS**: `yum`, `rpm`, `rpm -qa`
- `dpkg -l | grep [package]` - Check if package is installed
- `apt-cache policy [package]` - Check package version and source
- `which [command]` - Find location of command/binary
- `whereis [program]` - Find binary, source, and manual page files
- `dpkg -S /path/to/file` - Find which package owns a file

### Service Management
- `systemctl status [service]` - Check service status
- `systemctl start/stop/restart [service]` - Control services
- `systemctl enable/disable [service]` - Enable/disable at boot
- `service --status-all` - List all services (older systems)
- `systemctl list-unit-files --type=service` - List all service units
- `systemctl list-units --type=service --state=running` - List running services

### File Searching & Analysis
- `find / -name [filename]` - Find files by name
- `find / -type f -name "*.mp3"` - Find all MP3 files
- `find / -user [username]` - Find all files owned by user
- `find / -mtime -7` - Find files modified in last 7 days
- `find / -atime -1` - Find files accessed in last 24 hours
- `grep -r [text] /path` - Search file contents recursively
- `locate [filename]` - Quick file search (update with `updatedb`)
- `file [filename]` - Determine file type
- `stat [filename]` - Show detailed file information
- `ls -la` - List all files including hidden (starting with .)
- `ls -lah` - List with human-readable sizes
- `tree` - Display directory tree structure
- `du -sh [directory]` - Show directory size
- `df -h` - Show disk space usage

### Process Management
- `ps aux` - Show all processes
- `ps -ef` - Show all processes (alternative format)
- `top` - Interactive process viewer
- `htop` - Enhanced interactive process viewer (install with apt)
- `pstree` - Show process tree
- `kill -9 [PID]` - Force kill process
- `killall [process_name]` - Kill all processes by name
- `pkill [pattern]` - Kill processes matching pattern

### Network Commands
- `ss -tulpn` - Show listening ports (modern)
- `netstat -tulpn` - Show network connections (older)
- `netstat -antp` - Show all TCP connections
- `lsof -i :[port]` - Show what's using a port
- `lsof -i -n -P` - List all network connections
- `ip addr` or `ifconfig` - Show network interfaces
- `ip route` or `route -n` - Show routing table
- `ping [host]` - Test connectivity
- `traceroute [host]` - Trace route to host
- `nslookup [domain]` - DNS lookup
- `dig [domain]` - DNS query tool

### Log Viewing
- `tail -f /var/log/syslog` - Follow log file in real-time
- `tail -n 100 /var/log/auth.log` - Show last 100 lines
- `head -n 50 /var/log/kern.log` - Show first 50 lines
- `grep -i "failed" /var/log/auth.log` - Search for failed logins
- `journalctl -xe` - View systemd logs
- `journalctl -u [service]` - View logs for specific service
- `dmesg` - View kernel ring buffer messages
- `less /var/log/syslog` - View log with pagination

### Permission & Ownership
- `chmod 644 [file]` - Change file permissions
- `chmod -R 755 [directory]` - Change directory permissions recursively
- `chown [user]:[group] [file]` - Change file ownership
- `chgrp [group] [file]` - Change file group
- `umask` - Show default file creation mask
- `getfacl [file]` - Get file ACL
- `setfacl -m u:[user]:rwx [file]` - Set file ACL

### Security Tools
- `sudo -l` - List sudo privileges for current user
- `sudo -l -U [username]` - List sudo privileges for user
- `visudo` - Edit sudoers file safely
- `chage -l [username]` - Show password aging info
- `passwd -S [username]` - Show password status
- `faillog` - Show failed login attempts (pam_tally)
- `pam_tally2 --user [username]` - Show failed login count
- `pam_tally2 --user [username] --reset` - Reset failed login count

### Firewall Commands
- **UFW**: `ufw status`, `ufw enable`, `ufw allow 22`, `ufw deny 80`
- **iptables**: `iptables -L -n -v`, `iptables -F`, `iptables -A INPUT -p tcp --dport 22 -j ACCEPT`
- `iptables-save > /etc/iptables/rules.v4` - Save iptables rules

### Miscellaneous
- `history` - Show command history
- `history | grep [command]` - Search command history
- `export HISTTIMEFORMAT='%F %T '` - Show timestamps in history
- `date` - Show current date and time
- `timedatectl` - Show time settings
- `hostnamectl set-hostname [name]` - Change hostname
- `reboot` or `shutdown -r now` - Reboot system
- `shutdown -h now` - Shutdown system

---

## ⚠️ COMMON MISTAKES TO AVOID

❌ Don't disable services required by README
❌ Don't remove authorized users
❌ Don't lock yourself out with firewall rules
❌ Don't disable SSH before configuring properly
❌ Don't skip the forensics questions
❌ Don't assume default configurations are secure
❌ Don't forget to restart services after configuration changes
❌ Don't remove system-critical packages

---

## 🎯 POINT OPTIMIZATION STRATEGY

**Time Management:**
- Spend first 5-10 minutes reading README carefully
- Do quick wins first (passwords, users, updates)
- Save time-consuming tasks (file searches) for later
- Work in parallel where possible (updates running while configuring)

**Team Coordination:**
- Divide sections among team members
- Communicate findings (unauthorized users, services needed)
- Don't duplicate work
- Share the checklist and mark completed items

**Testing:**
- Run Scoring Report frequently to track progress
- Test after major changes to avoid breaking system
- Keep a terminal window with notes of what you did

---

---

## 🏆 COMPETITION-SPECIFIC TIPS & TRICKS

### Time Management Strategy
1. **First 15 minutes** - Critical setup:
   - Read README 2-3 times carefully
   - Answer forensics questions IMMEDIATELY
   - Take notes on required users/services
   - Start system updates running in background
2. **Minutes 15-30** - Quick wins:
   - Change all passwords
   - Remove unauthorized users
   - Configure PAM password policies
   - Enable firewall
3. **Minutes 30-90** - Major hardening:
   - SSH configuration
   - Service management
   - Remove prohibited software
   - Find and remove media files
4. **Last 30 minutes** - Deep dive:
   - Backdoor detection
   - Audit logs
   - Kernel hardening
   - Run security scans
5. **Last 10 minutes** - Final checks:
   - Run Scoring Report
   - Verify required services still work
   - Double-check README requirements

### Common Mistakes That Lose Points
❌ **Don't disable required services** - Always check README!
❌ **Don't remove authorized users** - Verify against README list
❌ **Don't lock yourself out** - Test sudo before changing critical configs
❌ **Don't skip forensics questions** - They're usually easy points
❌ **Don't forget to enable the firewall** - Common oversight
❌ **Don't remove packages blindly** - Some "hacking tools" may be required
❌ **Don't change passwords before setting policy** - Set policy first!
❌ **Don't use `apt-get dist-upgrade`** - Can break critical services
❌ **Don't forget to restart services** - Changes don't apply until restart

### Point-Scoring Patterns
- **Each forensics question**: Usually 10-12 points
- **Each unauthorized user removed**: 2-5 points  
- **Each password changed**: 1-3 points
- **Password policy configured**: 5-10 points
- **Account lockout policy**: 3-5 points
- **Firewall enabled**: 5-10 points
- **SSH hardened**: 5-15 points (multiple vulnerabilities)
- **Each prohibited package removed**: 2-5 points
- **Each prohibited media file removed**: 1-3 points
- **Services updated**: 3-5 points per service
- **Kernel updated**: 5-10 points
- **Malware removed**: 5-10 points
- **Configuration files secured**: Various points

### Workflow Optimization
```bash
# Create a work directory
mkdir ~/cyber_work
cd ~/cyber_work

# Copy README for reference
cp ~/Desktop/README.txt .

# Log your commands
script -a commands.log

# Keep a running checklist
nano progress.txt

# Background tasks
sudo apt-get update &
sudo apt-get upgrade &
```

### Team Coordination
- **Divide and conquer**: Split checklist sections among team members
- **Communication**: Use a shared document or chat
- **No duplicate work**: Mark completed items immediately
- **Share findings**: "Found unauthorized user X", "Port 4444 is suspicious"
- **Regular syncs**: Check in every 20-30 minutes
- **Avoid conflicts**: Don't have multiple people editing same files

### Testing & Verification
- [ ] **Test sudo access** after PAM changes: `sudo -v`
- [ ] **Test SSH** after config changes: Try SSH login before closing current session
- [ ] **Verify services** after stopping: Check they're actually not needed
- [ ] **Check firewall rules** don't block required services
- [ ] **Run Scoring Report frequently** - Every 15-20 minutes
- [ ] **Keep notes** of what scored points

### Emergency Recovery
If you break something:
1. **Don't panic** - Most issues are fixable
2. **Check logs**: `/var/log/syslog`, `/var/log/auth.log`
3. **Revert changes**: Copy from backup or use package manager
4. **Restart service**: Often fixes issues
5. **Google the error**: Quick searches can save time
6. **Ask for help**: Coaches may be available

### Hidden Point Sources (Often Missed)
- [ ] Lightdm guest account disabled
- [ ] Avahi daemon disabled
- [ ] AppArmor/SELinux enabled
- [ ] Firefox security settings
- [ ] Automatic updates enabled
- [ ] ClamAV virus definitions updated
- [ ] Auditd enabled and configured
- [ ] Fail2ban installed and configured
- [ ] Secure file permissions on critical files
- [ ] /etc/hosts cleaned up
- [ ] IP spoofing prevention configured
- [ ] All log files have correct permissions

### Final Verification Checklist
Before time runs out, verify:
- [ ] All forensics questions answered
- [ ] README requirements met (users, services, etc.)
- [ ] Can still login with admin account
- [ ] Required services are running
- [ ] Firewall is enabled
- [ ] Passwords are all changed
- [ ] Run Scoring Report one last time

### Remember
- **Quality > Speed** - Better to do things right than fast
- **Documentation helps** - If something breaks, you can undo it
- **Stay calm** - Panic leads to mistakes
- **READ THE README** - Most points are there
- **Test changes** - Don't blindly copy commands
- **Learn from mistakes** - Each round teaches you something new

---

**Good luck! Remember: Practice makes perfect. Run through this checklist multiple times on practice images before competition day!** 🚀🔐