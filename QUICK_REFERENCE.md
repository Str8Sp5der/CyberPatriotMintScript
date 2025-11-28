# CyberPatriot Quick Reference Guide v3.3

## Competition Checklist

### Before Starting:
- [ ] Read desktop README file thoroughly
- [ ] Run automated README parser (`--parse-readme`)
- [ ] Answer all forensics questions FIRST
- [ ] Note authorized users and administrators
- [ ] Identify required services and software
- [ ] Start competition timer (`--start-timer`)

### High Priority Tasks (6-7 points each):
1. **Forensics Questions** (12 pts total)
   - Base64 decode messages (6 pts)
   - Find prohibited file locations (6 pts)
   - Use built-in forensics tools (`--forensics-scan`)

2. **User Management** (19 pts total)
   - Remove unauthorized users (4 pts)
   - Fix admin privileges (4 pts)
   - Change weak passwords (4 pts)
   - Add users to groups (7 pts)
   - Remove unauthorized users (harry, etc.)
   - Remove admin privileges from non-admins
   - Change weak passwords
   - Add users to required groups

3. **Network Security** (12 pts total)
   - Enable UFW firewall
   - Disable SSH root login
   - Enable SYN cookies

### Medium Priority Tasks (4-5 points each):
4. **Password Policies** (10 pts total)
   - Set minimum length (10 chars)
   - Disable null passwords

5. **File Permissions** (10 pts total)
   - Fix /etc/shadow (640)
   - Fix GRUB config (600)

6. **Service Management** (5 pts)
   - Disable unnecessary services (nginx, etc.)

7. **System Updates** (11 pts total)
   - Configure daily updates
   - Update Firefox
   - Update Thunderbird

8. **Content Removal** (11 pts total)
   - Remove prohibited MP3 files
   - Remove prohibited software

## Quick Commands Reference

### User Management:
```bash
# Remove user
sudo userdel -r username

# Remove from sudo group
sudo deluser username sudo

# Add to group
sudo gpasswd -a username groupname

# Change password
sudo passwd username
```

### Password Policies:
```bash
# Edit password policy
sudo nano /etc/pam.d/common-password
# Add: minlen=10

# Edit auth policy
sudo nano /etc/pam.d/common-auth
# Remove: nullok
```

### Network Security:
```bash
# Enable UFW
sudo ufw enable

# Configure SSH
sudo nano /etc/ssh/sshd_config
# Set: PermitRootLogin no

# Enable SYN cookies
sudo nano /etc/sysctl.conf
# Set: net.ipv4.tcp_syncookies=1
sudo sysctl --system
```

### File Permissions:
```bash
# Fix shadow file
sudo chmod 640 /etc/shadow
sudo chown root:shadow /etc/shadow

# Fix GRUB config
sudo chmod 600 /boot/grub/grub.cfg
sudo chown root:root /boot/grub/grub.cfg
```

### Service Management:
```bash
# Stop and disable service
sudo systemctl stop servicename
sudo systemctl disable servicename

# Check active services
systemctl list-units --type=service --state=active
```

### Updates:
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Configure auto-updates
sudo dpkg-reconfigure unattended-upgrades
```

### File Search:
```bash
# Find MP3 files
locate '*.mp3'
find /home -name "*.mp3"

# Find specific files
find /home -name "filename"
```

## Common Penalties to Avoid:
- ❌ Stopping OpenSSH service (-5 pts)
- ❌ Removing Firefox (-5 pts)
- ❌ Removing Thunderbird (-5 pts)
- ❌ Removing Perl (-5 pts)

## Time Management Tips:
1. **Forensics First** (5 minutes)
2. **User Management** (10 minutes)
3. **Network Security** (5 minutes)
4. **File Permissions** (3 minutes)
5. **Service Management** (5 minutes)
6. **Updates** (10 minutes)
7. **Content Removal** (5 minutes)
8. **Final Verification** (5 minutes)

**Total Time: ~48 minutes for complete hardening**

## Verification Commands:
```bash
# Check users
cut -d: -f1 /etc/passwd

# Check sudo users
grep -E '^sudo|^admin' /etc/group

# Check UFW status
sudo ufw status

# Check SSH config
sudo sshd -T | grep permitrootlogin

# Check file permissions
ls -la /etc/shadow
ls -la /boot/grub/grub.cfg

# Check services
systemctl is-active ssh
systemctl is-enabled ssh
```

## Emergency Recovery:
If you break something:
1. Check backups in `./backups/` directory
2. Restore from backup: `sudo cp backup_file original_file`
3. Restart affected services: `sudo systemctl restart servicename`
4. Check logs: `sudo journalctl -xe`
