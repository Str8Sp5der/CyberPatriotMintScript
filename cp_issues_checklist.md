# CyberPatriot Issues Checklist - Based on Your Results

## 🔴 CRITICAL ISSUES TO FIX IMMEDIATELY

### ❌ Issue #1: SSH Root Login Not Configured
**Problem:** No `PermitRootLogin` setting found in SSH config  
**Risk:** Root login may be allowed by default (HIGH SECURITY RISK)  
**Fix:**
```bash
sudo nano /etc/ssh/sshd_config
# Add or uncomment this line:
PermitRootLogin no

# Save and restart SSH
sudo systemctl restart ssh
sudo systemctl restart sshd  # Try both
```

**Verification:**
```bash
sudo grep "^PermitRootLogin" /etc/ssh/sshd_config
# Should show: PermitRootLogin no
```

---

### ❌ Issue #2: Prohibited Software Still Installed (2 packages)
**Problem:** 2 prohibited packages found (likely from games/hacking tools)  
**Risk:** Points deduction in competition  
**Fix:**
```bash
# First, identify what's installed
dpkg -l | grep -E "aisleriot|gnome-games|mahjongg|wireshark|nmap|john|hydra|netcat|gnome-sudoku|quadrapassel"

# Remove each prohibited package found
sudo apt remove --purge <package-name>
sudo apt autoremove

# Example:
sudo apt remove --purge aisleriot gnome-mahjongg
```

**Common prohibited packages to check:**
- aisleriot (card game)
- gnome-mahjongg
- gnome-sudoku
- gnome-mines
- quadrapassel
- wireshark
- nmap
- john (password cracker)
- hydra
- netcat / netcat-openbsd

**Verification:**
```bash
dpkg -l | grep -E "aisleriot|gnome-games|mahjongg|wireshark|nmap|john|hydra|netcat"
# Should return nothing (0 packages)
```

---

## ⚠️ MEDIUM PRIORITY ISSUES

### ⚠️ Issue #3: Verify Admin Group Membership
**Problem:** Need to verify str8sp5der should have sudo access  
**Action Required:** 
1. Check the README/scenario document for authorized administrators
2. If str8sp5der should NOT be admin, remove from sudo group:
```bash
sudo deluser str8sp5der sudo
sudo deluser str8sp5der admin
```
3. If there are OTHER authorized admins not in the group, add them:
```bash
sudo usermod -aG sudo <authorized-admin-username>
```

**Verification:**
```bash
getent group sudo
getent group admin
# Compare with README authorized administrators list
```

---

### ⚠️ Issue #4: SSH Configuration Completeness
**Potential gaps:** Only PermitRootLogin was checked, but other settings may be missing  
**Recommended Additional SSH Hardening:**
```bash
sudo nano /etc/ssh/sshd_config

# Add/verify these settings:
Protocol 2
PermitRootLogin no
PermitEmptyPasswords no
PasswordAuthentication yes
X11Forwarding no
MaxAuthTries 3
ClientAliveInterval 300
ClientAliveCountMax 2
LoginGraceTime 60

# Save and restart
sudo systemctl restart ssh
```

**Verification:**
```bash
sudo sshd -T | grep -E "permitrootlogin|permitemptypasswords|protocol|maxauthtries"
```

---

## ✅ WORKING CORRECTLY (No Action Needed)

- ✅ Unauthorized users removed (harry, guest, test, temp)
- ✅ Password policies configured (minlen=12, max_days=90)
- ✅ UFW firewall active with SSH rate limiting
- ✅ Kernel security parameters set correctly
- ✅ Auditd active and running
- ✅ Critical file permissions correct (/etc/shadow=600, grub.cfg=600)
- ✅ Automatic updates configured

---

## 📋 ADDITIONAL RECOMMENDED CHECKS

### Check #1: Verify All Users Have Passwords
```bash
sudo awk -F: '($2 == "") {print "Empty password: " $1}' /etc/shadow
# Should return nothing
```

### Check #2: Find Media Files (MP3, MP4, etc.)
```bash
find /home -type f \( -iname "*.mp3" -o -iname "*.mp4" -o -iname "*.avi" \) 2>/dev/null
# Review and remove unauthorized media files
```

### Check #3: Check for Suspicious Listening Ports
```bash
sudo ss -tulpn | grep LISTEN
# Should only see SSH (22) and essential services
```

### Check #4: Verify Required Software
```bash
# Check Firefox
dpkg -l | grep firefox
snap list | grep firefox

# Check OpenSSH
dpkg -l | grep openssh-server

# If missing, install:
sudo apt install firefox openssh-server
```

---

## 🎯 QUICK FIX SCRIPT

Save this as `quick_fixes.sh` and run it:

```bash
#!/bin/bash
echo "Applying quick fixes..."

# Fix #1: Configure SSH root login
echo "Fixing SSH configuration..."
if ! sudo grep -q "^PermitRootLogin" /etc/ssh/sshd_config; then
    echo "PermitRootLogin no" | sudo tee -a /etc/ssh/sshd_config
    sudo systemctl restart ssh 2>/dev/null || sudo systemctl restart sshd 2>/dev/null
    echo "✓ SSH root login disabled"
fi

# Fix #2: Remove common prohibited software
echo "Removing prohibited software..."
for pkg in aisleriot gnome-mahjongg gnome-sudoku gnome-mines quadrapassel; do
    if dpkg -l 2>/dev/null | grep -q "^ii.*$pkg"; then
        sudo apt remove --purge -y $pkg
        echo "✓ Removed $pkg"
    fi
done
sudo apt autoremove -y

echo ""
echo "Quick fixes applied! Run the verification script again to confirm."
```

---

## 📊 PRIORITY ORDER TO FIX

1. **FIRST:** Configure SSH PermitRootLogin (CRITICAL - 6 points)
2. **SECOND:** Remove 2 prohibited software packages (5-6 points each = 10-12 points)
3. **THIRD:** Verify admin group membership matches README
4. **FOURTH:** Complete SSH hardening (additional settings)
5. **FIFTH:** Run media file scan and remove unauthorized files

---

## 🔧 AFTER FIXES - RUN VERIFICATION

After applying fixes, run the comprehensive verification script to confirm:
```bash
sudo bash verify_cyberpatriot.sh
```

Expected result after fixes:
- Passed checks: 25+
- Failed checks: 0
- All issues resolved

---

## 📝 NOTES

- Your system is **mostly hardened** - only 2-3 critical issues remain
- You're probably at **~85-90 points** currently
- Fixing these issues could gain you **15-20 additional points**
- Target score: **100+ points**

**Estimated current score: 85-90 / 100+**  
**Potential after fixes: 100-110 / 100+**
