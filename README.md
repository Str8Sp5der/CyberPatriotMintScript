# CyberPatriot Linux Mint Hardening Master Script - Enhanced Edition

## Overview
This is a comprehensive system hardening script designed specifically for the AFA CyberPatriot competition. The script automates all essential security hardening tasks based on the CyberPatriot Ubuntu 22 Training Image Answer Key, plus additional advanced security measures for maximum protection.

## 🆕 Version 6.0 - New Features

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
# CyberPatriot Hardening — Minimal README

Purpose
- A focused, safe hardening script for Linux Mint / Ubuntu variants used in CyberPatriot competitions. The active script is `CyberPatriot_Hardening.sh`.

Quick start
1. Make executable: `chmod +x CyberPatriot_Hardening.sh`
2. Run interactively: `./CyberPatriot_Hardening.sh`

What the script does (short)
- Applies conservative password policies via `/etc/login.defs` and `/etc/security/pwquality.conf`.
- Enables automatic security updates (unattended-upgrades) and safe apt sources handling.
- Uses `fail2ban` for SSH lockout rules instead of making automated PAM changes.
- Creates timestamped backups before modifying files and provides revert helpers.

Backups & archives
- Backups are saved to the repository `backups/` folder (referenced in-script as `$BACKUP_DIR`).
- Older, detailed docs have been archived to `archive/docs/` to reduce clutter.

Safety notes
- The script avoids automated PAM edits by default to reduce lockout risk. Advanced PAM helpers remain available for manual use.
- Always test changes in a VM before running on a production or competition machine.

Where to find more
- Active implementation and inline help: `CyberPatriot_Hardening.sh`
- Archived detailed docs: `archive/docs/`

Support
- Check `cyberpatriot_hardening.log` after runs for details.

Last updated: November 2025
