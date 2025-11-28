# CyberPatriot Linux Mint Hardening Master Script - Enhanced Edition

## Overview
This is a comprehensive system hardening script designed specifically for the AFA CyberPatriot competition. The script automates all essential security hardening tasks based on the CyberPatriot Ubuntu 22 Training Image Answer Key, plus additional advanced security measures for maximum protection.

## 🆕 Version 3.3 Enhanced - New Features

### Competition Optimization:
- **Automated Scoring System** - Real-time point tracking and penalties monitoring
- **Competition Timer** - 6-hour countdown with alerts
- **Profile System** - Pre-configured competition profiles (Training, Aggressive)
- **README Parser** - Automatic extraction of requirements from competition README
- **Configuration Wizard** - Interactive setup on first run
- **Revert System** - Undo specific hardening changes if needed

### Advanced Security Capabilities:
- **AppArmor Mandatory Access Controls** - Restricts program capabilities
- **Auditd File Integrity Monitoring** - Comprehensive system call monitoring
- **USB Device Restrictions** - Prevents unauthorized USB access
- **Enhanced Password Policies** - Advanced complexity requirements
- **Intrusion Detection System (AIDE)** - File integrity monitoring
- **Secure Boot Configuration** - Enhanced boot security
- **Advanced Logging & Monitoring** - Fail2ban, logwatch, rkhunter
- **Enhanced Network Security** - Advanced firewall rules and protection

## Features

### 🔍 Forensics Analysis
- Base64 decoding analysis
- Prohibited file detection (MP3, media files)
- File system analysis tools

### 👥 User Management
- Remove unauthorized users
- Manage administrator privileges
- Change weak passwords
- Add users to groups

### 🔐 Password Policies
- Set minimum password length (12 characters)
- Disable null password authentication
- Configure advanced password complexity
- Password aging and history requirements

### 🌐 Network Security
- Configure UFW firewall
- Enable SYN cookies protection
- SSH hardening (disable root login, protocol 2)
- Kernel security parameters
- Advanced TCP SYN flood protection
- IP forwarding controls

### 📁 File Permissions
- Fix critical file permissions (/etc/shadow, GRUB config)
- Secure home directories
- Set appropriate ownership

### ⚙️ Service Management
- Disable unnecessary services
- Configure SSH security
- Service status monitoring

### 🔄 System Updates
- Configure automatic updates
- Update all system packages
- Remove unnecessary packages

### 🚫 Malware/Prohibited Content
- Remove prohibited software (games, etc.)
- Delete unauthorized media files
- Clean up temporary files

### 🛡️ Advanced Security Features
- **AppArmor** - Mandatory access controls
- **Auditd** - Comprehensive audit logging
- **AIDE** - File integrity monitoring
- **Fail2ban** - Intrusion prevention
- **USB Restrictions** - Device access control
- **Secure Boot** - Enhanced boot security
- **Advanced Logging** - Comprehensive monitoring

## Usage

### Prerequisites
- Linux Mint system
- Sudo privileges
- Internet connection (for updates)

### Running the Script

1. **Make the script executable:**
   ```bash
   chmod +x CyberPatriot_Hardening.sh
   ```

2. **Run the script:**
   ```bash
   ./CyberPatriot_Hardening.sh
   ```

3. **First Run Setup:**
   - The script will prompt you to configure settings (unauthorized users, prohibited software, etc.)
   - Configuration is saved to `cyberpatriot_config.conf` for future runs
   - You can modify settings later through the Configuration Management menu

4. **Follow the interactive menu** to select specific hardening tasks or run complete hardening.

### Menu Options

1. **Forensics Analysis** - Analyze system for forensics questions
2. **User Management** - Manage user accounts and privileges
3. **Password Policies** - Configure password security
4. **Network Security** - Configure firewall and SSH
5. **File Permissions** - Fix critical file permissions
6. **Service Management** - Manage system services
7. **System Updates** - Update system and configure auto-updates
8. **Malware/Prohibited Content Removal** - Clean prohibited files/software
9. **Advanced Security Menu** - Access advanced security features (22 options)
10. **Configuration Management** - View/edit/export configuration
11. **Revert Hardening Tasks** - Undo specific hardening changes
12. **Execute All Hardening Tasks** - Run all hardening tasks automatically
13. **View Log File** - Display the hardening log
14. **Clear Log File** - Clear the log file
15. **Exit** - Exit the script

## CyberPatriot Competition Points

This script addresses all major scoring categories from the CyberPatriot Ubuntu 22 Training Image:

### High-Value Tasks (6-7 points each):
- ✅ Forensics Question 1 (Base64 decoding) - 6 pts
- ✅ Forensics Question 2 (File location) - 6 pts
- ✅ Add user to group - 7 pts
- ✅ UFW firewall enabled - 6 pts
- ✅ SSH root login disabled - 6 pts
- ✅ Prohibited MP3 files removed - 6 pts

### Medium-Value Tasks (4-5 points each):
- ✅ Remove unauthorized user - 4 pts
- ✅ User not administrator - 4 pts
- ✅ Change insecure password - 4 pts
- ✅ Minimum password length - 4 pts
- ✅ Null passwords disabled - 6 pts
- ✅ SYN cookies enabled - 5 pts
- ✅ Shadow file permissions fixed - 5 pts
- ✅ GRUB config not world readable - 5 pts
- ✅ Nginx service disabled - 5 pts
- ✅ Firefox updated - 5 pts
- ✅ Thunderbird updated - 5 pts
- ✅ Prohibited software removed - 5 pts

### Automatic Updates:
- ✅ System checks for updates daily - 6 pts

## Safety Features

- **Backup System**: All modified files are backed up before changes with verification
- **Logging**: Comprehensive logging of all actions with timestamps
- **Interactive Confirmation**: User confirmation for destructive actions
- **Error Handling**: Robust error handling and rollback capabilities
- **Root Check**: Prevents running as root for security
- **Revert Capability**: Undo specific hardening tasks if needed
- **Configuration Management**: Save, export, and import configurations

## File Structure

```
Script/
├── CyberPatriot_Hardening.sh  # Main hardening script
├── README.md                    # This documentation
├── INSTALLATION_GUIDE.md        # Installation instructions
├── QUICK_REFERENCE.md           # Quick reference guide
├── config.conf                  # Configuration template (optional)
├── run_cyberpatriot.bat         # Windows launcher for WSL
├── cyberpatriot_config.conf     # User configuration (auto-generated)
├── cyberpatriot_hardening.log   # Log file (auto-generated)
├── current_score.txt            # Scoring tracker (auto-generated)
├── backups/                     # Backup directory (auto-generated)
├── reverts/                     # Revert data (auto-generated)
├── competition_profiles/        # Competition profiles (auto-generated)
└── resources/                   # Reference materials
```

## Logging

The script creates detailed logs in `cyberpatriot_hardening.log` including:
- Timestamp of each action
- Success/failure status
- Error messages
- User confirmations

## Competition Tips

1. **Read the README first** - Always check the desktop README file for specific requirements
2. **Run forensics questions first** - Don't modify the system before answering forensics questions
3. **Use the complete hardening option** - For maximum points, use option 9
4. **Check the log file** - Review the log to ensure all tasks completed successfully
5. **Verify critical services** - Ensure required services (SSH, etc.) remain running

## Penalties to Avoid

The script helps avoid these common penalties:
- ❌ OpenSSH service stopped/removed (-5 pts)
- ❌ Firefox removed (-5 pts)
- ❌ Thunderbird removed (-5 pts)
- ❌ Perl removed (-5 pts)

## Advanced Features

- **Color-coded output** for easy reading
- **Progress indicators** for long-running tasks
- **Modular design** allowing selective hardening
- **Comprehensive error handling**
- **Backup and restore capabilities**

## Troubleshooting

### Common Issues:

1. **Permission Denied**: Ensure you have sudo privileges
2. **Service Won't Start**: Check if required dependencies are installed
3. **Firewall Issues**: Verify UFW is installed and configured correctly
4. **SSH Connection Lost**: Ensure SSH hardening doesn't lock you out

### Recovery:

If something goes wrong:
1. Check the backup directory for original files
2. Review the log file for error details
3. Restore from backups if necessary
4. Re-run specific hardening tasks

## Version Information

- **Version**: 3.3 Enhanced Edition
- **Script Name**: `CyberPatriot_Hardening.sh`
- **Compatible with**: Linux Mint 20.x, 21.x, Ubuntu 20.04+, 22.04+
- **Last Updated**: 2024
- **Author**: AI Assistant for CyberPatriot Competition

## Disclaimer

This script is designed for educational purposes and CyberPatriot competition use. Always test in a safe environment before using on production systems. The authors are not responsible for any system damage or data loss.

## Support

For issues or questions:
1. Check the log file for detailed error information
2. Review this README for troubleshooting steps
3. Ensure all prerequisites are met
4. Test individual components before running complete hardening

---

**Good luck with your CyberPatriot competition! 🏆**
