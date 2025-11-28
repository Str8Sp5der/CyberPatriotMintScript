# CyberPatriot Linux Mint Hardening Script - Installation Guide v3.3

## Prerequisites

### System Requirements
- **Operating System**: Linux Mint 20.x, 21.x, or Ubuntu 20.04+, 22.04+
- **Architecture**: x86_64 (64-bit)
- **RAM**: Minimum 4GB, Recommended 8GB+
- **Disk Space**: At least 2GB free space
- **Network**: Internet connection for updates
- **Python**: Version 3.8+ (for enhanced features)
- **Kernel**: 5.4 or newer (for security features)

### Required Privileges
- **Sudo Access**: The script requires sudo privileges to modify system settings
- **AppArmor**: Available and enabled in the kernel
- **Auditd**: Available for installation
- **User Account**: Should be run as a regular user (not root) for security

## Installation Methods

### Method 1: Direct Download (Recommended)

1. **Download the script files:**
   ```bash
   # Create a directory for the script
   mkdir -p ~/cyberpatriot-hardening
   cd ~/cyberpatriot-hardening
   
   # Download the main script (if available via URL)
   wget https://example.com/Cyber-Patriot_Master.sh
   
   # Or copy from USB/external source
   cp /path/to/Cyber-Patriot_Master.sh ./
   ```

2. **Make the script executable:**
   ```bash
   chmod +x Cyber-Patriot_Master.sh
   ```

3. **Verify installation:**
   ```bash
   ./Cyber-Patriot_Master.sh --help
   ```

### Method 2: Git Clone (If available)

```bash
git clone https://github.com/your-repo/cyberpatriot-hardening.git
cd cyberpatriot-hardening
chmod +x Cyber-Patriot_Master.sh
```

### Method 3: Manual Setup

1. **Create the script directory:**
   ```bash
   mkdir -p ~/cyberpatriot-hardening
   cd ~/cyberpatriot-hardening
   ```

2. **Create the main script file:**
   ```bash
   nano Cyber-Patriot_Master.sh
   # Copy and paste the script content
   ```

3. **Make executable:**
   ```bash
   chmod +x Cyber-Patriot_Master.sh
   ```

## Pre-Installation Checklist

Before running the script, ensure:

- [ ] **System Backup**: Create a full system backup or snapshot
- [ ] **README Review**: Read the desktop README file for competition requirements
- [ ] **Forensics First**: Answer any forensics questions before hardening
- [ ] **User List**: Note authorized users and administrators
- [ ] **Service List**: Identify required services that must remain running
- [ ] **Network Access**: Ensure internet connectivity for updates
- [ ] **Time Available**: Allow 45-60 minutes for complete hardening

## Installation Verification

### Check Script Integrity
```bash
# Verify script is executable
ls -la Cyber-Patriot_Master.sh

# Check script syntax
bash -n Cyber-Patriot_Master.sh

# Test script help (if available)
./Cyber-Patriot_Master.sh --help
```

### System Compatibility Check
```bash
# Check OS version
lsb_release -a

# Check sudo access
sudo -v

# Check available disk space
df -h

# Check memory
free -h
```

## Configuration

### Basic Configuration
The script uses default settings that work for most CyberPatriot scenarios. For customization:

1. **Edit configuration file:**
   ```bash
   nano config.conf
   ```

2. **Key settings to review:**
   - Unauthorized users list
   - Password policy requirements
   - Firewall settings
   - Services to disable

### Advanced Configuration
For advanced users, you can modify the script directly:

1. **Backup the original:**
   ```bash
   cp Cyber-Patriot_Master.sh Cyber-Patriot_Master.sh.backup
   ```

2. **Edit settings:**
   ```bash
   nano Cyber-Patriot_Master.sh
   ```

## First Run Setup

### Initial Run
1. **Start the script:**
   ```bash
   ./Cyber-Patriot_Master.sh
   ```

2. **Follow the interactive menu:**
   - Select option 9 for complete hardening
   - Or choose specific tasks from the menu

3. **Monitor the process:**
   - Watch for any error messages
   - Check the log file: `cyberpatriot_hardening.log`
   - Verify backups are created in `backups/` directory

### Post-Installation Verification

After running the script, verify:

```bash
# Check log file
cat cyberpatriot_hardening.log

# Verify backups
ls -la backups/

# Check system status
sudo ufw status
systemctl is-active ssh
ls -la /etc/shadow
```

## Troubleshooting Installation

### Common Issues

#### 1. Permission Denied
```bash
# Solution: Make script executable
chmod +x Cyber-Patriot_Master.sh
```

#### 2. Sudo Access Required
```bash
# Solution: Add user to sudo group
sudo usermod -aG sudo $USER
# Log out and back in
```

#### 3. Script Not Found
```bash
# Solution: Check current directory
pwd
ls -la Cyber-Patriot_Master.sh

# Or use full path
./full/path/to/Cyber-Patriot_Master.sh
```

#### 4. Syntax Errors
```bash
# Solution: Check script syntax
bash -n Cyber-Patriot_Master.sh

# Check for Windows line endings
file Cyber-Patriot_Master.sh
# If needed, convert line endings:
dos2unix Cyber-Patriot_Master.sh
```

### Recovery Procedures

#### If Installation Fails:
1. **Check logs:**
   ```bash
   cat cyberpatriot_hardening.log
   ```

2. **Restore from backups:**
   ```bash
   sudo cp backups/original_file /path/to/original
   ```

3. **Restart services:**
   ```bash
   sudo systemctl restart ssh
   sudo systemctl restart ufw
   ```

#### If System Becomes Unresponsive:
1. **Reboot the system**
2. **Check service status:**
   ```bash
   systemctl status ssh
   systemctl status ufw
   ```

3. **Restore critical files:**
   ```bash
   sudo cp backups/shadow /etc/shadow
   sudo cp backups/passwd /etc/passwd
   ```

## Windows Users (WSL)

### For Windows users with WSL:

1. **Install WSL:**
   ```powershell
   # Run as Administrator
   wsl --install
   ```

2. **Install Ubuntu:**
   - Open Microsoft Store
   - Search for "Ubuntu"
   - Install Ubuntu 22.04 LTS

3. **Run the batch file:**
   ```cmd
   run_cyberpatriot.bat
   ```

## Security Considerations

### Before Installation:
- Ensure you're on a trusted network
- Verify script integrity (checksums if available)
- Create system backups
- Test in a virtual machine first

### During Installation:
- Monitor the process for errors
- Don't interrupt the script during execution
- Keep the terminal window open

### After Installation:
- Verify all changes were applied correctly
- Test critical services (SSH, firewall)
- Review the log file for any issues
- Keep backups for recovery purposes

## Support and Maintenance

### Log Files
- **Main Log**: `cyberpatriot_hardening.log`
- **System Logs**: `/var/log/syslog`
- **Service Logs**: `journalctl -xe`

### Updates
To update the script:
1. Download the latest version
2. Backup your configuration
3. Replace the script file
4. Test in a safe environment

### Uninstallation
To remove the script:
```bash
# Remove script files
rm -rf ~/cyberpatriot-hardening

# Restore original configurations (if needed)
sudo cp backups/* /etc/
```

## Competition Preparation

### Pre-Competition Checklist:
- [ ] Script installed and tested
- [ ] Backup procedures verified
- [ ] Quick reference guide printed
- [ ] Time management plan ready
- [ ] Recovery procedures practiced

### Competition Day:
1. **Read README first**
2. **Answer forensics questions**
3. **Run complete hardening**
4. **Verify all changes**
5. **Check for penalties**

---

**Good luck with your CyberPatriot competition! 🏆**
