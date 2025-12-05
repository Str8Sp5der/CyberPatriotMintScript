#!/bin/bash
# CyberPatriot Comprehensive Verification Script
# This script checks all hardening configurations and identifies issues

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ISSUES=()
PASS_COUNT=0
FAIL_COUNT=0

echo "================================================================"
echo "        CYBERPATRIOT COMPREHENSIVE VERIFICATION SCRIPT"
echo "================================================================"
echo ""

# Function to add issue
add_issue() {
    ISSUES+=("$1")
    ((FAIL_COUNT++))
}

# Function to mark pass
mark_pass() {
    ((PASS_COUNT++))
}

# 1. UNAUTHORIZED USERS CHECK
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1. UNAUTHORIZED USERS (should not exist)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
for user in harry guest test temp backup demo; do
    if id "$user" 2>/dev/null; then
        echo -e "  ${RED}✗ FOUND: $user (REMOVE THIS USER)${NC}"
        add_issue "Unauthorized user exists: $user"
    else
        echo -e "  ${GREEN}✓ OK: $user removed${NC}"
        mark_pass
    fi
done
echo ""

# 2. ADMIN GROUP CHECK
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "2. ADMIN GROUP MEMBERSHIP"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
sudo_members=$(getent group sudo | cut -d: -f4)
admin_members=$(getent group admin 2>/dev/null | cut -d: -f4)
echo "  Sudo group: $sudo_members"
echo "  Admin group: $admin_members"
# Check for unauthorized admins (verify against README if available)
if [[ -z "$sudo_members" ]]; then
    echo -e "  ${RED}✗ WARNING: No sudo group members${NC}"
    add_issue "No sudo group members found"
else
    echo -e "  ${GREEN}✓ Sudo group configured${NC}"
    mark_pass
fi
echo ""

# 3. PASSWORD POLICIES
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "3. PASSWORD POLICIES"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
minlen=$(grep "^minlen" /etc/security/pwquality.conf 2>/dev/null | awk '{print $3}')
max_days=$(grep "^PASS_MAX_DAYS" /etc/login.defs | grep -v "^#" | awk '{print $2}')
min_days=$(grep "^PASS_MIN_DAYS" /etc/login.defs | grep -v "^#" | awk '{print $2}')
warn_days=$(grep "^PASS_WARN_AGE" /etc/login.defs | grep -v "^#" | awk '{print $2}')

echo "  Minimum length: ${minlen:-NOT SET}"
echo "  Maximum age: ${max_days:-NOT SET} days"
echo "  Minimum age: ${min_days:-NOT SET} days"
echo "  Warning age: ${warn_days:-NOT SET} days"

if [[ -z "$minlen" ]] || [[ "$minlen" -lt 8 ]]; then
    echo -e "  ${RED}✗ Password minimum length too short or not set${NC}"
    add_issue "Password minimum length not adequate (should be 12+)"
else
    echo -e "  ${GREEN}✓ Password minimum length OK${NC}"
    mark_pass
fi

if [[ -z "$max_days" ]] || [[ "$max_days" -gt 90 ]]; then
    echo -e "  ${RED}✗ Password max age not set or too high${NC}"
    add_issue "Password max age should be 90 days or less"
else
    echo -e "  ${GREEN}✓ Password max age OK${NC}"
    mark_pass
fi
echo ""

# 15. CLAMAV / FRESHCLAM
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "15. CLAMAV / FRESHCLAM STATUS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
clamscan_bin=$(command -v clamscan 2>/dev/null || true)
clamdaemon=$(systemctl list-units --type=service --state=active | grep -E "clamav|freshclam" || true)
if [[ -n "$clamscan_bin" ]]; then
    echo -e "  ${GREEN}✓ clamscan present: $clamscan_bin${NC}"
    mark_pass
else
    echo -e "  ${YELLOW}⚠ clamscan not installed${NC}"
    add_issue "clamscan (ClamAV) not installed"
fi

if echo "$clamdaemon" | grep -qi "freshclam"; then
    echo -e "  ${GREEN}✓ freshclam service active${NC}"
    mark_pass
else
    echo -e "  ${YELLOW}⚠ freshclam service not active or missing${NC}"
    add_issue "freshclam service not active/enabled"
fi

if [[ -d /var/quarantine ]]; then
    echo -e "  ${GREEN}✓ /var/quarantine exists${NC}"
    mark_pass
else
    echo -e "  ${YELLOW}⚠ /var/quarantine missing (used by scheduled clamscan)${NC}"
    add_issue "/var/quarantine not found (clamav quarantine directory)"
fi
echo ""

# 16. NETCAT / NC ABSENCE (should be removed)
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "16. NETCAT / NC CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
netcat_pkgs=(netcat netcat-openbsd netcat-traditional nc)
found_nc=0
for p in "${netcat_pkgs[@]}"; do
    if dpkg -l 2>/dev/null | grep -q "^ii.*$p"; then
        echo -e "  ${RED}✗ Prohibited package installed: $p${NC}"
        add_issue "Netcat package installed: $p"
        found_nc=1
    fi
done

# Also look for leftover binaries
for bin in /bin/nc /usr/bin/nc /sbin/nc /usr/local/bin/nc /bin/netcat /usr/bin/netcat; do
    if [[ -x "$bin" ]]; then
        echo -e "  ${RED}✗ Netcat binary present: $bin${NC}"
        add_issue "Netcat binary present: $bin"
        found_nc=1
    fi
done

if [[ $found_nc -eq 0 ]]; then
    echo -e "  ${GREEN}✓ netcat not found (good)${NC}"
    mark_pass
fi
echo ""

# 17. /tmp AND /dev/shm HARDENING
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "17. /tmp and /dev/shm hardening"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
tmp_perm=$(stat -c '%a' /tmp 2>/dev/null || true)
vartmp_perm=$(stat -c '%a' /var/tmp 2>/dev/null || true)
if [[ "$tmp_perm" == "1777" ]]; then
    echo -e "  ${GREEN}✓ /tmp has sticky bit (1777)${NC}"
    mark_pass
else
    echo -e "  ${RED}✗ /tmp perms = ${tmp_perm:-MISSING} (expected 1777)${NC}"
    add_issue "/tmp does not have sticky bit / correct perms"
fi
if [[ -n "$vartmp_perm" && "$vartmp_perm" == "1777" ]]; then
    echo -e "  ${GREEN}✓ /var/tmp has sticky bit (1777)${NC}"
    mark_pass
else
    echo -e "  ${YELLOW}⚠ /var/tmp perms = ${vartmp_perm:-MISSING} (expected 1777)${NC}"
    add_issue "/var/tmp does not have sticky bit / correct perms"
fi

# Check /dev/shm mount options for nosuid,nodev,noexec (recommended)
shm_opts=$(grep -E "\b/dev/shm\b" /proc/mounts 2>/dev/null | awk '{print $4}' || true)
if [[ -n "$shm_opts" && "$shm_opts" == *"noexec"* && "$shm_opts" == *"nosuid"* && "$shm_opts" == *"nodev"* ]]; then
    echo -e "  ${GREEN}✓ /dev/shm mounted with noexec,nosuid,nodev${NC}"
    mark_pass
else
    echo -e "  ${YELLOW}⚠ /dev/shm mount options: ${shm_opts:-none} (recommended noexec,nosuid,nodev)${NC}"
    add_issue "/dev/shm not mounted with recommended options"
fi
echo ""

# 18. IPV6 HARDENING (sysctl)
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "18. IPV6 sysctl hardening"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
ipv6_checks=("net.ipv6.conf.all.disable_ipv6=1" "net.ipv6.conf.default.disable_ipv6=1" "net.ipv6.conf.lo.disable_ipv6=1" "net.ipv6.conf.all.accept_ra=0" "net.ipv6.conf.default.accept_ra=0")
ipv6_ok=0
for c in "${ipv6_checks[@]}"; do
    key=${c%%=*}
    want=${c#*=}
    val=$(sudo sysctl -n "$key" 2>/dev/null || echo "")
    if [[ "$val" == "$want" ]]; then
        ((ipv6_ok++))
    else
        echo -e "  ${YELLOW}⚠ $key = ${val:-MISSING} (expected $want)${NC}"
        add_issue "IPv6 sysctl $key not set to $want"
    fi
done
if (( ipv6_ok == ${#ipv6_checks[@]} )); then
    echo -e "  ${GREEN}✓ IPv6 sysctl hardening appears correct${NC}"
    mark_pass
fi
echo ""

# 19. FIREWIRE / THUNDERBOLT BLACKLISTS
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "19. FIREWIRE / THUNDERBOLT MODULE BLACKLIST CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
disable_patterns=("firewire" "ohci1394" "firewire_ohci" "tifm_core" "thunderbolt" "thunderbolt_bus")
found_fw=0
for pat in "${disable_patterns[@]}"; do
    if grep -R -I --line-number -E "${pat}" /etc/modprobe.d 2>/dev/null >/dev/null; then
        echo -e "  ${GREEN}✓ Found disabling/blacklist pattern for ${pat} in /etc/modprobe.d${NC}"
        mark_pass
        found_fw=1
    fi
done
if [[ $found_fw -eq 0 ]]; then
    echo -e "  ${YELLOW}⚠ No modprobe blacklist/configs detected for FireWire/Thunderbolt modules${NC}"
    add_issue "No modprobe blacklist found for FireWire/Thunderbolt" 
fi
echo ""

# 20. APT SOURCES (cyberpatriot file)
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "20. CYBERPATRIOT APT SOURCES FILE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
apt_target="/etc/apt/sources.list.d/cyberpatriot-sources.list"
if [[ -f "$apt_target" ]]; then
    echo -e "  ${GREEN}✓ Found $apt_target${NC}"
    mark_pass
    # Print a brief summary of its deb lines
    grep -E "^deb\s+" "$apt_target" 2>/dev/null | sed -n '1,10p' || true
else
    echo -e "  ${YELLOW}⚠ $apt_target not present (the script may not have added apt sources)${NC}"
    add_issue "cyberpatriot apt sources file missing: $apt_target"
fi
echo ""

# 4. SSH ROOT LOGIN
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "4. SSH ROOT LOGIN"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
root_login=$(sudo grep "^PermitRootLogin" /etc/ssh/sshd_config 2>/dev/null)
if [[ -z "$root_login" ]]; then
    echo -e "  ${RED}✗ PermitRootLogin NOT CONFIGURED${NC}"
    echo "  Default behavior may allow root login!"
    add_issue "SSH PermitRootLogin not explicitly set to 'no'"
elif echo "$root_login" | grep -qi "no"; then
    echo -e "  ${GREEN}✓ Root login disabled: $root_login${NC}"
    mark_pass
else
    echo -e "  ${RED}✗ Root login ENABLED: $root_login${NC}"
    add_issue "SSH root login is enabled (should be 'no')"
fi

# Additional SSH checks
empty_pass=$(sudo grep "^PermitEmptyPasswords" /etc/ssh/sshd_config 2>/dev/null)
if echo "$empty_pass" | grep -qi "yes"; then
    echo -e "  ${RED}✗ Empty passwords ALLOWED${NC}"
    add_issue "SSH permits empty passwords"
elif echo "$empty_pass" | grep -qi "no"; then
    echo -e "  ${GREEN}✓ Empty passwords disabled${NC}"
    mark_pass
fi

protocol=$(sudo grep "^Protocol" /etc/ssh/sshd_config 2>/dev/null)
if echo "$protocol" | grep -q "1"; then
    echo -e "  ${RED}✗ SSH Protocol 1 enabled (insecure)${NC}"
    add_issue "SSH Protocol 1 is enabled (use Protocol 2 only)"
elif echo "$protocol" | grep -q "2"; then
    echo -e "  ${GREEN}✓ SSH Protocol 2 configured${NC}"
    mark_pass
fi
echo ""

# 5. UFW FIREWALL
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "5. UFW FIREWALL"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if ! command -v ufw &>/dev/null; then
    echo -e "  ${RED}✗ UFW NOT INSTALLED${NC}"
    add_issue "UFW firewall not installed"
else
    ufw_status=$(sudo ufw status | head -1)
    echo "  $ufw_status"
    if echo "$ufw_status" | grep -qi "active"; then
        echo -e "  ${GREEN}✓ UFW is active${NC}"
        mark_pass
        sudo ufw status numbered | head -10
    else
        echo -e "  ${RED}✗ UFW is INACTIVE${NC}"
        add_issue "UFW firewall is not active"
    fi
fi
echo ""

# 6. KERNEL SECURITY
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "6. KERNEL SECURITY PARAMETERS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
declare -A kernel_params=(
    ["net.ipv4.tcp_syncookies"]="1"
    ["net.ipv4.ip_forward"]="0"
    ["kernel.randomize_va_space"]="2"
    ["net.ipv4.conf.all.rp_filter"]="1"
    ["kernel.dmesg_restrict"]="1"
)

for param in "${!kernel_params[@]}"; do
    expected="${kernel_params[$param]}"
    actual=$(sudo sysctl -n "$param" 2>/dev/null)
    if [[ "$actual" == "$expected" ]]; then
        echo -e "  ${GREEN}✓ $param = $actual${NC}"
        mark_pass
    else
        echo -e "  ${RED}✗ $param = $actual (expected: $expected)${NC}"
        add_issue "Kernel parameter $param not set correctly"
    fi
done
echo ""

# 7. AUDITD STATUS
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "7. AUDITD FILE INTEGRITY MONITORING"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if ! command -v auditctl &>/dev/null; then
    echo -e "  ${RED}✗ Auditd NOT INSTALLED${NC}"
    add_issue "Auditd not installed"
else
    auditd_status=$(sudo systemctl is-active auditd 2>/dev/null)
    echo "  Status: $auditd_status"
    if [[ "$auditd_status" == "active" ]]; then
        echo -e "  ${GREEN}✓ Auditd is active${NC}"
        mark_pass
        rule_count=$(sudo auditctl -l 2>/dev/null | grep -v "No rules" | wc -l)
        echo "  Loaded rules: $rule_count"
        if [[ "$rule_count" -lt 10 ]]; then
            echo -e "  ${YELLOW}⚠ Few audit rules loaded (expected 50+)${NC}"
            add_issue "Insufficient audit rules loaded"
        fi
    else
        echo -e "  ${RED}✗ Auditd is NOT active${NC}"
        add_issue "Auditd service not running"
    fi
fi
echo ""

# 8. CRITICAL FILE PERMISSIONS
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "8. CRITICAL FILE PERMISSIONS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
declare -A file_perms=(
    ["/etc/shadow"]="600|640"
    ["/etc/passwd"]="644"
    ["/etc/group"]="644"
    ["/etc/gshadow"]="600|640"
    ["/boot/grub/grub.cfg"]="600"
)

for file in "${!file_perms[@]}"; do
    if [[ -f "$file" ]]; then
        perm=$(stat -c "%a" "$file" 2>/dev/null)
        expected="${file_perms[$file]}"
        if echo "$expected" | grep -q "|"; then
            # Multiple acceptable values
            if echo "$expected" | grep -qE "^${perm}$|${perm}\||\|${perm}$"; then
                echo -e "  ${GREEN}✓ $file = $perm${NC}"
                mark_pass
            else
                echo -e "  ${RED}✗ $file = $perm (expected: $expected)${NC}"
                add_issue "Incorrect permissions on $file"
            fi
        else
            if [[ "$perm" == "$expected" ]]; then
                echo -e "  ${GREEN}✓ $file = $perm${NC}"
                mark_pass
            else
                echo -e "  ${RED}✗ $file = $perm (expected: $expected)${NC}"
                add_issue "Incorrect permissions on $file"
            fi
        fi
    else
        echo -e "  ${YELLOW}⚠ $file does not exist${NC}"
    fi
done
echo ""

# 9. PROHIBITED SOFTWARE
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "9. PROHIBITED SOFTWARE CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
prohibited=("aisleriot" "gnome-games" "mahjongg" "wireshark" "nmap" "john" "hydra" "netcat")
found_prohibited=0
for pkg in "${prohibited[@]}"; do
    if dpkg -l 2>/dev/null | grep -q "^ii.*$pkg"; then
        echo -e "  ${RED}✗ FOUND: $pkg${NC}"
        add_issue "Prohibited software installed: $pkg"
        ((found_prohibited++))
    fi
done

if [[ $found_prohibited -eq 0 ]]; then
    echo -e "  ${GREEN}✓ No prohibited software found${NC}"
    mark_pass
else
    echo -e "  ${RED}✗ Found $found_prohibited prohibited package(s)${NC}"
fi
echo ""

# 10. REQUIRED SOFTWARE
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "10. REQUIRED SOFTWARE CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
required=("firefox" "openssh-server" "openssh-client")
for pkg in "${required[@]}"; do
    # Check dpkg
    if dpkg -l 2>/dev/null | grep -q "^ii.*$pkg"; then
        echo -e "  ${GREEN}✓ $pkg installed (dpkg)${NC}"
        mark_pass
    # Check snap
    elif command -v snap &>/dev/null && snap list 2>/dev/null | grep -q "^$pkg"; then
        echo -e "  ${GREEN}✓ $pkg installed (snap)${NC}"
        mark_pass
    else
        echo -e "  ${RED}✗ $pkg NOT FOUND${NC}"
        add_issue "Required software missing: $pkg"
    fi
done
echo ""

# 11. AUTOMATIC UPDATES
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "11. AUTOMATIC UPDATES CONFIGURATION"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [[ -f /etc/apt/apt.conf.d/20auto-upgrades ]]; then
    echo -e "  ${GREEN}✓ Automatic updates configured${NC}"
    mark_pass
    cat /etc/apt/apt.conf.d/20auto-upgrades | grep -v "^//"
else
    echo -e "  ${RED}✗ Automatic updates NOT configured${NC}"
    add_issue "Automatic updates not configured"
fi
echo ""

# 12. SERVICES CHECK
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "12. DANGEROUS SERVICES CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
dangerous=("vsftpd" "telnet" "rsh-server" "apache2" "nginx")
for svc in "${dangerous[@]}"; do
    if sudo systemctl is-active --quiet "$svc" 2>/dev/null; then
        echo -e "  ${RED}✗ $svc is RUNNING${NC}"
        add_issue "Dangerous service running: $svc"
    else
        echo -e "  ${GREEN}✓ $svc not running${NC}"
        mark_pass
    fi
done
echo ""

# 13. EMPTY PASSWORDS
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "13. EMPTY PASSWORD CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
empty_pass_users=$(sudo awk -F: '($2 == "") {print $1}' /etc/shadow 2>/dev/null)
if [[ -z "$empty_pass_users" ]]; then
    echo -e "  ${GREEN}✓ No empty password accounts${NC}"
    mark_pass
else
    echo -e "  ${RED}✗ Users with empty passwords:${NC}"
    echo "$empty_pass_users" | while read user; do
        echo "    - $user"
        add_issue "User has empty password: $user"
    done
fi
echo ""

# 14. UID 0 CHECK
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "14. UID 0 (ROOT PRIVILEGE) CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
uid_zero=$(awk -F: '($3 == "0") {print $1}' /etc/passwd)
if [[ "$uid_zero" == "root" ]]; then
    echo -e "  ${GREEN}✓ Only root has UID 0${NC}"
    mark_pass
else
    echo -e "  ${RED}✗ Multiple UID 0 accounts found:${NC}"
    echo "$uid_zero" | while read user; do
        echo "    - $user"
        if [[ "$user" != "root" ]]; then
            add_issue "Non-root user has UID 0: $user"
        fi
    done
fi
echo ""

# SUMMARY
echo "================================================================"
echo "                        SUMMARY"
echo "================================================================"
echo -e "${GREEN}Passed checks: $PASS_COUNT${NC}"
echo -e "${RED}Failed checks: $FAIL_COUNT${NC}"
echo ""

if [[ ${#ISSUES[@]} -gt 0 ]]; then
    echo "================================================================"
    echo "                  ISSUES TO FIX (PRIORITY ORDER)"
    echo "================================================================"
    for i in "${!ISSUES[@]}"; do
        echo "$((i+1)). ${ISSUES[$i]}"
    done
    echo ""
    echo "Review the issues above and apply fixes manually or re-run"
    echo "the hardening script."
else
    echo -e "${GREEN}🎉 ALL CHECKS PASSED! System is properly hardened.${NC}"
fi

echo ""
echo "================================================================"
exit 0
