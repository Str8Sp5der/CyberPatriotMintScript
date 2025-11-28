# 🏆 ULTIMATE CYBERPATRIOT LINUX SECURITY CHECKLIST
### Comprehensive Point-Scoring Guide for Maximum Success

---

## ⚡ CRITICAL FIRST STEPS (DO THESE IMMEDIATELY)

### 🔴 Priority Zero (First 5 Minutes)
- [ ] **READ THE README 3 TIMES** - This is your bible
- [ ] **Answer ALL Forensics Questions FIRST** - Easy points, may reference vulnerable files
  - Base64 decode messages: `base64 -d file.txt` or use https://www.base64decode.org/
  - Check for hidden files/messages in user directories
  - Document UIDs: `id username` or `getent passwd username`
  - Find file paths: `locate '*.ext'`, `find / -name "filename"`
  - Check deleted items in Trash
  - Look for images, hidden messages, unusual files
- [ ] **Take system snapshot/backup** (if allowed)
- [ ] **Create work directory**: `mkdir ~/cyber_work && cd ~/cyber_work`
- [ ] **Log all commands**: `script -a commands.log`
- [ ] **Copy README**: `cp ~/Desktop/README.txt .`
- [ ] **Start updates in background**: `sudo apt-get update &`

---

## 1️⃣ SYSTEM ASSESSMENT & INITIAL RECON

### Gather System Information
- [ ] Check OS version: `lsb_release -a`, `cat /etc/os-release`
- [ ] Check kernel: `uname -a`, `uname -r`
- [ ] Check hostname: `hostnamectl`
- [ ] Check system uptime: `uptime`
- [ ] Check disk usage: `df -h`
- [ ] Check memory: `free -h`
- [ ] List all users: `cat /etc/passwd | grep -v nologin | grep -v false`
- [ ] List UID 1000+ users: `awk -F: '$3 >= 1000 {print $1, $3}' /etc/passwd`
- [ ] Check currently logged in: `who`, `w`, `last`
- [ ] Check last login times: `lastlog`

### Identify Required vs Current State
- [ ] List all authorized administrators from README
- [ ] List all authorized users from README
- [ ] List all required services from README
- [ ] List all required software from README
- [ ] Note any special requirements (groups, file locations, etc.)

---

## 2️⃣ USER MANAGEMENT (HIGH PRIORITY)

### Audit All Users
- [ ] Compare `/etc/passwd` against README authorized users
- [ ] **Find UID 0 users** (ONLY ROOT SHOULD HAVE UID 0):
  ```bash
  awk -F: '($3 == "0") {print $0}' /etc/passwd
  ```
- [ ] **Find users with empty passwords**:
  ```bash
  awk -F: '($2 == "") {print $1}' /etc/shadow
  ```
- [ ] **Find hidden users** (names starting with `.` or unusual characters)
- [ ] **Find users with no password required**:
  ```bash
  awk -F: '($2 == "!") {print $1}' /etc/shadow
  ```
- [ ] Check for duplicate UIDs: `awk -F: '{print $3}' /etc/passwd | sort | uniq -d`
- [ ] Check for duplicate usernames: `awk -F: '{print $1}' /etc/passwd | sort | uniq -d`
- [ ] Verify system accounts have `/usr/sbin/nologin` or `/bin/false` shells
- [ ] Check for users not in README: `mawk -F: '$3 > 999 && $3 < 65534 {print $1}' /etc/passwd`

### Remove Unauthorized Users
- [ ] **Delete unauthorized users** (GUI method):
  - Settings → Users → Unlock → Select user → Remove User → Delete Files
- [ ] **Delete unauthorized users** (CLI method):
  ```bash
  sudo userdel -r username  # -r removes home directory
  sudo deluser --remove-home username  # Alternative
  ```
- [ ] Verify deletion: `id username` (should return "no such user")
- [ ] Check home directories removed: `ls -la /home/`

### Add Missing Users
- [ ] **Add required users from README** (GUI):
  - Settings → Users → Add User → Fill details → Set secure password
- [ ] **Add required users** (CLI):
  ```bash
  sudo useradd -m -s /bin/bash username
  sudo passwd username
  ```
- [ ] Verify creation: `id username`, `ls -la /home/username`

### Manage Administrator Privileges
- [ ] **Remove admin rights from unauthorized users**:
  - GUI: Settings → Users → Select user → Toggle Administrator OFF
  - CLI: `sudo deluser username sudo`, `sudo deluser username adm`
- [ ] **Add admin rights to authorized admins**:
  - GUI: Settings → Users → Select user → Toggle Administrator ON
  - CLI: `sudo usermod -aG sudo username`, `sudo usermod -aG adm username`
- [ ] **Verify sudo group membership**:
  ```bash
  grep '^sudo:' /etc/group
  grep '^adm:' /etc/group
  ```
- [ ] **Check sudoers file**: `sudo visudo` or `cat /etc/sudoers`

### Disable Root Account
- [ ] **Lock root account**: `sudo passwd -l root`
- [ ] Verify: `sudo passwd -S root` (should show 'L' for locked)
- [ ] **Disable root login in SSH** (covered in SSH section)
- [ ] **Set root shell to nologin**: `sudo usermod -s /usr/sbin/nologin root`
- [ ] Verify root in `/etc/passwd` has `UID:GID = 0:0` ONLY

---

## 3️⃣ PASSWORD POLICIES & AUTHENTICATION (CRITICAL)

### ⚠️ INSTALL CRACKLIB FIRST (BEFORE PAM CHANGES)
```bash
sudo apt-get install libpam-cracklib libpam-pwquality -y
```

### Configure Password Aging in /etc/login.defs
- [ ] Edit file: `sudo gedit /etc/login.defs` or `gedit admin:///etc/login.defs`
- [ ] Set password maximum age:
  ```
  PASS_MAX_DAYS 90
  PASS_MAX_DAYS 30  # More strict
  ```
- [ ] Set password minimum age:
  ```
  PASS_MIN_DAYS 7
  PASS_MIN_DAYS 10  # More strict
  ```
- [ ] Set password warning:
  ```
  PASS_WARN_AGE 7
  PASS_WARN_AGE 14  # More lenient
  ```
- [ ] Set minimum password length:
  ```
  PASS_MIN_LEN 8
  ```
- [ ] Set login retry:
  ```
  LOGIN_RETRIES 3
  ```
- [ ] Set login timeout:
  ```
  LOGIN_TIMEOUT 60
  ```
- [ ] Enable fail logging:
  ```
  FAILLOG_ENAB YES
  LOG_UNKFAIL_ENAB YES
  SYSLOG_SU_ENAB YES
  SYSLOG_SG_ENAB YES
  ```
- [ ] Set default umask:
  ```
  UMASK 077
  ```
- [ ] Set user inactivity:
  ```
  INACTIVE 30
  ```

### Apply Password Aging to Existing Users
```bash
# For each user:
sudo chage -M 90 -m 7 -W 14 username
# Or for all users:
for user in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd); do
  sudo chage -M 90 -m 7 -W 14 $user
done
```
- [ ] Verify settings: `sudo chage -l username`

### Configure Password Complexity in /etc/pam.d/common-password
- [ ] Edit file: `sudo gedit /etc/pam.d/common-password` or `gedit admin:///etc/pam.d/common-password`

- [ ] **METHOD 1: Using pam_cracklib** (Older systems):
  ```
  password required pam_unix.so obscure sha512 remember=12 use_authtok
  password required pam_cracklib.so retry=3 minlen=13 difok=4 dcredit=-1 ucredit=-1 ocredit=-1 lcredit=-1 maxrepeat=3 reject_username
  ```

- [ ] **METHOD 2: Using pam_pwquality** (Newer systems - Ubuntu 20+):
  - Find line with `password requisite pam_pwquality.so`
  - Add/modify to:
  ```
  password requisite pam_pwquality.so retry=3 minlen=12 difok=3 ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1 maxrepeat=2 reject_username gecoscheck enforce_for_root
  ```

- [ ] **PASSWORD HISTORY** - Add to pam_unix line:
  ```
  password required pam_unix.so obscure sha512 remember=5 use_authtok minlen=8
  ```

**Parameter Meanings:**
- `retry=3` - 3 attempts to enter password
- `minlen=12` - Minimum 12 characters
- `difok=3` - At least 3 different characters from old password
- `dcredit=-1` - Require at least 1 digit
- `ucredit=-1` - Require at least 1 uppercase
- `lcredit=-1` - Require at least 1 lowercase
- `ocredit=-1` - Require at least 1 special character
- `maxrepeat=2` - No more than 2 repeating characters
- `reject_username` - Password can't contain username
- `gecoscheck` - Password can't contain GECOS field (real name)
- `remember=5` - Remember last 5 passwords

### Configure Account Lockout in /etc/pam.d/common-auth

- [ ] **METHOD 1: pam_tally2** (Older Ubuntu/Debian):
  - Add as FIRST LINE in `/etc/pam.d/common-auth`:
  ```
  auth required pam_tally2.so deny=5 audit unlock_time=1800 onerr=fail even_deny_root
  ```
  - Reset lockouts: `sudo pam_tally2 --reset --user username`
  - Check lockouts: `sudo pam_tally2 --user username`

- [ ] **METHOD 2: pam_faillock** (Ubuntu 20+, RHEL 7+):
  - Create faillock config:
  ```bash
  sudo touch /usr/share/pam-configs/faillock
  sudo gedit /usr/share/pam-configs/faillock
  ```
  - Add content:
  ```
  Name: Enforce failed login attempt counter
  Default: no
  Priority: 0
  Auth-Type: Primary
  Auth:
  [default=die] pam_faillock.so authfail
  sufficient pam_faillock.so authsucc
  ```
  
  - Create faillock_notify:
  ```bash
  sudo touch /usr/share/pam-configs/faillock_notify
  sudo gedit /usr/share/pam-configs/faillock_notify
  ```
  - Add content:
  ```
  Name: Notify on failed login attempts
  Default: no
  Priority: 1024
  Auth-Type: Primary
  Auth:
  requisite pam_faillock.so preauth silent deny=5 unlock_time=1800
  ```
  
  - Enable: `sudo pam-auth-update` (select both options)
  - Or manually add to `/etc/pam.d/common-auth`:
  ```
  auth required pam_faillock.so preauth silent audit deny=5 unlock_time=1800 even_deny_root
  auth [default=die] pam_faillock.so authfail audit deny=5 unlock_time=1800
  account required pam_faillock.so
  ```
  - Reset lockouts: `sudo faillock --reset --user username`
  - Check lockouts: `sudo faillock --user username`

### Disable Null Passwords
- [ ] Edit `/etc/pam.d/common-auth`:
  ```bash
  sudo gedit /etc/pam.d/common-auth
  ```
- [ ] Find line: `auth [success=2 default=ignore] pam_unix.so nullok`
- [ ] Remove `nullok` option
- [ ] Can change to `nullok_secure` for slightly more security, but removing is best

### Change All User Passwords
⚠️ **DO THIS AFTER SETTING PASSWORD POLICIES**

- [ ] **Change via GUI**:
  - Settings → Users → Select user → Password → Set password now
  
- [ ] **Change via CLI**:
  ```bash
  sudo passwd username
  # Enter strong password (12+ chars, uppercase, lowercase, digit, special)
  ```
  
- [ ] **Change all users at once**:
  ```bash
  for user in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd); do
    echo "Changing password for $user"
    sudo passwd $user
  done
  ```

- [ ] **Verify all passwords set**: `sudo passwd -a -S`
- [ ] **Check password status**: `sudo passwd -S username`

### Session Timeout
- [ ] Add to `/etc/profile` or `/etc/bash.bashrc`:
  ```bash
  export TMOUT=900  # 15 minutes
  readonly TMOUT
  export TMOUT
  ```
- [ ] Add to `/etc/security/limits.conf`:
  ```
  * hard maxlogins 3
  ```

---

## 4️⃣ SUDOERS CONFIGURATION

### Audit Sudoers File
- [ ] **Edit safely**: `sudo visudo` (NEVER edit directly)
- [ ] Check `/etc/sudoers` for:
  - Unauthorized users with sudo rights
  - `NOPASSWD` entries (REMOVE ALL)
  - `!authenticate` entries (REMOVE ALL)
  - Specific command access without password
  
- [ ] **Check sudoers.d directory**:
  ```bash
  ls -la /etc/sudoers.d/
  cat /etc/sudoers.d/*
  ```

### Secure Sudoers Configuration
- [ ] Remove `NOPASSWD` entries:
  - Change `user ALL=(ALL) NOPASSWD: ALL` to `user ALL=(ALL:ALL) ALL`
  
- [ ] Add sudo logging:
  ```
  Defaults logfile="/var/log/sudo.log"
  Defaults log_input, log_output
  ```
  
- [ ] Require password for sudo:
  ```
  Defaults timestamp_timeout=5
  ```
  
- [ ] Test sudo: `sudo -v` (should ask for password)

---

## 5️⃣ GROUP MANAGEMENT

### Audit Groups
- [ ] Check `/etc/group`: `cat /etc/group`
- [ ] Check sudo group: `grep '^sudo:' /etc/group`
- [ ] Check adm group: `grep '^adm:' /etc/group`
- [ ] Check for unauthorized group memberships

### Add Users to Groups (Per README)
- [ ] Add user to group: `sudo gpasswd -a username groupname`
- [ ] Alternative: `sudo usermod -aG groupname username`
- [ ] Remove from group: `sudo gpasswd -d username groupname`
- [ ] Verify: `groups username` or `id username`

### Remove Unauthorized Groups
- [ ] Delete group: `sudo groupdel groupname`
- [ ] Check no files owned by deleted group: `find / -gid GID 2>/dev/null`

---

## 6️⃣ SYSTEM UPDATES (HIGH PRIORITY)

### Update Package Lists
```bash
sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get dist-upgrade -y  # CAREFUL - can break services
```

### Update Specific Critical Packages
- [ ] Update kernel: Check in Software Updater
- [ ] Update OpenSSH: Look for "Secure shell (SSH) server" in Software Updater
- [ ] Update Firefox: Software Updater or `sudo apt-get install --only-upgrade firefox`
- [ ] Update Thunderbird: `sudo apt-get install --only-upgrade thunderbird`
- [ ] Update Apache: `sudo apt-get install --only-upgrade apache2`
- [ ] Update MySQL: `sudo apt-get install --only-upgrade mysql-server`
- [ ] Update PHP: `sudo apt-get install --only-upgrade php`
- [ ] Update bash (Shellshock): `sudo apt-get install --only-upgrade bash`
- [ ] Update sudo: `sudo apt-get install --only-upgrade sudo`

### Configure Automatic Updates
- [ ] **GUI Method**:
  - Settings → Software & Updates → Updates tab
  - Set "Automatically check for updates" to "Daily"
  - Set "When there are security updates" to "Download and install automatically"
  - Set "When there are other updates" to "Display weekly"
  
- [ ] **CLI Method - Install unattended-upgrades**:
  ```bash
  sudo apt-get install unattended-upgrades apt-listchanges -y
  sudo dpkg-reconfigure -plow unattended-upgrades
  ```
  
- [ ] **Configure unattended-upgrades**:
  ```bash
  sudo gedit /etc/apt/apt.conf.d/50unattended-upgrades
  ```
  - Ensure these are uncommented:
  ```
  Unattended-Upgrade::Allowed-Origins {
      "${distro_id}:${distro_codename}";
      "${distro_id}:${distro_codename}-security";
      "${distro_id}:${distro_codename}-updates";
  };
  Unattended-Upgrade::AutoFixInterruptedDpkg "true";
  Unattended-Upgrade::MinimalSteps "true";
  Unattended-Upgrade::Mail "root";
  Unattended-Upgrade::Automatic-Reboot "false";
  Unattended-Upgrade::Remove-Unused-Dependencies "true";
  ```

### Check for Updates
- [ ] **GUI**: Launch "Software Updater"
- [ ] **CLI**: `sudo apt-get update && apt list --upgradable`

---

## 7️⃣ FIREWALL CONFIGURATION (CRITICAL)

### Enable UFW (Uncomplicated Firewall)
```bash
sudo apt-get install ufw -y
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny forward
sudo ufw enable
```

- [ ] Check status: `sudo ufw status verbose`
- [ ] Enable at boot: `sudo systemctl enable ufw`

### Allow Required Services
**⚠️ CHECK README FOR REQUIRED SERVICES FIRST**

```bash
# SSH (if required)
sudo ufw allow 22/tcp
# Or custom SSH port:
sudo ufw allow 2222/tcp

# HTTP (if web server required)
sudo ufw allow 80/tcp

# HTTPS (if web server required)
sudo ufw allow 443/tcp

# MySQL (if database access needed)
sudo ufw allow 3306/tcp

# FTP (if required - NOT RECOMMENDED)
sudo ufw allow 21/tcp

# Allow from specific IP only
sudo ufw allow from 192.168.1.100 to any port 22
```

### Advanced UFW Rules
- [ ] Rate limit SSH: `sudo ufw limit 22/tcp`
- [ ] Allow specific subnet: `sudo ufw allow from 192.168.1.0/24`
- [ ] Deny specific IP: `sudo ufw deny from 192.168.1.50`
- [ ] Delete rule: `sudo ufw status numbered` then `sudo ufw delete [number]`
- [ ] Reset firewall: `sudo ufw reset` (careful!)

### Verify Firewall
```bash
sudo ufw status numbered
sudo iptables -L -n -v
```

---

## 8️⃣ NETWORK SECURITY & KERNEL HARDENING

### Configure /etc/sysctl.conf
```bash
sudo gedit /etc/sysctl.conf
# Or
gedit admin:///etc/sysctl.conf
```

Add/modify these settings:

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
kernel.yama.ptrace_scope = 1
kernel.kexec_load_disabled = 1

# Network core settings
net.core.rmem_max = 8388608
net.core.wmem_max = 8388608
net.core.netdev_max_backlog = 5000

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

# Disable IP forwarding (unless router)
net.ipv4.ip_forward = 0

# ICMP hardening
net.ipv4.icmp_echo_ignore_all = 0  # Set to 1 to ignore all pings
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.icmp_ignore_bogus_error_responses = 1

# SYN flood protection
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 5

# TCP/IP stack tuning
net.ipv4.tcp_timestamps = 0
net.ipv4.tcp_window_scaling = 1
net.ipv4.tcp_rmem = 10240 87380 12582912
net.ipv4.tcp_wmem = 10240 87380 12582912
net.ipv4.ip_local_port_range = 2000 65000

# IPv6 settings (disable if not needed)
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1

# If IPv6 needed, use these instead:
# net.ipv6.conf.default.router_solicitations = 0
# net.ipv6.conf.default.accept_ra_rtr_pref = 0
# net.ipv6.conf.default.accept_ra_pinfo = 0
# net.ipv6.conf.default.accept_ra_defrtr = 0
# net.ipv6.conf.default.autoconf = 0
# net.ipv6.conf.default.dad_transmits = 0
# net.ipv6.conf.default.max_addresses = 1
# net.ipv6.conf.all.accept_redirects = 0
# net.ipv6.conf.default.accept_redirects = 0
```

### Apply sysctl settings
```bash
sudo sysctl -p
sudo sysctl --system
```

### Verify settings
```bash
sudo sysctl -a | grep [parameter]
# Example:
sudo sysctl -a | grep tcp_syncookies
```

### Additional Network Hardening
- [ ] **Disable IPv6** (if not needed):
  ```bash
  echo 'blacklist ipv6' >> /etc/modprobe.d/blacklist
  echo "1" > /proc/sys/net/ipv6/conf/all/disable_ipv6
  ```

- [ ] **Prevent IP spoofing in /etc/host.conf**:
  ```bash
  echo 'nospoof on' | sudo tee -a /etc/host.conf
  ```

---

## 9️⃣ SSH HARDENING (IF REQUIRED)

**⚠️ SSH MAY BE A CRITICAL SERVICE - CHECK README FIRST**

### Edit SSH Configuration
```bash
sudo gedit /etc/ssh/sshd_config
# Or
gedit admin:///etc/ssh/sshd_config
```

### Essential SSH Hardening
```bash
# Change default port (optional but recommended)
Port 2222

# Listen on specific IP only (optional)
ListenAddress 192.168.1.10

# Use only SSH Protocol 2
Protocol 2

# Disable root login
PermitRootLogin no

# Disable empty passwords
PermitEmptyPasswords no

# Disable password authentication (use keys only - CAREFUL)
PasswordAuthentication yes  # Set to 'no' only if using keys

# Enable public key authentication
PubkeyAuthentication yes

# Disable challenge-response
ChallengeResponseAuthentication no

# Disable X11 forwarding
X11Forwarding no

# Disable port forwarding
AllowTcpForwarding no
AllowStreamLocalForwarding no
GatewayPorts no
PermitTunnel no

# Set client alive interval
ClientAliveInterval 300
ClientAliveCountMax 0

# Maximum authentication tries
MaxAuthTries 3
MaxStartups 10:30:60

# Login grace time
LoginGraceTime 60

# Disable host-based authentication
HostbasedAuthentication no
IgnoreRhosts yes

# Use PAM
UsePAM yes

# Log level
LogLevel VERBOSE

# Privilege separation
UsePrivilegeSeparation sandbox

# Strict modes
StrictModes yes

# Limit users (optional)
AllowUsers username1 username2
# Or limit by group:
AllowGroups ssh-users

# Deny users
DenyUsers baduser1 baduser2

# Banner
Banner /etc/issue.net
```

### Test and Restart SSH
```bash
# Test configuration
sudo sshd -t

# If no errors, restart
sudo systemctl restart sshd
sudo systemctl restart ssh
```

### Secure SSH Keys (If Using)
- [ ] Check authorized_keys for all users:
  ```bash
  find /home -name authorized_keys -exec cat {} \;
  sudo cat /root/.ssh/authorized_keys
  ```
- [ ] Remove unauthorized SSH keys
- [ ] Set proper permissions:
  ```bash
  chmod 700 ~/.ssh
  chmod 600 ~/.ssh/authorized_keys
  ```

---

## 🔟 SERVICE MANAGEMENT

### List All Running Services
```bash
sudo systemctl list-units --type=service --state=running
sudo systemctl list-units --type=service --state=active
service --status-all
sudo systemctl list-unit-files --type=service --state=enabled
```

### Check for Unauthorized Services
**⚠️ ALWAYS CHECK README FOR REQUIRED SERVICES**

### Disable/Remove Dangerous Services

#### MEGA BAD (Remove Immediately)
```bash
# Telnet
sudo systemctl stop telnetd; sudo systemctl disable telnetd
sudo apt-get remove --purge telnet telnetd -y

# R-services (rsh, rlogin, etc.)
sudo apt-get remove --purge rsh-client rsh-server -y

# TFTP
sudo systemctl stop tftpd-hpa; sudo systemctl disable tftpd-hpa
sudo apt-get remove --purge tftpd-hpa -y

# Finger
sudo apt-get remove --purge fingerd -y
```

#### Potentially Unwanted Services (Check README First)
```bash
# FTP (insecure)
sudo systemctl stop vsftpd; sudo systemctl disable vsftpd
sudo apt-get remove --purge vsftpd proftpd pure-ftpd -y

# Samba (file sharing)
sudo systemctl stop smbd nmbd; sudo systemctl disable smbd nmbd
sudo apt-get remove --purge samba samba-common smbclient -y

# NFS
sudo systemctl stop nfs-server; sudo systemctl disable nfs-server
sudo apt-get remove --purge nfs-kernel-server nfs-common -y

# Nginx (web server)
sudo systemctl stop nginx; sudo systemctl disable nginx
sudo apt-get remove --purge nginx nginx-common -y

# Apache (web server)
sudo systemctl stop apache2; sudo systemctl disable apache2
sudo apt-get remove --purge apache2 apache2-utils -y

# MySQL/MariaDB
sudo systemctl stop mysql; sudo systemctl disable mysql
sudo apt-get remove --purge mysql-server mysql-client -y

# PostgreSQL
sudo systemctl stop postgresql; sudo systemctl disable postgresql
sudo apt-get remove --purge postgresql postgresql-contrib -y

# Postfix/Sendmail (mail)
sudo systemctl stop postfix; sudo systemctl disable postfix
sudo apt-get remove --purge postfix sendmail -y

# Dovecot (mail)
sudo systemctl stop dovecot; sudo systemctl disable dovecot
sudo apt-get remove --purge dovecot-core -y

# BIND9 (DNS)
sudo systemctl stop bind9; sudo systemctl disable bind9
sudo apt-get remove --purge bind9 -y

# SNMP
sudo systemctl stop snmpd; sudo systemctl disable snmpd
sudo apt-get remove --purge snmp snmpd -y

# Avahi (zero-conf)
sudo systemctl stop avahi-daemon; sudo systemctl disable avahi-daemon
sudo apt-get remove --purge avahi-daemon avahi-utils -y

# CUPS (printing)
sudo systemctl stop cups; sudo systemctl disable cups
sudo apt-get remove --purge cups cups-client -y

# Bluetooth
sudo systemctl stop bluetooth; sudo systemctl disable bluetooth

# Xinetd
sudo systemctl stop xinetd; sudo systemctl disable xinetd
sudo apt-get remove --purge xinetd -y

# VNC servers
sudo apt-get remove --purge tightvncserver x11vnc vnc4server -y

# Remote desktop
sudo apt-get remove --purge xrdp -y
```

### Check Listening Ports
```bash
sudo ss -tulpn
sudo netstat -tulpn
sudo lsof -i -n -P
```

### Investigate Suspicious Ports
```bash
# Find what's using a port
sudo lsof -i :PORT_NUMBER
sudo ss -tulpn | grep :PORT

# Find the binary
whereis PROGRAM_NAME

# Find owning package
dpkg -S /path/to/binary

# If no package owns it - SUSPICIOUS!
```

---

## 1️⃣1️⃣ PROHIBITED SOFTWARE REMOVAL

### Hacking Tools (HIGH PRIORITY)
```bash
# Password crackers
sudo apt-get remove --purge john john-the-ripper ophcrack hydra medusa truecrack -y

# Network scanners (CHECK README - nmap may be required!)
sudo apt-get remove --purge nmap zenmap nikto -y

# Packet sniffers (CHECK README - may be required!)
sudo apt-get remove --purge wireshark tshark tcpdump -y

# Wireless tools
sudo apt-get remove --purge aircrack-ng kismet -y

# Network tools
sudo apt-get remove --purge netcat netcat-traditional netcat-openbsd nc cryptcat -y

# Exploitation frameworks
sudo apt-get remove --purge metasploit-framework armitage -y

# Web testing
sudo apt-get remove --purge burpsuite sqlmap -y

# Other hacking tools
sudo apt-get remove --purge ettercap maltego armitage beef-xss -y
```

### P2P & File Sharing
```bash
sudo apt-get remove --purge transmission transmission-gtk transmission-cli -y
sudo apt-get remove --purge deluge deluge-gtk -y
sudo apt-get remove --purge vuze frostwire limewire -y
sudo apt-get remove --purge bittorrent ktorrent qbittorrent -y
sudo apt-get remove --purge amule -y
```

### Games
```bash
sudo apt-get remove --purge *games* -y
sudo apt-get remove --purge gnome-games kdegames -y
sudo apt-get remove --purge aisleriot mahjongg mines quadrapassel -y
sudo apt-get remove --purge solitaire gnome-mahjongg gnome-mines -y
sudo apt-get remove --purge freeciv minetest minetest-server -y
sudo apt-get remove --purge 0ad supertux supertuxkart -y
sudo apt-get remove --purge steam -y
```

### Remote Access (Check README)
```bash
sudo apt-get remove --purge tightvncserver x11vnc vnc4server -y
sudo apt-get remove --purge teamviewer anydesk -y
sudo apt-get remove --purge xrdp -y
```

### Check Installed Packages
```bash
# List all installed packages
dpkg -l | less
apt list --installed | less

# Search for specific package
dpkg -l | grep -i packagename

# Check package details
apt-cache policy packagename

# Find recently installed packages
grep "install" /var/log/dpkg.log | tail -50
```

### Find and Remove Unauthorized Packages
```bash
# Find packages installed in last 30 days
find /var/lib/dpkg/info -name "*.list" -mtime -30

# Check for suspicious package names
dpkg -l | grep -E "hack|crack|exploit|bruteforce"
```

---

## 1️⃣2️⃣ PROHIBITED MEDIA FILES

### Find Media Files
```bash
# Find music files
sudo find /home -type f \( -name "*.mp3" -o -name "*.wav" -o -name "*.flac" -o -name "*.ogg" -o -name "*.m4a" -o -name "*.aac" \) 2>/dev/null

# Find video files
sudo find /home -type f \( -name "*.mp4" -o -name "*.avi" -o -name "*.mkv" -o -name "*.mov" -o -name "*.wmv" -o -name "*.flv" \) 2>/dev/null

# Find image files
sudo find /home -type f \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" -o -name "*.gif" -o -name "*.bmp" \) 2>/dev/null

# Use locate (faster)
locate '*.mp3'
locate '*.mp4'
locate '*.avi'
```

### Remove Prohibited Files
**⚠️ CHECK README - Some files may be work-related!**

```bash
# Remove music files
sudo rm /home/username/Music/*.mp3
sudo rm -r /home/username/Downloads/music_folder

# Remove videos
sudo rm /home/username/Videos/*.mp4

# Remove images
sudo rm /home/username/Pictures/inappropriate_image.jpg
```

### Check Common Locations
- [ ] `/home/*/Music/`
- [ ] `/home/*/Videos/`
- [ ] `/home/*/Pictures/`
- [ ] `/home/*/Downloads/`
- [ ] `/home/*/Desktop/`
- [ ] `/home/*/Documents/`
- [ ] `/tmp/`
- [ ] `/var/tmp/`

### Find Large Files
```bash
# Files over 100MB
sudo find / -type f -size +100M 2>/dev/null

# Top 20 largest files
sudo find / -type f -exec du -h {} + 2>/dev/null | sort -rh | head -20
```

---

## 1️⃣3️⃣ BACKDOOR DETECTION & REMOVAL (CRITICAL)

### SSH Backdoors
```bash
# Check authorized_keys for all users
find /home -name authorized_keys -exec cat {} \; 2>/dev/null
sudo cat /root/.ssh/authorized_keys 2>/dev/null

# Check SSH config for backdoors
sudo cat /etc/ssh/sshd_config | grep -v "^#" | grep -v "^$"

# Look for SSH wrappers
ls -la /usr/sbin/sshd
ls -la /usr/bin/ssh
```

### Hidden UID 0 Users
```bash
# Find all UID 0 accounts (ONLY ROOT SHOULD HAVE UID 0!)
awk -F: '($3 == "0") {print}' /etc/passwd

# Check for malformed entries
awk -F: 'NF != 7 {print "Malformed: " $0}' /etc/passwd
```

### Listening Ports & Network Backdoors
```bash
# Check all listening ports
sudo ss -tulpn
sudo netstat -tulpn

# Check established connections
sudo netstat -antp | grep ESTABLISHED

# Find suspicious connections
sudo lsof -i -n -P | grep LISTEN
```

### SUID/SGID Backdoors
```bash
# Find SUID files
sudo find / -type f -perm -4000 2>/dev/null

# Find SGID files
sudo find / -type f -perm -2000 2>/dev/null

# Find both SUID and SGID
sudo find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null

# Find recently modified SUID files (last 7 days)
sudo find / -type f -perm -4000 -mtime -7 2>/dev/null

# Find hidden SUID files
sudo find / -type f -perm -4000 -name ".*" 2>/dev/null
```

**Legitimate SUID files typically include:**
- `/bin/su`
- `/bin/sudo`
- `/usr/bin/passwd`
- `/bin/mount`, `/bin/umount`
- `/bin/ping`, `/bin/ping6`
- `/usr/bin/chfn`, `/usr/bin/chsh`
- `/usr/bin/newgrp`
- `/usr/bin/gpasswd`

**Suspicious SUID files:**
- `.root_shell`, `...`, `.bash`, `.sh`
- Files in `/tmp`, `/var/tmp`, `/dev/shm`
- Unusual names in user directories

```bash
# Remove SUID bit
sudo chmod u-s /path/to/suspicious/file
```

### Cron & Scheduled Task Backdoors
```bash
# Check system crontab
sudo cat /etc/crontab

# Check user crontabs
for user in $(cut -f1 -d: /etc/passwd); do 
  echo "=== $user ===" 
  sudo crontab -u $user -l 2>/dev/null
done

# Check cron directories
ls -la /etc/cron.d/
ls -la /etc/cron.hourly/
ls -la /etc/cron.daily/
ls -la /etc/cron.weekly/
ls -la /etc/cron.monthly/
cat /etc/cron.d/*
cat /etc/cron.hourly/*

# Check at jobs
sudo atq
sudo at -c JOB_NUMBER

# Check systemd timers
systemctl list-timers --all
```

### Startup Script Backdoors
```bash
# Check rc.local (should only contain "exit 0")
cat /etc/rc.local

# Clear if needed
echo "exit 0" | sudo tee /etc/rc.local

# Check systemd services
sudo systemctl list-unit-files --type=service --state=enabled

# Check for suspicious services
find /lib/systemd/system -type f -name "*.service" -mtime -7

# Check init.d scripts
ls -la /etc/init.d/
cat /etc/init.d/*

# Check profile scripts
cat /etc/profile
cat /etc/bash.bashrc
cat /etc/profile.d/*

# Check user bashrc files
find /home -name ".bashrc" -exec cat {} \;
find /home -name ".bash_profile" -exec cat {} \;
find /home -name ".profile" -exec cat {} \;
```

### File-Based Backdoors
```bash
# Check /etc/hosts for malicious redirects
cat /etc/hosts

# Check for PHP backdoors (if web server present)
sudo find /var/www -name "*.php" -exec grep -l "eval\|base64_decode\|system\|exec\|shell_exec\|passthru" {} \;

# Check for recently modified web files
sudo find /var/www -type f -mtime -7 -ls

# Check LD_PRELOAD injection
cat /etc/ld.so.preload

# Should be empty or not exist!
```

### Process Backdoors
```bash
# Check for suspicious processes
ps aux | grep -v "\[" | less
ps -ef | less
top
htop

# Check for keyloggers
ps aux | grep -E "lkl|uberkey|THC-vlogger|PyKeylogger|logkeys"

# Kill suspicious process
sudo kill -9 PID
sudo killall -9 process_name
```

### Rootkit Detection
```bash
# Install rootkit hunters
sudo apt-get install chkrootkit rkhunter -y

# Run chkrootkit
sudo chkrootkit -q

# Update and run rkhunter
sudo rkhunter --update
sudo rkhunter --propupd
sudo rkhunter --check --skip-keypress
sudo rkhunter -c --enable all --disable none

# Check rkhunter log
grep -E 'warning|suggestion' /var/log/rkhunter.log
```

### Netcat Backdoor (Common)
```bash
# Check for netcat listening
sudo ss -tulpn | grep nc
sudo lsof -i | grep nc

# Find netcat binary
which nc
which netcat
whereis nc

# Remove netcat backdoor
sudo pkill -f nc.traditional
sudo pkill -f netcat
sudo rm /usr/bin/nc.traditional
sudo apt-get remove --purge netcat-traditional -y
```

---

## 1️⃣4️⃣ MALWARE & VIRUS SCANNING

### Install Antivirus Tools
```bash
# ClamAV
sudo apt-get install clamav clamav-daemon -y

# ClamTK (GUI)
sudo apt-get install clamtk -y

# Update virus definitions
sudo systemctl stop clamav-freshclam
sudo freshclam
sudo systemctl start clamav-freshclam
```

### Run Virus Scans
```bash
# Quick scan of home directories
sudo clamscan -r -i /home

# Full system scan (takes time!)
sudo clamscan -r -i /

# Scan and remove infected files
sudo clamscan -r -i --remove /home

# Scan with progress
sudo clamscan -r -i --bell /home | tee scan_results.txt
```

### Run ClamTK (GUI)
- Launch from Applications
- Update signatures
- Run scan on /home or entire system
- **May get points that CLI scan doesn't!**

### Check Scan Results
```bash
# View ClamAV log
sudo cat /var/log/clamav/clamav.log

# Search for infections
grep FOUND /var/log/clamav/clamav.log
```

---

## 1️⃣5️⃣ FILE PERMISSIONS & OWNERSHIP

### Critical System Files
```bash
# /etc/passwd
sudo chmod 644 /etc/passwd
sudo chown root:root /etc/passwd

# /etc/shadow
sudo chmod 640 /etc/shadow
sudo chmod 000 /etc/shadow  # Most secure
sudo chown root:shadow /etc/shadow

# /etc/group
sudo chmod 644 /etc/group
sudo chown root:root /etc/group

# /etc/gshadow
sudo chmod 640 /etc/gshadow
sudo chown root:shadow /etc/gshadow

# /etc/sudoers
sudo chmod 440 /etc/sudoers
sudo chown root:root /etc/sudoers

# SSH config
sudo chmod 644 /etc/ssh/sshd_config
sudo chmod 600 /etc/ssh/sshd_config  # More secure
sudo chown root:root /etc/ssh/sshd_config

# SSH private keys
sudo chmod 600 /etc/ssh/ssh_host_*_key
sudo chmod 644 /etc/ssh/ssh_host_*_key.pub

# /boot directory
sudo chmod 700 /boot
sudo chown root:root /boot

# GRUB config
sudo chmod 600 /boot/grub/grub.cfg
sudo chown root:root /boot/grub/grub.cfg
```

### Cron Permissions
```bash
sudo chmod 600 /etc/crontab
sudo chmod 700 /etc/cron.d
sudo chmod 700 /etc/cron.daily
sudo chmod 700 /etc/cron.hourly
sudo chmod 700 /etc/cron.monthly
sudo chmod 700 /etc/cron.weekly
```

### Log File Permissions
```bash
# Make logs read-only
sudo chmod -R 444 /var/log
# Or individual files
sudo chmod 640 /var/log/auth.log
sudo chmod 640 /var/log/syslog
```

### Home Directory Permissions
```bash
# Secure all home directories
for user in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd); do
  [ -d /home/${user} ] && sudo chmod -R 750 /home/${user}
done

# Set proper ownership
for user in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd); do
  [ -d /home/${user} ] && sudo chown -R ${user}:${user} /home/${user}
done
```

### World-Writable Files
```bash
# Find world-writable files
sudo find / -xdev -type f -perm -002 -ls 2>/dev/null

# Find world-writable directories
sudo find / -xdev -type d -perm -002 -ls 2>/dev/null

# Fix world-writable files (review first!)
sudo find / -xdev -type f -perm -002 -exec chmod o-w {} \;

# Add sticky bit to world-writable directories
sudo chmod +t /tmp
sudo chmod 1777 /tmp
```

### Find No-Owner Files
```bash
# Files with no user owner
sudo find / -xdev -nouser -ls 2>/dev/null

# Files with no group owner
sudo find / -xdev -nogroup -ls 2>/dev/null
```

### Check Permissions
```bash
ls -la /etc/passwd
ls -la /etc/shadow
ls -la /etc/group
ls -la /etc/sudoers
ls -ld /tmp
```

---

## 1️⃣6️⃣ LOGGING & AUDITING

### Enable and Configure Rsyslog
```bash
# Check if running
sudo systemctl status rsyslog

# Enable and start
sudo systemctl enable rsyslog
sudo systemctl start rsyslog

# Check logs
ls -la /var/log/
```

### Install and Configure Auditd
```bash
# Install
sudo apt-get install auditd audispd-plugins -y

# Enable
sudo systemctl enable auditd
sudo systemctl start auditd

# Check status
sudo systemctl status auditd
sudo auditctl -l
```

### Configure Audit Rules
```bash
sudo gedit /etc/audit/rules.d/audit.rules
```

Add monitoring rules:
```bash
# Monitor /etc/passwd changes
-w /etc/passwd -p wa -k passwd_changes

# Monitor /etc/shadow changes
-w /etc/shadow -p wa -k shadow_changes

# Monitor sudoers changes
-w /etc/sudoers -p wa -k sudoers_changes
-w /etc/sudoers.d/ -p wa -k sudoers_changes

# Monitor login/logout
-w /var/log/lastlog -p wa -k logins

# Monitor network configuration
-w /etc/hosts -p wa -k network_changes
-w /etc/network/ -p wa -k network_changes

# System startup scripts
-w /etc/init.d/ -p wa -k init_changes
-w /etc/systemd/ -p wa -k systemd_changes

# Monitor user actions (EXEC logs)
-a exit,always -F arch=b64 -F euid=0 -S execve -k root_commands
-a exit,always -F arch=b32 -F euid=0 -S execve -k root_commands
```

### Reload audit rules
```bash
sudo augenrules --load
sudo systemctl restart auditd
```

### Install Log Monitoring Tools
```bash
# Logwatch - daily log summaries
sudo apt-get install logwatch -y

# Configure logwatch
sudo gedit /etc/logwatch/conf/logwatch.conf

# Run logwatch
sudo logwatch --detail High --mailto root --service all
```

### Install Fail2ban
```bash
# Install
sudo apt-get install fail2ban -y

# Enable
sudo systemctl enable fail2ban
sudo systemctl start fail2ban

# Configure
sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local
sudo gedit /etc/fail2ban/jail.local
```

Configure fail2ban settings:
```bash
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 5
destemail = root@localhost

[sshd]
enabled = true
port = 22
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
```

```bash
# Restart fail2ban
sudo systemctl restart fail2ban

# Check status
sudo fail2ban-client status
sudo fail2ban-client status sshd
```

### Review Logs
```bash
# Authentication logs
sudo cat /var/log/auth.log
sudo tail -f /var/log/auth.log
grep "Failed password" /var/log/auth.log

# System logs
sudo cat /var/log/syslog
sudo tail -f /var/log/syslog

# Daemon logs
sudo cat /var/log/daemon.log

# Kernel logs
sudo cat /var/log/kern.log
dmesg | less

# Boot logs
sudo cat /var/log/boot.log

# Apache logs (if applicable)
sudo cat /var/log/apache2/access.log
sudo cat /var/log/apache2/error.log

# MySQL logs (if applicable)
sudo cat /var/log/mysql/error.log

# Search for specific events
grep -i "failed" /var/log/auth.log
grep -i "error" /var/log/syslog
grep -i "warning" /var/log/syslog
```

---

## 1️⃣7️⃣ SECURE CRITICAL SERVICES (IF REQUIRED)

### Apache/HTTP Security (If Required)

**Edit /etc/apache2/apache2.conf:**
```bash
sudo gedit /etc/apache2/apache2.conf
```

```apache
# Hide version information
ServerTokens Prod
ServerSignature Off

# Run under own user
User apache
Group apache

# Disable directory listing
<Directory /var/www/html>
    Options -Indexes
    AllowOverride None
    Order Allow,Deny
    Allow from all
</Directory>

# Restrict root access
<Directory />
    Options -Indexes
    AllowOverride None
    Order Deny,Allow
    Deny from all
</Directory>

# Lower timeout
Timeout 45

# Limit request size
LimitRequestBody 1048576

# Disable unnecessary modules
# a2dismod autoindex
# a2dismod status
```

```bash
# Restart Apache
sudo systemctl restart apache2

# Check Apache config
sudo apache2ctl -t
```

### MySQL/MariaDB Security (If Required)

```bash
# Run security script
sudo mysql_secure_installation
```

Answer prompts:
- Set root password: YES
- Remove anonymous users: YES
- Disallow root login remotely: YES
- Remove test database: YES
- Reload privilege tables: YES

**Edit /etc/mysql/my.cnf or /etc/mysql/mysql.conf.d/mysqld.cnf:**
```bash
sudo gedit /etc/mysql/my.cnf
```

```ini
[mysqld]
# Bind to localhost only
bind-address = 127.0.0.1

# Disable LOCAL INFILE
local-infile = 0

# Set strict mode
sql_mode = STRICT_ALL_TABLES

# Disable symbolic links
symbolic-links = 0

# Log errors
log_error = /var/log/mysql/error.log

# Disable remote root
skip-networking
```

```bash
# Restart MySQL
sudo systemctl restart mysql

# Create app-specific user (not root)
sudo mysql -u root -p

mysql> CREATE USER 'appuser'@'localhost' IDENTIFIED BY 'StrongP@ssw0rd!';
mysql> GRANT SELECT,INSERT,UPDATE,DELETE ON database.* TO 'appuser'@'localhost';
mysql> FLUSH PRIVILEGES;
mysql> EXIT;
```

### FTP Security (If Required - vsftpd)

**Edit /etc/vsftpd.conf:**
```bash
sudo gedit /etc/vsftpd.conf
```

```ini
# Disable anonymous FTP
anonymous_enable=NO
anon_upload_enable=NO
anon_mkdir_write_enable=NO

# Enable local users
local_enable=YES

# Enable write
write_enable=YES

# Chroot local users
chroot_local_user=YES
allow_writeable_chroot=YES

# Limit access
userlist_enable=YES
userlist_file=/etc/vsftpd.user_list
userlist_deny=NO

# Security options
hide_ids=YES
use_localtime=YES

# Logging
xferlog_enable=YES
xferlog_file=/var/log/vsftpd.log

# Passive mode (for firewall)
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=50000

# SSL/TLS (recommended)
ssl_enable=YES
allow_anon_ssl=NO
force_local_data_ssl=YES
force_local_logins_ssl=YES
ssl_tlsv1=YES
ssl_sslv2=NO
ssl_sslv3=NO
```

```bash
# Restart vsftpd
sudo systemctl restart vsftpd
```

### PHP Security (If Required)

**Edit /etc/php/7.4/apache2/php.ini** (version may vary):
```bash
sudo gedit /etc/php/7.4/apache2/php.ini
```

```ini
# Disable information leakage
expose_php = Off

# Disable dangerous functions
disable_functions = exec,shell_exec,passthru,system,popen,curl_exec,curl_multi_exec,parse_ini_file,show_source,proc_open,pcntl_exec

# Disable remote code execution
allow_url_fopen = Off
allow_url_include = Off

# Set resource limits
upload_max_filesize = 2M
post_max_size = 8M
max_execution_time = 30
max_input_time = 60
memory_limit = 128M

# Error handling
display_errors = Off
log_errors = On
error_log = /var/log/php_errors.log

# Session security
session.cookie_httponly = 1
session.use_strict_mode = 1
session.cookie_secure = 1

# Open basedir restriction
open_basedir = /var/www/html:/tmp
```

```bash
# Restart Apache
sudo systemctl restart apache2
```

---

## 1️⃣8️⃣ DESKTOP ENVIRONMENT SECURITY

### GUI Security Settings

**Disable Guest Account:**
- Settings → Users → Unlock → Turn off "Allow Guest Sessions"

**Or edit lightdm config:**
```bash
sudo gedit /etc/lightdm/lightdm.conf
# Or
sudo gedit /usr/share/lightdm/lightdm.conf.d/50-ubuntu.conf
```

Add:
```ini
[SeatDefaults]
allow-guest=false
greeter-hide-users=true
greeter-show-manual-login=true
autologin-user=none
```

**For GDM3:**
```bash
sudo gedit /etc/gdm3/greeter.dconf-defaults
```

Add:
```ini
[org/gnome/login-screen]
disable-user-list=true
```

### Screen Lock Settings
- Settings → Privacy → Screen Lock
  - Enable "Automatic Screen Lock"
  - Set "Lock screen after" to 5 minutes
  - Enable "Lock screen when suspended"
  - Show notifications when locked: OFF

### Disable Screen Sharing
- Settings → Sharing → Screen Sharing: OFF
- Settings → Sharing → Remote Login: OFF (unless SSH required)

### Browser Security

**Firefox:**
- Open Settings/Preferences
- Privacy & Security:
  - Enhanced Tracking Protection: Strict
  - Send websites "Do Not Track": Always
  - HTTPS-Only Mode: Enable in all windows
  - Block dangerous and deceptive content: Enabled
  - Block dangerous downloads: Enabled
  - Warn about unwanted and uncommon software: Enabled
- Search:
  - Default search engine: Google (or DuckDuckGo)
- Extensions (install):
  - HTTPS Everywhere
  - NoScript (or uBlock Origin)
  - Privacy Badger

**Check for malicious extensions:**
- Remove any suspicious add-ons

**Chrome/Chromium:**
- Settings → Privacy and security
  - Safe Browsing: Enhanced protection
  - Use secure DNS: Enabled
- Extensions:
  - HTTPS Everywhere
  - Privacy Badger

---

## 1️⃣9️⃣ ADDITIONAL HARDENING

### Disable Core Dumps
```bash
# Edit limits.conf
sudo gedit /etc/security/limits.conf
```

Add:
```bash
* hard core 0
```

```bash
# Edit sysctl.conf
sudo gedit /etc/sysctl.conf
```

Add:
```bash
fs.suid_dumpable = 0
```

```bash
# Apply
sudo sysctl -p
```

### Set Secure Umask
```bash
# Edit /etc/profile
sudo gedit /etc/profile
```

Add:
```bash
umask 027
```

```bash
# Edit /etc/bash.bashrc
sudo gedit /etc/bash.bashrc
```

Add:
```bash
umask 027
```

### Disable USB Storage
```bash
echo "blacklist usb-storage" | sudo tee -a /etc/modprobe.d/blacklist.conf
echo "install usb-storage /bin/true" | sudo tee -a /etc/modprobe.d/disable-usb-storage.conf
sudo update-initramfs -u
```

### Disable Firewire/Thunderbolt
```bash
echo "blacklist firewire-core" | sudo tee -a /etc/modprobe.d/firewire.conf
echo "blacklist thunderbolt" | sudo tee -a /etc/modprobe.d/thunderbolt.conf
```

### Configure Login Banner
```bash
# Message of the day
sudo gedit /etc/motd
```

Add warning message:
```
AUTHORIZED ACCESS ONLY
Unauthorized access is prohibited and will be prosecuted.
All activities are monitored and logged.
```

```bash
# Issue (pre-login)
sudo gedit /etc/issue
sudo gedit /etc/issue.net
```

Add same warning.

### Set GRUB Password (Advanced)
```bash
# Generate password hash
grub-mkpasswd-pbkdf2

# Edit GRUB config
sudo gedit /etc/grub.d/40_custom
```

Add:
```bash
set superusers="admin"
password_pbkdf2 admin [hash_from_above]
```

```bash
# Update GRUB
sudo update-grub
```

### AppArmor/SELinux

**AppArmor (Ubuntu/Debian):**
```bash
# Install
sudo apt-get install apparmor apparmor-profiles apparmor-utils apparmor-profiles-extra -y

# Check status
sudo aa-status

# Enable AppArmor
sudo systemctl enable apparmor
sudo systemctl start apparmor

# Set profiles to enforce mode
sudo aa-enforce /etc/apparmor.d/*

# Or individual profiles
sudo aa-enforce /etc/apparmor.d/usr.bin.firefox
```

**SELinux (RHEL/CentOS):**
```bash
# Check status
sestatus

# Set to enforcing
sudo setenforce 1

# Make permanent
sudo gedit /etc/selinux/config
# Set: SELINUX=enforcing
```

---

## 2️⃣0️⃣ VERIFICATION & TESTING

### Run Security Audits

**Install and run Lynis:**
```bash
cd /usr/local
sudo git clone https://github.com/CISOfy/lynis
sudo chown -R 0:0 /usr/local/lynis
cd /usr/local/lynis
sudo ./lynis audit system

# Check results
grep -E 'warning|suggestion' /var/log/lynis-report.dat
```

**Run debsums (verify package integrity):**
```bash
sudo apt-get install debsums -y
sudo debsums -c  # Show only mismatches
sudo debsums -a  # Check all
```

### Test System Functionality
- [ ] Verify authorized users can log in
- [ ] Verify sudo works: `sudo -v`
- [ ] Verify required services are running: `sudo systemctl status SERVICE`
- [ ] Test network connectivity: `ping google.com`
- [ ] Test web server (if required): Open browser to localhost
- [ ] Test database (if required): `sudo mysql -u root -p`
- [ ] Test SSH (if required): Try SSH from another terminal

### Run Scoring Report
- [ ] Click "Scoring Report" on desktop
- [ ] Review points earned
- [ ] Check for penalties
- [ ] Note areas for improvement

---

## 2️⃣1️⃣ FINAL CHECKLIST

### Documentation
- [ ] Save command history: `history > ~/cyber_work/history.txt`
- [ ] Document all changes made
- [ ] Note any uncertainties or issues
- [ ] List all forensics question answers

### Final Verification
- [ ] Re-read README one last time
- [ ] Verify all authorized users present
- [ ] Verify all authorized admins have sudo
- [ ] Verify all unauthorized users removed
- [ ] Verify all passwords changed
- [ ] Verify firewall enabled
- [ ] Verify required services running
- [ ] Verify prohibited software removed
- [ ] Verify prohibited files removed
- [ ] Run final security scans
- [ ] Run Scoring Report

---

## 🎯 POINT-SCORING QUICK REFERENCE

### High-Value Quick Wins (15-30 minutes)
1. **Forensics Questions** (6-12 pts each)
2. **Remove unauthorized users** (2-6 pts each)
3. **Remove admin rights from unauthorized** (2-6 pts each)
4. **Change weak passwords** (2-6 pts each)
5. **Password policies configured** (3-7 pts each setting)
6. **Enable firewall** (5-6 pts)
7. **Disable root login** (5-6 pts)
8. **Remove prohibited software** (2-6 pts each)
9. **Remove prohibited files** (4-6 pts)
10. **Enable automatic updates** (5-6 pts)

### Medium-Value Items (30-60 minutes)
11. **SSH hardening** (5-6 pts)
12. **Update critical packages** (4-6 pts each)
13. **Configure account lockout** (3-6 pts)
14. **Minimum password length** (3-4 pts)
15. **Password aging** (3-4 pts)
16. **Disable null passwords** (3-6 pts)
17. **Disable unnecessary services** (4-6 pts each)
18. **Secure file permissions** (5 pts each)
19. **Add users to required groups** (5-8 pts)
20. **Install required software** (5 pts each)

### Advanced Items (60-120 minutes)
21. **Kernel hardening (sysctl)** (4-5 pts each setting)
22. **Remove backdoors** (5-10 pts)
23. **Run malware scans** (varies)
24. **Configure auditd** (varies)
25. **Secure critical services** (varies)
26. **AppArmor/SELinux** (varies)
27. **Configure fail2ban** (varies)
28. **Advanced SSH hardening** (varies)
29. **SUID/SGID audit** (varies)
30. **Log monitoring setup** (varies)

---

## 🚨 COMMON PENALTIES (AVOID THESE!)

### Critical Services Disabled/Removed (-5 pts each)
- [ ] OpenSSH (if listed as critical service)
- [ ] Apache (if listed as required)
- [ ] MySQL/MariaDB (if listed as required)
- [ ] Specific services mentioned in README

### Required Software Removed (-5 pts each)
- [ ] Firefox (often required)
- [ ] Thunderbird (often required)
- [ ] Perl (often required)
- [ ] Python (often required)
- [ ] Any software explicitly listed in README

### Breaking Sudo Access
- [ ] Locked yourself out by misconfiguring PAM
- [ ] Removed sudo package
- [ ] Broke sudoers file (use visudo!)

### Breaking Required Services
- [ ] Misconfigured SSH and can't reconnect
- [ ] Broke Apache config
- [ ] Removed required packages

---

## 📋 ADVANCED TECHNIQUES & TIPS

### Efficient File Searching
```bash
# Find files modified in last hour (backdoor detection)
find / -mmin -60 -type f 2>/dev/null

# Find files accessed recently
find / -atime -1 2>/dev/null

# Find files by size
find / -size +100M 2>/dev/null

# Find world-writable executables
find / -perm -002 -type f -executable 2>/dev/null

# Find suspicious shell scripts
find / -name "*.sh" -type f 2>/dev/null | xargs grep -l "nc\|bash -i\|/dev/tcp"
```

### Quick User Analysis
```bash
# Check password status for all users
sudo passwd -a -S

# Find users with bash shells
awk -F: '$7 ~ /bash|sh/ {print $1}' /etc/passwd

# Find users who never logged in
lastlog | grep "Never"

# Check user password expiry
for user in $(awk -F: '$3>=1000 && $3<65534 {print $1}' /etc/passwd); do
  echo "=== $user ==="
  sudo chage -l $user
done
```

### Network Analysis
```bash
# Show all connections with process names
sudo netstat -tulpn | grep LISTEN

# Check for unusual ports
sudo ss -tulpn | awk '$5 !~ /:22$|:80$|:443$/ {print}'

# Find processes using network
sudo lsof -i -n -P | grep LISTEN

# Check routing table
ip route show
route -n
```

### Package Analysis
```bash
# Recently installed packages (last 7 days)
grep "install " /var/log/dpkg.log | grep $(date +%Y-%m -d "7 days ago")

# Find largest installed packages
dpkg-query -Wf '${Installed-Size}\t${Package}\n' | sort -n | tail -20

# Find packages not from official repos
apt-cache policy $(dpkg -l | awk '{print $2}') | grep -B1 "installed"

# Check for manually installed .deb files
ls -lat /var/cache/apt/archives/*.deb
```

### Process Analysis
```bash
# Show process tree
pstree -p

# Find processes by name
pgrep -fl suspicious_name

# Show all processes for specific user
ps -u username

# Find long-running processes
ps -eo pid,etime,cmd | sort -k2 -r | head -20

# Check for hidden processes (compare ps and /proc)
ls /proc | grep "^[0-9]" > /tmp/proc_pids
ps aux | awk '{print $2}' | grep "^[0-9]" > /tmp/ps_pids
diff /tmp/proc_pids /tmp/ps_pids
```

### Log Analysis Shortcuts
```bash
# Last 100 failed login attempts
grep "Failed password" /var/log/auth.log | tail -100

# Successful sudo commands
grep "COMMAND" /var/log/auth.log | tail -50

# System boots
grep "systemd\[1\]: Started" /var/log/syslog | grep "boot"

# User additions
grep "useradd" /var/log/auth.log

# Find large log files
du -sh /var/log/* | sort -rh | head -10
```

### Service Hardening Shortcuts
```bash
# Disable and stop service in one command
sudo systemctl disable --now SERVICE_NAME

# List all enabled services
systemctl list-unit-files --state=enabled --type=service | grep enabled

# Find services with failed status
systemctl --failed

# Check service dependencies
systemctl list-dependencies SERVICE_NAME
```

### Quick Security Checks
```bash
# Check for default passwords in config files
sudo grep -r "password=" /etc/ 2>/dev/null | grep -v "^Binary"

# Find config files modified recently
find /etc -type f -mtime -7 -ls 2>/dev/null

# Check for suspicious cron jobs across all users
for user in $(cut -f1 -d: /etc/passwd); do 
  crontab -u $user -l 2>/dev/null | grep -v "^#" | grep -v "^$" && echo "User: $user"
done

# Find all setuid root files
find / -user root -perm -4000 -print 2>/dev/null

# Check for unusual listening services
sudo lsof -i -P -n | grep LISTEN | awk '{print $1, $9}' | sort -u
```

---

## 🛠️ TROUBLESHOOTING COMMON ISSUES

### Can't Login After PAM Changes
**Prevention:**
- Always keep a root terminal open while testing PAM
- Test sudo immediately after changes: `sudo -v`

**Recovery:**
1. Boot to recovery mode (hold Shift during boot)
2. Drop to root shell
3. Revert PAM changes in /etc/pam.d/
4. Reboot

### Firewall Blocking Everything
```bash
# Disable UFW temporarily
sudo ufw disable

# Reset UFW to defaults
sudo ufw reset

# Check iptables rules
sudo iptables -L -n

# Flush iptables
sudo iptables -F
```

### SSH Won't Start After Config Changes
```bash
# Check config syntax
sudo sshd -t

# Check SSH status and errors
sudo systemctl status ssh
sudo journalctl -xe -u ssh

# View SSH log
sudo tail -f /var/log/auth.log

# Revert to backup
sudo cp /etc/ssh/sshd_config.bak /etc/ssh/sshd_config
```

### Service Won't Start
```bash
# Detailed status
sudo systemctl status SERVICE_NAME -l

# Check journal logs
sudo journalctl -xe -u SERVICE_NAME

# Check service file
sudo systemctl cat SERVICE_NAME

# Reload systemd daemon
sudo systemctl daemon-reload
```

### Package Installation Fails
```bash
# Fix broken packages
sudo apt-get install -f

# Reconfigure packages
sudo dpkg --configure -a

# Clean package cache
sudo apt-get clean
sudo apt-get autoclean

# Update package lists
sudo apt-get update

# Force remove problematic package
sudo dpkg --remove --force-remove-reinstreq PACKAGE_NAME
```

---

## 🎓 COMPETITION-SPECIFIC STRATEGIES

### Time Management
**First 5 minutes:**
- Read README 3 times
- Answer all forensics questions
- Start system updates in background

**Minutes 5-20:**
- User management (add/remove/passwords)
- Enable firewall
- Lock root account

**Minutes 20-45:**
- Password policies (PAM)
- Remove prohibited software
- Remove prohibited files

**Minutes 45-90:**
- SSH hardening
- Service management
- Network hardening (sysctl)

**Minutes 90-120:**
- Backdoor detection
- Malware scans
- Advanced hardening

**Last 30 minutes:**
- Run security audits
- Check for missed items
- Verify no penalties
- Run Scoring Report multiple times

### Team Coordination
1. **Split the checklist** - Divide sections among team members
2. **Communication** - Use shared document or Discord/Slack
3. **Mark completed items** - Avoid duplicate work
4. **Share findings** - "Found unauthorized user X", "Port 4444 suspicious"
5. **Regular syncs** - Every 20-30 minutes check progress
6. **One person on documentation** - Track all changes made

### Maximizing Points
1. **Do forensics FIRST** - Easy points, prevents losing evidence
2. **Quick wins first** - Users, passwords, firewall (most points)
3. **Update strategically** - Update one package at a time to see point changes
4. **Check Scoring Report frequently** - Every 15-20 minutes
5. **Document everything** - Can revert if something breaks
6. **Test after major changes** - Ensure services still work

### Common Point Sources (Often Missed)
- Lightdm guest account disabled (check both lightdm.conf locations)
- GDM3 user-list disabled
- Avahi daemon removed/disabled
- Bluetooth disabled
- AppArmor enabled
- Automatic updates enabled (both setting AND actually enabled)
- ClamAV virus definitions updated (freshclam)
- /etc/hosts cleaned up
- IPv4 forwarding disabled
- SYN cookies enabled
- Null passwords disabled
- Minimum password age set
- GRUB config not world-readable
- Shadow file permissions (640 or 000)
- All sysctl hardening options
- Specific PHP/Apache/MySQL hardening
- Creating/adding users to specific groups

---

## 📚 USEFUL COMMAND COMBINATIONS

### One-Liner Security Audits
```bash
# Complete user audit
echo "=== UID 0 Users ===" && awk -F: '($3 == "0") {print}' /etc/passwd && echo "=== Empty Passwords ===" && awk -F: '($2 == "") {print $1}' /etc/shadow && echo "=== Sudo Group ===" && grep '^sudo:' /etc/group

# Complete network audit
echo "=== Listening Ports ===" && sudo ss -tulpn && echo "=== Firewall Status ===" && sudo ufw status verbose && echo "=== Active Connections ===" && sudo netstat -antp | grep ESTABLISHED

# Complete service audit
echo "=== Running Services ===" && systemctl list-units --type=service --state=running --no-pager && echo "=== Enabled Services ===" && systemctl list-unit-files --state=enabled --type=service --no-pager

# Complete file audit
echo "=== SUID Files ===" && find / -type f -perm -4000 2>/dev/null && echo "=== World Writable ===" && find / -xdev -type f -perm -002 2>/dev/null | head -20
```

### Batch Operations
```bash
# Change all user passwords at once
for user in $(awk -F: '$3>=1000 && $3<65534 {print $1}' /etc/passwd); do echo "=== $user ==="; sudo passwd $user; done

# Apply password aging to all users
for user in $(awk -F: '$3>=1000 && $3<65534 {print $1}' /etc/passwd); do sudo chage -M 90 -m 7 -W 14 $user; echo "Applied to $user"; done

# Check all cron jobs
for user in $(cut -f1 -d: /etc/passwd); do echo "=== Cron for $user ==="; sudo crontab -u $user -l 2>/dev/null; done

# Remove multiple packages at once
sudo apt-get remove --purge nmap zenmap wireshark john hydra netcat-traditional -y && sudo apt-get autoremove -y
```

### Search and Destroy (Prohibited Files)
```bash
# Find and list all media files
find /home -type f \( -name "*.mp3" -o -name "*.mp4" -o -name "*.avi" -o -name "*.mkv" \) 2>/dev/null | tee media_files.txt

# Remove all found MP3 files (after review!)
find /home -type f -name "*.mp3" -exec rm -v {} \;

# Find and remove all .tar.gz in Downloads
find /home -path "*/Downloads/*.tar.gz" -delete

# Find game packages
dpkg -l | grep -i "game\|solitaire\|mahjongg" | awk '{print $2}'
```

---

## 🔐 SECURITY BEST PRACTICES SUMMARY

### Defense in Depth Layers
1. **Physical Security** - BIOS passwords, encrypted disks (not in competition)
2. **Network Security** - Firewall, network hardening
3. **System Security** - Updates, kernel hardening, services
4. **Application Security** - Secure configs for Apache/MySQL/etc
5. **Data Security** - File permissions, encryption
6. **User Security** - Strong passwords, limited privileges
7. **Monitoring** - Logs, auditing, intrusion detection

### The Principle of Least Privilege
- Users get minimum permissions needed
- Services run with minimum privileges
- Firewall allows minimum ports needed
- Only required software installed
- Only authorized users exist

### Security Through Obscurity (Don't Rely On It)
- Changing SSH port helps but isn't security
- Hiding files doesn't secure them
- Security through configuration, not hiding

### Regular Maintenance
- Keep systems updated
- Review logs regularly
- Audit users and permissions
- Remove unnecessary software
- Check for vulnerabilities

---

## 🏆 FINAL PRE-COMPETITION CHECKLIST

### Day Before
- [ ] Practice on old images
- [ ] Review this checklist
- [ ] Test all commands
- [ ] Know your common mistakes
- [ ] Prepare team roles

### Competition Day
- [ ] Read README carefully (3 times!)
- [ ] Answer forensics first
- [ ] Work systematically
- [ ] Check Scoring Report often
- [ ] Communicate with team
- [ ] Document changes
- [ ] Stay calm
- [ ] Manage time

### Post-Competition
- [ ] Review what worked
- [ ] Note what was missed
- [ ] Practice weak areas
- [ ] Update checklist
- [ ] Learn from mistakes

---

## 📖 ADDITIONAL RESOURCES

### Official Documentation
- Ubuntu Security Guide: https://ubuntu.com/security
- CyberPatriot Resources: https://www.uscyberpatriot.org/
- NIST Cybersecurity Framework: https://www.nist.gov/cyberframework

### Learning Resources
- Linux Journey: https://linuxjourney.com/
- OverTheWire Bandit: https://overthewire.org/wargames/bandit/
- TryHackMe Linux Rooms: https://tryhackme.com/

### Command References
- ExplainShell: https://explainshell.com/
- Linux Command Library: https://linuxcommandlibrary.com/
- SS64 Bash Reference: https://ss64.com/bash/

### Security Tools
- Lynis: https://cisofy.com/lynis/
- ClamAV: https://www.clamav.net/
- Fail2ban: https://www.fail2ban.org/
- RKHunter: http://rkhunter.sourceforge.net/

---

## 🎯 REMEMBER

✅ **READ THE README THOROUGHLY**
✅ **ANSWER FORENSICS QUESTIONS FIRST**
✅ **TEST AFTER MAJOR CHANGES**
✅ **DOCUMENT EVERYTHING**
✅ **CHECK SCORING REPORT FREQUENTLY**
✅ **WORK AS A TEAM**
✅ **MANAGE YOUR TIME**
✅ **STAY CALM AND SYSTEMATIC**

## Good luck! 🚀

---

**This checklist combines information from:**
- Official CyberPatriot answer keys (Ubuntu 20, 22, Training images)
- Community security hardening guides
- Linux security best practices
- Competition experience and strategies

**Last Updated:** 2024
**Maintainer:** CyberPatriot Competitor Resources

**License:** Use freely for CyberPatriot preparation and education

---

## QUICK COMMAND REFERENCE CARD

```bash
# USER MANAGEMENT
sudo userdel -r USER                    # Remove user
sudo passwd USER                        # Change password
sudo usermod -aG sudo USER              # Add to sudo group
awk -F: '($3 == "0") {print}' /etc/passwd  # Find UID 0

# FIREWALL
sudo ufw enable                         # Enable firewall
sudo ufw status verbose                 # Check status
sudo ufw allow 22/tcp                   # Allow SSH

# UPDATES
sudo apt-get update && sudo apt-get upgrade -y
sudo apt-get remove --purge PACKAGE -y  # Remove package

# SERVICES
sudo systemctl disable --now SERVICE    # Stop and disable
sudo systemctl status SERVICE           # Check status
sudo ss -tulpn                          # List listening ports

# FILES
sudo find / -type f -perm -4000 2>/dev/null  # Find SUID
sudo find / -name "*.mp3" 2>/dev/null   # Find MP3 files
sudo chmod 640 /etc/shadow              # Fix permissions

# SECURITY
sudo freshclam && sudo clamscan -r -i / # Virus scan
sudo rkhunter --check                   # Rootkit scan
grep "Failed password" /var/log/auth.log # Check failed logins

# NETWORKING
sudo sysctl -p                          # Apply sysctl changes
echo "net.ipv4.tcp_syncookies=1" >> /etc/sysctl.conf

# SSH
sudo gedit /etc/ssh/sshd_config         # Edit SSH config
sudo sshd -t                            # Test SSH config
sudo systemctl restart sshd             # Restart SSH
```

**Print this reference card and keep it handy during competition!**