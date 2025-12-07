#!/usr/bin/env bash
# ==================================================================================================
# CyberPatriot Round 2 - Linux Mint 21 Hardener
# - Config-first (image-config.json) with --autopilot fallback
# - Supports --dry-run to print actions
# - --init writes a fresh image-config.json from the example template
# - Logs to ./logs/linux-YYYYmmdd-HHMMSS.log
# ==================================================================================================
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

CONFIG="./image-config.json"
AUTOPILOT=false
DRY_RUN=false
INIT_CONFIG=false
LOG_DIR="$(pwd)/logs"
LOG_FILE="$LOG_DIR/linux-$(date +%Y%m%d-%H%M%S).log"

mkdir -p "$LOG_DIR"
touch "$LOG_FILE"

log() {
  echo "[$(date '+%F %T')] $*" | tee -a "$LOG_FILE"
}

run() {
  if $DRY_RUN; then
    log "[DRY RUN] $*"
  else
    eval "$@" >>"$LOG_FILE" 2>&1
  fi
}

require_root() {
  if [[ $EUID -ne 0 ]]; then
    echo "Run as root (sudo)." >&2
    exit 1
  fi
}

usage() {
  cat <<EOF
Usage: sudo bash linux_mint.sh [OPTIONS]

Options:
  --config PATH    Use a specific JSON config file (default: ./image-config.json)
  --autopilot      Skip the interactive wizard and use safe defaults if needed
  --dry-run        Do not change anything, just log what would be done
  --init           Generate image-config.schema.json, image-config.example.json,
                   image-config.example.jsonc and image-config.json from
                   embedded templates, then exit
  -h, --help       Show this help message and exit

Typical flow:
  1) sudo bash linux_mint.sh --init
  2) Edit image-config.json (using image-config.example.jsonc as a guide)
  3) sudo bash linux_mint.sh
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --config) CONFIG="$2"; shift 2;;
    --autopilot) AUTOPILOT=true; shift;;
    --dry-run) DRY_RUN=true; shift;;
    --init) INIT_CONFIG=true; shift;;
    -h|--help) usage; exit 0;;
    *) echo "Unknown arg: $1"; usage; exit 1;;
  esac
done

require_root

init_config_file() {
  log "Initializing image-config files from embedded templates..."
  if [[ -f "$CONFIG" ]]; then
    cp "$CONFIG" "${CONFIG}.bak.$(date +%Y%m%d-%H%M%S)"
    log "Existing $CONFIG backed up."
  fi

  # 1) Schema
  cat >"./image-config.schema.json" <<'EOF_SCHEMA'
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "CyberPatriot Image Config",
  "type": "object",
  "additionalProperties": false,
  "properties": {
    "imageKind": {
      "type": "string",
      "description": "High-level image type: windows (workstation), linux (desktop/server), server (Windows Server), or dc (domain controller)",
      "enum": ["windows", "linux", "server", "dc"]
    },
    "shared": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "dryRun": { "type": "boolean", "default": false },
        "logLevel": {
          "type": "string",
          "enum": ["info", "debug"],
          "default": "info"
        }
      },
      "default": {}
    },
    "windows": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "authorizedAdmins": {
          "type": "array",
          "items": { "type": "string", "minLength": 1 },
          "default": []
        },
        "authorizedUsers": {
          "type": "array",
          "items": { "type": "string", "minLength": 1 },
          "default": []
        },
        "services": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "rdp": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "iis": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "ftp": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "smtp": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "ssh": { "enum": ["enable", "disable"], "default": "disable" }
          },
          "default": {}
        },
        "ports": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "rdp": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 3389 },
            "ssh": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 22 },
            "http": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 80 },
            "https": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 443 },
            "ftp": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 21 },
            "smtp": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 25 }
          },
          "default": {}
        },
        "firewall": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "blockInboundNotMatchingRule": { "type": "boolean", "default": true }
          },
          "default": {}
        },
        "ipv6Disable": { "type": "boolean", "default": true },
        "removeShares": { "type": "boolean", "default": true },
        "dangerousToggles": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "disableSpoolerOnServer": { "type": "boolean", "default": true },
            "disableWinRM": { "type": "boolean", "default": true },
            "disableSMBv1": { "type": "boolean", "default": true }
          },
          "default": {}
        },
        "remoteAssistance": {
          "type": "string",
          "enum": ["enable", "disable"],
          "default": "disable"
        },
        "rdp": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "keep": { "type": "boolean", "default": false },
            "requireSecureRpc": { "type": "boolean", "default": true },
            "tlsSecurityLayer": { "type": "integer", "enum": [0, 1, 2], "default": 2 },
            "nla": { "type": "boolean", "default": true }
          },
          "default": {}
        },
        "browser": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "preferred": {
              "type": "string",
              "enum": ["keep", "firefox", "chrome"],
              "default": "keep"
            },
            "removeOthers": { "type": "boolean", "default": false },
            "firefoxPolicies": { "type": "boolean", "default": true },
            "disableFirefoxAccounts": { "type": "boolean", "default": false }
          },
          "default": {}
        },
        "aliases": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "mode": {
              "type": "string",
              "enum": ["remove-all-except-allowlist", "remove-known-bad"],
              "default": "remove-all-except-allowlist"
            },
            "allowlist": {
              "type": "array",
              "items": { "type": "string" },
              "default": []
            }
          },
          "default": {}
        },
        "media": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "userDeletion": {
              "type": "object",
              "additionalProperties": false,
              "properties": {
                "mode": {
                  "type": "string",
                  "enum": ["off", "quarantine", "delete"],
                  "default": "quarantine"
                },
                "includeExtensions": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["mp3","mp4","wav","avi","mkv","flac","mov","wmv"]
                },
                "target": {
                  "type": "string",
                  "enum": ["userProfilesOnly", "entireDrive"],
                  "default": "userProfilesOnly"
                },
                "quarantinePath": {
                  "type": "string",
                  "default": "C:\\\\Quarantine"
                },
                "allowlistPaths": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["C:\\\\Windows\\\\Web\\\\","C:\\\\Windows\\\\Media\\\\"]
                },
                "allowlistPatterns": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["*CyberPatriot*"]
                }
              },
              "default": {}
            }
          },
          "default": {}
        },
        "dcMode": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "enable": { "type": "boolean", "default": false },
            "dnsHarden": { "type": "boolean", "default": true },
            "dhcpHarden": { "type": "boolean", "default": true }
          },
          "default": {}
        }
      },
      "default": {}
    },
    "server": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "authorizedAdmins": {
          "type": "array",
          "items": { "type": "string", "minLength": 1 },
          "default": []
        },
        "authorizedUsers": {
          "type": "array",
          "items": { "type": "string", "minLength": 1 },
          "default": []
        },
        "services": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "rdp": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "iis": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "ftp": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "smtp": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "ssh": { "enum": ["enable", "disable"], "default": "disable" }
          },
          "default": {}
        },
        "ports": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "rdp": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 3389 },
            "ssh": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 22 },
            "http": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 80 },
            "https": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 443 },
            "ftp": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 21 },
            "smtp": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 25 }
          },
          "default": {}
        },
        "firewall": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "blockInboundNotMatchingRule": { "type": "boolean", "default": true }
          },
          "default": {}
        },
        "ipv6Disable": { "type": "boolean", "default": true },
        "removeShares": { "type": "boolean", "default": true },
        "dangerousToggles": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "disableSpoolerOnServer": { "type": "boolean", "default": true },
            "disableWinRM": { "type": "boolean", "default": true },
            "disableSMBv1": { "type": "boolean", "default": true }
          },
          "default": {}
        },
        "remoteAssistance": {
          "type": "string",
          "enum": ["enable", "disable"],
          "default": "disable"
        },
        "rdp": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "keep": { "type": "boolean", "default": false },
            "requireSecureRpc": { "type": "boolean", "default": true },
            "tlsSecurityLayer": { "type": "integer", "enum": [0, 1, 2], "default": 2 },
            "nla": { "type": "boolean", "default": true }
          },
          "default": {}
        },
        "browser": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "preferred": {
              "type": "string",
              "enum": ["keep", "firefox", "chrome"],
              "default": "keep"
            },
            "removeOthers": { "type": "boolean", "default": false },
            "firefoxPolicies": { "type": "boolean", "default": true },
            "disableFirefoxAccounts": { "type": "boolean", "default": false }
          },
          "default": {}
        },
        "aliases": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "mode": {
              "type": "string",
              "enum": ["remove-all-except-allowlist", "remove-known-bad"],
              "default": "remove-all-except-allowlist"
            },
            "allowlist": {
              "type": "array",
              "items": { "type": "string" },
              "default": []
            }
          },
          "default": {}
        },
        "media": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "userDeletion": {
              "type": "object",
              "additionalProperties": false,
              "properties": {
                "mode": {
                  "type": "string",
                  "enum": ["off", "quarantine", "delete"],
                  "default": "quarantine"
                },
                "includeExtensions": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["mp3","mp4","wav","avi","mkv","flac","mov","wmv"]
                },
                "target": {
                  "type": "string",
                  "enum": ["userProfilesOnly", "entireDrive"],
                  "default": "userProfilesOnly"
                },
                "quarantinePath": {
                  "type": "string",
                  "default": "C:\\\\Quarantine"
                },
                "allowlistPaths": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["C:\\\\Windows\\\\Web\\\\","C:\\\\Windows\\\\Media\\\\"]
                },
                "allowlistPatterns": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["*CyberPatriot*"]
                }
              },
              "default": {}
            }
          },
          "default": {}
        },
        "dcMode": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "enable": { "type": "boolean", "default": false },
            "dnsHarden": { "type": "boolean", "default": true },
            "dhcpHarden": { "type": "boolean", "default": true }
          },
          "default": {}
        }
      },
      "default": {}
    },
    "linux": {
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "authorizedAdmins": {
          "type": "array",
          "items": { "type": "string", "minLength": 1 },
          "default": []
        },
        "authorizedUsers": {
          "type": "array",
          "items": { "type": "string", "minLength": 1 },
          "default": []
        },
        "services": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "apache2": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "nginx": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "samba": { "enum": ["enable", "disable", "preserve"], "default": "disable" },
            "vsftpd": { "enum": ["enable", "disable"], "default": "disable" },
            "pop3": { "enum": ["enable", "disable"], "default": "disable" },
            "smtp": { "enum": ["enable", "disable"], "default": "disable" },
            "ssh": { "enum": ["enable", "disable"], "default": "enable" }
          },
          "default": {}
        },
        "ports": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "ssh": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 22 },
            "http": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 80 },
            "https": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 443 },
            "smtp": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 25 },
            "pop3": { "type": "integer", "minimum": 1, "maximum": 65535, "default": 110 }
          },
          "default": {}
        },
        "ssh": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "passwordAuth": { "type": "boolean", "default": false },
            "pubkeyAuth": { "type": "boolean", "default": true },
            "permitRootLogin": { "type": "boolean", "default": false }
          },
          "default": {}
        },
        "ufw": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "defaultDenyIncoming": { "type": "boolean", "default": true },
            "allow": {
              "type": "array",
              "items": { "type": "string" },
              "default": ["OpenSSH", "80/tcp", "443/tcp"]
            }
          },
          "default": {}
        },
        "ipv6Disable": { "type": "boolean", "default": true },
        "sysctl": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "aslr": { "type": "integer", "enum": [0, 1, 2], "default": 2 },
            "ipv4Forwarding": { "type": "boolean", "default": false },
            "tcpSyncookies": { "type": "boolean", "default": true },
            "restrictPerfEvents": { "type": "boolean", "default": true }
          },
          "default": {}
        },
        "browser": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "preferred": {
              "type": "string",
              "enum": ["keep", "firefox", "chromium", "chrome"],
              "default": "keep"
            },
            "removeOthers": { "type": "boolean", "default": false },
            "firefoxPolicies": { "type": "boolean", "default": true },
            "chromiumPolicies": { "type": "boolean", "default": true },
            "disableFirefoxAccounts": { "type": "boolean", "default": false }
          },
          "default": {}
        },
        "aliases": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "mode": {
              "type": "string",
              "enum": ["remove-all-except-allowlist", "remove-known-bad"],
              "default": "remove-all-except-allowlist"
            },
            "allowlist": {
              "type": "array",
              "items": { "type": "string" },
              "default": []
            }
          },
          "default": {}
        },
        "media": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "userDeletion": {
              "type": "object",
              "additionalProperties": false,
              "properties": {
                "mode": {
                  "type": "string",
                  "enum": ["off", "quarantine", "delete"],
                  "default": "quarantine"
                },
                "includeExtensions": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["mp3","mp4","wav","avi","mkv","flac","mov","wmv"]
                },
                "target": {
                  "type": "string",
                  "enum": ["userHomesOnly", "entireFilesystem"],
                  "default": "userHomesOnly"
                },
                "quarantinePath": {
                  "type": "string",
                  "default": "/root/Quarantine"
                },
                "skipSystemPaths": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": [
                    "/usr/share/backgrounds",
                    "/usr/share/wallpapers",
                    "/usr/share/sounds"
                  ]
                },
                "allowlistPatterns": {
                  "type": "array",
                  "items": { "type": "string" },
                  "default": ["*CyberPatriot*"]
                }
              },
              "default": {}
            }
          },
          "default": {}
        },
        "web": {
          "type": "object",
          "additionalProperties": false,
          "properties": {
            "hardenApache": { "type": "boolean", "default": true },
            "cleanStudentData": { "type": "boolean", "default": true },
            "cleanDebugPages": { "type": "boolean", "default": true },
            "pathsToDelete": {
              "type": "array",
              "items": { "type": "string" },
              "default": []
            }
          },
          "default": {}
        }
      },
      "default": {}
    }
  },
  "required": ["imageKind"]
}
EOF_SCHEMA

  # 2) Strict example JSON
  cat >"./image-config.example.json" <<'EOF_EXAMPLE'
{
  "$schema": "./image-config.schema.json",
  "imageKind": "windows",
  "shared": {
    "dryRun": false,
    "logLevel": "info"
  },
  "windows": {
    "authorizedAdmins": ["CyberPatriot"],
    "authorizedUsers": [],
    "services": {
      "rdp": "disable",
      "iis": "disable",
      "ftp": "disable",
      "smtp": "disable",
      "ssh": "disable"
    },
    "ports": {
      "rdp": 3389,
      "ssh": 22,
      "http": 80,
      "https": 443,
      "ftp": 21,
      "smtp": 25
    },
    "firewall": {
      "blockInboundNotMatchingRule": true
    },
    "ipv6Disable": true,
    "removeShares": true,
    "dangerousToggles": {
      "disableSpoolerOnServer": true,
      "disableWinRM": true,
      "disableSMBv1": true
    },
    "remoteAssistance": "disable",
    "rdp": {
      "keep": false,
      "requireSecureRpc": true,
      "tlsSecurityLayer": 2,
      "nla": true
    },
    "browser": {
      "preferred": "keep",
      "removeOthers": false,
      "firefoxPolicies": true,
      "disableFirefoxAccounts": false
    },
    "aliases": {
      "mode": "remove-all-except-allowlist",
      "allowlist": []
    },
    "media": {
      "userDeletion": {
        "mode": "quarantine",
        "includeExtensions": [
          "mp3",
          "mp4",
          "wav",
          "avi",
          "mkv",
          "flac",
          "mov",
          "wmv"
        ],
        "target": "userProfilesOnly",
        "quarantinePath": "C:\\\\Quarantine",
        "allowlistPaths": [
          "C:\\\\Windows\\\\Web\\\\",
          "C:\\\\Windows\\\\Media\\\\"
        ],
        "allowlistPatterns": [
          "*CyberPatriot*"
        ]
      }
    },
    "dcMode": {
      "enable": false,
      "dnsHarden": true,
      "dhcpHarden": true
    }
  },
  "server": {
    "authorizedAdmins": ["CyberPatriot"],
    "authorizedUsers": [],
    "services": {
      "rdp": "disable",
      "iis": "disable",
      "ftp": "disable",
      "smtp": "disable",
      "ssh": "disable"
    },
    "ports": {
      "rdp": 3389,
      "ssh": 22,
      "http": 80,
      "https": 443,
      "ftp": 21,
      "smtp": 25
    },
    "firewall": {
      "blockInboundNotMatchingRule": true
    },
    "ipv6Disable": true,
    "removeShares": true,
    "dangerousToggles": {
      "disableSpoolerOnServer": true,
      "disableWinRM": true,
      "disableSMBv1": true
    },
    "remoteAssistance": "disable",
    "rdp": {
      "keep": false,
      "requireSecureRpc": true,
      "tlsSecurityLayer": 2,
      "nla": true
    },
    "browser": {
      "preferred": "keep",
      "removeOthers": false,
      "firefoxPolicies": true,
      "disableFirefoxAccounts": false
    },
    "aliases": {
      "mode": "remove-all-except-allowlist",
      "allowlist": []
    },
    "media": {
      "userDeletion": {
        "mode": "quarantine",
        "includeExtensions": [
          "mp3",
          "mp4",
          "wav",
          "avi",
          "mkv",
          "flac",
          "mov",
          "wmv"
        ],
        "target": "userProfilesOnly",
        "quarantinePath": "C:\\\\Quarantine",
        "allowlistPaths": [
          "C:\\\\Windows\\\\Web\\\\",
          "C:\\\\Windows\\\\Media\\\\"
        ],
        "allowlistPatterns": [
          "*CyberPatriot*"
        ]
      }
    },
    "dcMode": {
      "enable": false,
      "dnsHarden": true,
      "dhcpHarden": true
    }
  },
  "linux": {
    "authorizedAdmins": ["CyberPatriot"],
    "authorizedUsers": [],
    "services": {
      "apache2": "disable",
      "nginx": "disable",
      "samba": "disable",
      "vsftpd": "disable",
      "pop3": "disable",
      "smtp": "disable",
      "ssh": "enable"
    },
    "ports": {
      "ssh": 22,
      "http": 80,
      "https": 443,
      "smtp": 25,
      "pop3": 110
    },
    "ssh": {
      "passwordAuth": false,
      "pubkeyAuth": true,
      "permitRootLogin": false
    },
    "ufw": {
      "defaultDenyIncoming": true,
      "allow": [
        "OpenSSH",
        "80/tcp",
        "443/tcp"
      ]
    },
    "ipv6Disable": true,
    "sysctl": {
      "aslr": 2,
      "ipv4Forwarding": false,
      "tcpSyncookies": true,
      "restrictPerfEvents": true
    },
    "browser": {
      "preferred": "keep",
      "removeOthers": false,
      "firefoxPolicies": true,
      "chromiumPolicies": true,
      "disableFirefoxAccounts": false
    },
    "aliases": {
      "mode": "remove-all-except-allowlist",
      "allowlist": []
    },
    "media": {
      "userDeletion": {
        "mode": "quarantine",
        "includeExtensions": [
          "mp3",
          "mp4",
          "wav",
          "avi",
          "mkv",
          "flac",
          "mov",
          "wmv"
        ],
        "target": "userHomesOnly",
        "quarantinePath": "/root/Quarantine",
        "skipSystemPaths": [
          "/usr/share/backgrounds",
          "/usr/share/wallpapers",
          "/usr/share/sounds"
        ],
        "allowlistPatterns": [
          "*CyberPatriot*"
        ]
      }
    },
    "web": {
      "hardenApache": true,
      "cleanStudentData": true,
      "cleanDebugPages": true,
      "pathsToDelete": []
    }
  }
}
EOF_EXAMPLE

  # 3) Commented JSONC example for humans
  cat >"./image-config.example.jsonc" <<'EOF_JSONC'
{
  "$schema": "./image-config.schema.json",
  "imageKind": "windows", // windows|linux|server|dc : what type of image you are hardening
  "shared": {
    "dryRun": false,      // when true, scripts only log what they would do
    "logLevel": "info"    // info|debug : controls how verbose logs are
  },
  "windows": {
    "authorizedAdmins": ["CyberPatriot"], // local accounts that ARE allowed to be admins
    "authorizedUsers": [],                // local accounts that are allowed but should NOT be admins
    "services": {
      "rdp": "disable", // Remote Desktop (GUI remote login): disable|enable|preserve
      "iis": "disable", // IIS Web Server (HTTP/HTTPS): disable|enable|preserve
      "ftp": "disable", // FTP service on Windows Server: disable|enable|preserve
      "smtp": "disable", // SMTP mail service (IIS/SMTP): disable|enable|preserve
      "ssh": "disable"  // OpenSSH server (remote shell): enable|disable
    },
    "ports": {
      "rdp": 3389,     // RDP listening port (change if README says so)
      "ssh": 22,       // OpenSSH listening port
      "http": 80,      // Web server HTTP port
      "https": 443,    // Web server HTTPS port
      "ftp": 21,
      "smtp": 25
    },
    "firewall": {
      "blockInboundNotMatchingRule": true // if true, inbound traffic must match a rule or be blocked
    },
    "ipv6Disable": true,  // disable IPv6 networking on this host (unless README says otherwise)
    "removeShares": true, // remove non-default SMB shares (keeps ADMIN$, C$, IPC$, etc.)
    "dangerousToggles": {
      "disableSpoolerOnServer": true, // on servers, disable Print Spooler to reduce attack surface
      "disableWinRM": true,           // disable PowerShell remoting / WinRM by default
      "disableSMBv1": true            // disable old SMBv1 (needed for many server keys)
    },
    "remoteAssistance": "disable", // disable|enable : Windows Remote Assistance
    "rdp": {
      "keep": false,            // true = leave RDP enabled; false = script disables RDP
      "requireSecureRpc": true, // NLA + secure RPC (required by some answer keys)
      "tlsSecurityLayer": 2,    // 0 = RDP Security, 1 = Negotiate, 2 = SSL/TLS only
      "nla": true               // Network Level Authentication required
    },
    "browser": {
      "preferred": "keep",        // keep|firefox|chrome : which browser to keep if removeOthers=true
      "removeOthers": false,      // if true, uninstall other browsers using winget where possible
      "firefoxPolicies": true,    // enforce Firefox enterprise policies if Firefox is installed
      "disableFirefoxAccounts": false // if true, disable Firefox Sync / Firefox Accounts
    },
    "aliases": {
      "mode": "remove-all-except-allowlist", // remove-all-except-allowlist|remove-known-bad : how aggressively to clean aliases
      "allowlist": []                        // list of alias names that are allowed to survive
    },
    "media": {
      "userDeletion": {
        "mode": "quarantine", // off|quarantine|delete : what to do with found media files
        "includeExtensions": ["mp3","mp4","wav","avi","mkv","flac","mov","wmv"], // media extensions to search for
        "target": "userProfilesOnly", // userProfilesOnly|entireDrive (not recommended) : where to search
        "quarantinePath": "C:\\Quarantine", // where to move media if mode=quarantine
        "allowlistPaths": ["C:\\Windows\\Web\\","C:\\Windows\\Media\\"], // never touch media in these folders
        "allowlistPatterns": ["*CyberPatriot*"] // wildcard patterns for allowed filenames
      }
    },
    "dcMode": {
      "enable": false,      // set true only on domain controllers when keys mention DC hardening
      "dnsHarden": true,    // apply minimal safe DNS hardening if DNS role is installed
      "dhcpHarden": true    // placeholder for DHCP hardening (not heavily used yet)
    }
  },
  "server": {
    "authorizedAdmins": ["CyberPatriot"], // same as windows section but for server/DC-specific tuning
    "authorizedUsers": [],
    "services": {
      "rdp": "disable", // Remote Desktop (GUI remote login)
      "iis": "disable", // IIS Web Server
      "ftp": "disable", // FTP service
      "smtp": "disable", // SMTP service
      "ssh": "disable"  // OpenSSH server
    },
    "ports": {
      "rdp": 3389,     // change if README requires
      "ssh": 22,       // OpenSSH on Windows
      "http": 80,      // IIS HTTP
      "https": 443,    // IIS HTTPS
      "ftp": 21,
      "smtp": 25
    },
    "firewall": { "blockInboundNotMatchingRule": true }, // same meaning as windows.firewall
    "ipv6Disable": true,
    "removeShares": true,
    "dangerousToggles": {
      "disableSpoolerOnServer": true,
      "disableWinRM": true,
      "disableSMBv1": true
    },
    "remoteAssistance": "disable", // remote assistance on servers (usually disabled)
    "rdp": {
      "keep": false,
      "requireSecureRpc": true,
      "tlsSecurityLayer": 2,
      "nla": true
    },
    "browser": {
      "preferred": "keep", // same semantics as windows.browser
      "removeOthers": false,
      "firefoxPolicies": true,
      "disableFirefoxAccounts": false
    },
    "aliases": {
      "mode": "remove-all-except-allowlist", // remove-all-except-allowlist|remove-known-bad
      "allowlist": []
    },
    "media": {
      "userDeletion": {
        "mode": "quarantine", // off|quarantine|delete
        "includeExtensions": ["mp3","mp4","wav","avi","mkv","flac","mov","wmv"],
        "target": "userProfilesOnly", // userProfilesOnly|entireDrive (not recommended)
        "quarantinePath": "C:\\Quarantine",
        "allowlistPaths": ["C:\\Windows\\Web\\","C:\\Windows\\Media\\"],
        "allowlistPatterns": ["*CyberPatriot*"]
      }
    },
    "dcMode": { "enable": false, "dnsHarden": true, "dhcpHarden": true }
  },
  "linux": {
    "authorizedAdmins": ["CyberPatriot"], // local users that ARE allowed to be admins (sudo)
    "authorizedUsers": [],               // local users allowed but not as admins
    "services": {
      "apache2": "disable", // Apache HTTP server: enable|disable|preserve
      "nginx": "disable",   // Nginx web server: enable|disable|preserve
      "samba": "disable",   // SMB file sharing daemon: enable|disable|preserve
      "vsftpd": "disable",  // FTP daemon: enable|disable
      "pop3": "disable",    // POP3 mail service (e.g., dovecot): disable|enable
      "smtp": "disable",    // SMTP service (postfix/exim4): disable|enable
      "ssh": "enable"       // OpenSSH server: enable|disable
    },
    "ports": {
      "ssh": 22,   // SSH port (change if README wants non-default)
      "http": 80,  // HTTP port for Apache/Nginx
      "https": 443,// HTTPS port for Apache/Nginx
      "smtp": 25,  // SMTP port
      "pop3": 110  // POP3 port
    },
    "ssh": {
      "passwordAuth": false,          // allow SSH password login
      "pubkeyAuth": true,             // allow SSH key-based login
      "permitRootLogin": false        // permit root login over SSH
    },
    "ufw": {
      "defaultDenyIncoming": true,    // UFW default policy: deny all inbound
      "allow": ["OpenSSH","80/tcp","443/tcp"] // extra firewall rules to open
    },
    "ipv6Disable": true,
    "sysctl": {
      "aslr": 2,               // Address Space Layout Randomization level (2 = full)
      "ipv4Forwarding": false, // allow kernel to route IPv4 between interfaces
      "tcpSyncookies": true,   // enable TCP SYN cookies (DoS protection)
      "restrictPerfEvents": true // restrict perf events to root only
    },
    "browser": {
      "preferred": "keep", // keep|firefox|chromium|chrome : which browser to keep when removeOthers=true
      "removeOthers": false,        // if true, remove non-preferred browsers with apt
      "firefoxPolicies": true,      // enforce Firefox policies on Linux if Firefox exists
      "chromiumPolicies": true,     // enforce Chromium/Chrome policies
      "disableFirefoxAccounts": false // disable Firefox Sync/Accounts
    },
    "aliases": {
      "mode": "remove-all-except-allowlist", // remove-all-except-allowlist|remove-known-bad
      "allowlist": []                        // alias names that should NOT be removed
    },
    "media": {
      "userDeletion": {
        "mode": "quarantine", // off|quarantine|delete : what to do with user media files
        "includeExtensions": ["mp3","mp4","wav","avi","mkv","flac","mov","wmv"], // media extensions
        "target": "userHomesOnly", // userHomesOnly|entireFilesystem (not recommended)
        "quarantinePath": "/root/Quarantine", // where to move media if mode=quarantine
        "skipSystemPaths": [
          "/usr/share/backgrounds",
          "/usr/share/wallpapers",
          "/usr/share/sounds"
        ],
        "allowlistPatterns": ["*CyberPatriot*"] // wildcard patterns for allowed filenames
      }
    },
    "web": {
      "hardenApache": true,   // apply secure Apache defaults (ServerTokens/Signature/Trace)
      "cleanStudentData": true, // used in some custom images that store student data in web root
      "cleanDebugPages": true,  // remove leftover debug/test pages
      "pathsToDelete": []       // explicit extra web paths to delete (if needed)
    }
  }
}
EOF_JSONC

  # 4) Real config they edit = strict example JSON
  cp "./image-config.example.json" "$CONFIG"
  log "Wrote image-config.schema.json, image-config.example.json, image-config.example.jsonc and image-config.json"
}

if $INIT_CONFIG; then
  init_config_file
  log "Config init complete. Edit $CONFIG as needed, then re-run without --init."
  exit 0
fi

if [[ ! -f "$CONFIG" ]]; then
  log "error: Configuration file $CONFIG not found. Creating a default one for you."
  init_config_file
  log "A default config was created at $CONFIG. Please edit it for this image, then re-run the script."
  exit 1
fi

# ------------------------------ config ------------------------------
AUTHORIZED_ADMINS=()
AUTHORIZED_USERS=()
KEEP_SSH=true
IPV6_DISABLE=true
PRESERVE_SERVICES=()
ENABLE_SERVICES=()
DISABLE_SERVICES=()

# SSH / ports / media / aliases (config-driven; with sane defaults)
SSH_PASSWORD_AUTH=false
SSH_PUBKEY_AUTH=true
SSH_PERMIT_ROOT_LOGIN=false
PORT_SSH=22
PORT_HTTP=80
PORT_HTTPS=443
PORT_SMTP=25
PORT_POP3=110

MEDIA_MODE="off"            # off|quarantine|delete
MEDIA_TARGET="userHomesOnly" # userHomesOnly|entireFilesystem
MEDIA_QUARANTINE="/root/Quarantine"
MEDIA_EXTENSIONS=("mp3" "mp4" "wav" "avi" "mkv" "flac" "mov" "wmv")
MEDIA_SKIP_PATHS=("/usr/share/backgrounds" "/usr/share/wallpapers" "/usr/share/sounds")
MEDIA_ALLOWLIST_PATTERNS=("*CyberPatriot*")

ALIASES_MODE="remove-all-except-allowlist"
ALIASES_ALLOWLIST=()

BROWSER_FIREFOX_POLICIES=true
BROWSER_CHROMIUM_POLICIES=true
DISABLE_FIREFOX_ACCOUNTS=false
BROWSER_PREFERRED="keep"
BROWSER_REMOVE_OTHERS=false

# FTP options (vsftpd) - configurable via .linux.ftp in image-config.json
FTP_ROOT_DIR="/srv/ftp"
FTP_ANON_ENABLED=false
FTP_CHROOT_LOCAL=true
FTP_WRITE_ENABLED=false

have_jq=false
if command -v jq >/dev/null 2>&1; then have_jq=true; fi

# If a config file exists but jq is missing, install jq to honor config-first flow
if [[ -f "$CONFIG" ]] && ! $have_jq; then
  log "jq not found; installing to parse $CONFIG"
  run "apt-get update -y"
  run "apt-get install -y jq"
  if command -v jq >/dev/null 2>&1; then have_jq=true; fi
fi

if [[ -f "$CONFIG" ]] && $have_jq; then
  log "Loading configuration from $CONFIG"
  # Prefer OS-namespaced .linux section; fall back to legacy top-level keys
  if jq -e '.linux? // empty' "$CONFIG" >/dev/null 2>&1; then
    # Namespaced config
    mapfile -t AUTHORIZED_ADMINS < <(jq -r '.linux.authorizedAdmins[]? // empty' "$CONFIG" 2>/dev/null || true)
    mapfile -t AUTHORIZED_USERS  < <(jq -r '.linux.authorizedUsers[]? // empty' "$CONFIG" 2>/dev/null || true)
    KEEP_SSH=$(jq -r '.linux.services.ssh // "enable"' "$CONFIG")
    if [[ "${KEEP_SSH,,}" == "disable" ]]; then KEEP_SSH=false; else KEEP_SSH=true; fi
    IPV6_DISABLE=$(jq -r '.linux.ipv6Disable // true' "$CONFIG")
    # SSH auth/ports
    SSH_PASSWORD_AUTH=$(jq -r '.linux.ssh.passwordAuth // false' "$CONFIG")
    SSH_PUBKEY_AUTH=$(jq -r '.linux.ssh.pubkeyAuth // true' "$CONFIG")
    SSH_PERMIT_ROOT_LOGIN=$(jq -r '.linux.ssh.permitRootLogin // false' "$CONFIG")
    PORT_SSH=$(jq -r '.linux.ports.ssh // 22' "$CONFIG")
    PORT_HTTP=$(jq -r '.linux.ports.http // 80' "$CONFIG")
    PORT_HTTPS=$(jq -r '.linux.ports.https // 443' "$CONFIG")
    PORT_SMTP=$(jq -r '.linux.ports.smtp // 25' "$CONFIG")
    PORT_POP3=$(jq -r '.linux.ports.pop3 // 110' "$CONFIG")
    # UFW services preservation
    mapfile -t PRESERVE_SERVICES < <(jq -r '.linux.services | to_entries[]? | select(.value=="preserve") | .key' "$CONFIG" 2>/dev/null || true)
    # Media
    MEDIA_MODE=$(jq -r '.linux.media.userDeletion.mode // "quarantine"' "$CONFIG")
    MEDIA_TARGET=$(jq -r '.linux.media.userDeletion.target // "userHomesOnly"' "$CONFIG")
    MEDIA_QUARANTINE=$(jq -r '.linux.media.userDeletion.quarantinePath // "/root/Quarantine"' "$CONFIG")
    mapfile -t MEDIA_EXTENSIONS < <(jq -r '.linux.media.userDeletion.includeExtensions[]? // empty' "$CONFIG" 2>/dev/null || true)
    if [[ ${#MEDIA_EXTENSIONS[@]} -eq 0 ]]; then
      MEDIA_EXTENSIONS=("mp3" "mp4" "wav" "avi" "mkv" "flac" "mov" "wmv")
    fi
    mapfile -t MEDIA_SKIP_PATHS < <(jq -r '.linux.media.userDeletion.skipSystemPaths[]? // empty' "$CONFIG" 2>/dev/null || true)
    if [[ ${#MEDIA_SKIP_PATHS[@]} -eq 0 ]]; then
      MEDIA_SKIP_PATHS=("/usr/share/backgrounds" "/usr/share/wallpapers" "/usr/share/sounds")
    fi
    mapfile -t MEDIA_ALLOWLIST_PATTERNS < <(jq -r '.linux.media.userDeletion.allowlistPatterns[]? // empty' "$CONFIG" 2>/dev/null || true)
    if [[ ${#MEDIA_ALLOWLIST_PATTERNS[@]} -eq 0 ]]; then
      MEDIA_ALLOWLIST_PATTERNS=("*CyberPatriot*")
    fi
    # Aliases
    ALIASES_MODE=$(jq -r '.linux.aliases.mode // "remove-all-except-allowlist"' "$CONFIG")
    mapfile -t ALIASES_ALLOWLIST < <(jq -r '.linux.aliases.allowlist[]? // empty' "$CONFIG" 2>/dev/null || true)
    # Browser policies
    BROWSER_FIREFOX_POLICIES=$(jq -r '.linux.browser.firefoxPolicies // true' "$CONFIG")
    BROWSER_CHROMIUM_POLICIES=$(jq -r '.linux.browser.chromiumPolicies // true' "$CONFIG")
    DISABLE_FIREFOX_ACCOUNTS=$(jq -r '.linux.browser.disableFirefoxAccounts // false' "$CONFIG")
    BROWSER_PREFERRED=$(jq -r '.linux.browser.preferred // "keep"' "$CONFIG")
    BROWSER_REMOVE_OTHERS=$(jq -r '.linux.browser.removeOthers // false' "$CONFIG")
    # FTP config
    FTP_ROOT_DIR=$(jq -r '.linux.ftp.rootDir // "/srv/ftp"' "$CONFIG")
    FTP_ANON_ENABLED=$(jq -r '.linux.ftp.anonymousEnabled // false' "$CONFIG")
    FTP_CHROOT_LOCAL=$(jq -r '.linux.ftp.chrootLocalUsers // true' "$CONFIG")
    FTP_WRITE_ENABLED=$(jq -r '.linux.ftp.writeEnabled // false' "$CONFIG")
  else
    # Legacy flat config for backwards compatibility
    mapfile -t AUTHORIZED_ADMINS < <(jq -r '.authorizedAdmins[]?' "$CONFIG" 2>/dev/null || true)
    mapfile -t AUTHORIZED_USERS  < <(jq -r '.authorizedUsers[]?' "$CONFIG" 2>/dev/null || true)
    KEEP_SSH=$(jq -r '.keepSSH // true' "$CONFIG")
    IPV6_DISABLE=$(jq -r '.ipv6Disable // true' "$CONFIG")
    mapfile -t PRESERVE_SERVICES < <(jq -r '.preserveServices[]?' "$CONFIG" 2>/dev/null || true)
    mapfile -t ENABLE_SERVICES < <(jq -r '.enableServices[]?' "$CONFIG" 2>/dev/null || true)
    mapfile -t DISABLE_SERVICES < <(jq -r '.disableServices[]?' "$CONFIG" 2>/dev/null || true)
    # Merge 'services' map if present
    if jq -e '.services? // empty' "$CONFIG" >/dev/null 2>&1; then
      for key in ftp smtp telnet snmp apache2 nginx samba vsftpd ssh postfix exim4; do
        val=$(jq -r ".services.${key} // empty" "$CONFIG")
        case "${val,,}" in
          enable)
            case "$key" in
              ftp) ENABLE_SERVICES+=("vsftpd"); PRESERVE_SERVICES+=("vsftpd");;
              smtp) ENABLE_SERVICES+=("postfix"); PRESERVE_SERVICES+=("postfix");;
              *) ENABLE_SERVICES+=("$key"); PRESERVE_SERVICES+=("$key");;
            esac
            ;;
          disable)
            case "$key" in
              ftp) DISABLE_SERVICES+=("vsftpd");;
              smtp) DISABLE_SERVICES+=("postfix");;
              *) DISABLE_SERVICES+=("$key");;
            esac
            ;;
          preserve)
            case "$key" in
              ftp) PRESERVE_SERVICES+=("vsftpd");;
              smtp) PRESERVE_SERVICES+=("postfix");;
              *) PRESERVE_SERVICES+=("$key");;
            esac
            ;;
        esac
      done
    fi
  fi
elif ! $AUTOPILOT; then
  echo "Quick wizard (press Enter for defaults)"
  read -r -p "Admins (comma-separated) []: " admins
  read -r -p "Users (comma-separated) []: " users
  read -r -p "Keep SSH (y/N) [y]: " keep_ssh
  read -r -p "Disable IPv6 (Y/n) [Y]: " dis_ipv6
  read -r -p "Services to preserve (comma-separated, e.g., apache2,nginx,samba) []: " preserve
  read -r -p "Services to enable (comma-separated) []: " enable_s
  read -r -p "Services to disable (comma-separated) []: " disable_s
  [[ -n "${admins:-}" ]] && IFS=',' read -r -a AUTHORIZED_ADMINS <<< "$admins"
  [[ -n "${users:-}" ]] && IFS=',' read -r -a AUTHORIZED_USERS <<< "$users"
  [[ "$keep_ssh" =~ ^[Nn]$ ]] && KEEP_SSH=false || KEEP_SSH=true
  [[ "$dis_ipv6" =~ ^[Nn]$ ]] && IPV6_DISABLE=false || IPV6_DISABLE=true
  [[ -n "${preserve:-}" ]] && IFS=',' read -r -a PRESERVE_SERVICES <<< "$preserve"
  [[ -n "${enable_s:-}" ]] && IFS=',' read -r -a ENABLE_SERVICES <<< "$enable_s"
  [[ -n "${disable_s:-}" ]] && IFS=',' read -r -a DISABLE_SERVICES <<< "$disable_s"
else
  log "Autopilot with defaults."
fi

# ------------------------------ helpers ------------------------------
user_ids_to_manage() {
  # List human users (UID >= 1000; excluding nobody)
  awk -F: '($3 >= 1000 && $1 != "nobody"){print $1}' /etc/passwd
}

in_array() {
  local needle="$1"; shift
  for x in "$@"; do [[ "$x" == "$needle" ]] && return 0; done
  return 1
}

preserve_service() {
  local svc="$1"
  for s in "${PRESERVE_SERVICES[@]}"; do
    [[ "$s" == "$svc" ]] && return 0
  done
  return 1
}

pkg_install_if_needed() {
  local pkg="$1"
  if ! dpkg -s "$pkg" >/dev/null 2>&1; then
    run "apt-get install -y $pkg"
  fi
}

contains_ci() {
  local needle="$1"; shift
  for x in "$@"; do
    [[ "${x,,}" == "${needle,,}" ]] && return 0
  done
  return 1
}

harden_apache() {
  if [[ ! -d /etc/apache2 ]]; then
    return
  fi
  log "Applying basic Apache hardening (ServerTokens/ServerSignature/TraceEnable)"
  local conf="/etc/apache2/conf-available/security.conf"
  cat >"$conf" <<'EOF'
ServerTokens Prod
ServerSignature Off
TraceEnable Off
EOF
  run "a2enconf security 2>/dev/null || true"
  run "a2enmod headers 2>/dev/null || true"
  run "systemctl reload apache2 2>/dev/null || true"
}

harden_ftp_root() {
  if [[ -n "$FTP_ROOT_DIR" && -d "$FTP_ROOT_DIR" ]]; then
    log "Hardening FTP root directory permissions at $FTP_ROOT_DIR"
    run "chown root:root \"$FTP_ROOT_DIR\""
    run "chmod 755 \"$FTP_ROOT_DIR\""
  fi
}

configure_vsftpd() {
  if ! dpkg -s vsftpd >/dev/null 2>&1; then
    return
  fi
  local conf="/etc/vsftpd.conf"
  if [[ ! -f "$conf" ]]; then
    return
  fi
  log "Applying basic vsftpd hardening based on config"

  local set_opt
  set_opt() {
    local key="$1" val="$2"
    if grep -qE "^[#[:space:]]*$key=" "$conf"; then
      sed -i -E "s|^[#[:space:]]*$key=.*|$key=$val|" "$conf"
    else
      echo "$key=$val" >>"$conf"
    fi
  }

  local anon_val chroot_val write_val
  $FTP_ANON_ENABLED && anon_val="YES" || anon_val="NO"
  $FTP_CHROOT_LOCAL && chroot_val="YES" || chroot_val="NO"
  $FTP_WRITE_ENABLED && write_val="YES" || write_val="NO"

  set_opt "anonymous_enable" "$anon_val"
  set_opt "chroot_local_user" "$chroot_val"
  set_opt "write_enable" "$write_val"
  set_opt "local_umask" "022"
}

clean_aliases_file() {
  local file="$1"
  [[ -f "$file" ]] || return 0
  cp "$file" "${file}.bak" 2>/dev/null || true

  case "$ALIASES_MODE" in
    remove-all-except-allowlist)
      if [[ ${#ALIASES_ALLOWLIST[@]} -eq 0 ]]; then
        sed -i '/^[[:space:]]*alias[[:space:]]\+/d' "$file"
      else
        local keep_list
        keep_list=$(IFS='|'; echo "${ALIASES_ALLOWLIST[*]}")
        awk -v keep="$keep_list" '
          BEGIN { n=split(keep,k,"|") }
          /^[[:space:]]*alias[[:space:]]+/ {
            line=$0
            sub(/^[[:space:]]*alias[[:space:]]+/, "", line)
            name=line
            sub(/=.*/, "", name)
            for(i=1;i<=n;i++){
              if(name==k[i]){ print $0; next }
            }
            next
          }
          { print $0 }
        ' "${file}.bak" > "$file"
      fi
      ;;
    remove-known-bad)
      sed -i -E '/^[[:space:]]*alias[[:space:]]+(sudo|su|ssh|ls|cd|rm)=/d' "$file"
      ;;
  esac
}

handle_media() {
  if [[ "$MEDIA_MODE" == "off" ]]; then
    log "Media handling disabled by config."
    return
  fi

  log "Scanning for user media files (mode=$MEDIA_MODE, target=$MEDIA_TARGET)..."
  mkdir -p "$MEDIA_QUARANTINE"

  local roots=()
  if [[ "$MEDIA_TARGET" == "entireFilesystem" ]]; then
    roots=("/")
  else
    roots=("/home")
  fi

  for root in "${roots[@]}"; do
    for ext in "${MEDIA_EXTENSIONS[@]}"; do
      while IFS= read -r file; do
        [[ -z "$file" ]] && continue
        local skip=false
        for sp in "${MEDIA_SKIP_PATHS[@]}"; do
          if [[ "$file" == "$sp"* ]]; then
            skip=true
            break
          fi
        done
        $skip && continue
        local allowed=false
        for pat in "${MEDIA_ALLOWLIST_PATTERNS[@]}"; do
          if [[ "$file" == $pat ]]; then
            allowed=true
            break
          fi
        done
        $allowed && continue

        case "$MEDIA_MODE" in
          quarantine)
            log "Quarantining media file: $file"
            if ! $DRY_RUN; then
              local dest="$MEDIA_QUARANTINE$file"
              mkdir -p "$(dirname "$dest")" 2>/dev/null || true
              mv "$file" "$dest" 2>>"$LOG_FILE" || true
            fi
            ;;
          delete)
            log "Deleting media file: $file"
            if ! $DRY_RUN; then
              rm -f "$file" 2>>"$LOG_FILE" || true
            fi
            ;;
        esac
      done < <(find "$root" -type f -iname "*.${ext}" 2>/dev/null)
    done
  done
}

configure_browser_policies() {
  log "Configuring browser policies (Firefox/Chromium) if present"
  log "Browser preference: $BROWSER_PREFERRED (removeOthers=$BROWSER_REMOVE_OTHERS)"
  if $BROWSER_REMOVE_OTHERS; then
    case "${BROWSER_PREFERRED,,}" in
      firefox)
        run "apt-get purge -y chromium-browser chromium google-chrome-stable || true"
        ;;
      chromium|chrome)
        run "apt-get purge -y firefox || true"
        ;;
    esac
  fi

  if $BROWSER_FIREFOX_POLICIES; then
    local ff_dir="/etc/firefox/policies"
    local ff_file="$ff_dir/policies.json"
    if [[ -d "/etc/firefox" || -d "/usr/lib/firefox" ]]; then
      if ! $DRY_RUN; then
        mkdir -p "$ff_dir"
        cat >"$ff_file" <<EOF
{
  "policies": {
    "DisableFirefoxAccounts": ${DISABLE_FIREFOX_ACCOUNTS},
    "DisablePocket": true,
    "EnableTrackingProtection": {
      "Value": true,
      "Locked": true
    },
    "PasswordManagerEnabled": false,
    "DisableTelemetry": true
  }
}
EOF
      fi
      log "Firefox enterprise policies written to $ff_file"
    fi
  fi

  if $BROWSER_CHROMIUM_POLICIES; then
    local chrome_dirs=("/etc/chromium/policies/managed" "/etc/opt/chrome/policies/managed")
    local policy='{
  "SafeBrowsingEnabled": true,
  "SafeBrowsingProtectionLevel": 1,
  "DefaultPopupsSetting": 2
}'
    for d in "${chrome_dirs[@]}"; do
      if [[ -d "$d" ]]; then
        local file="$d/cyberpatriot.json"
        if ! $DRY_RUN; then
          mkdir -p "$d"
          printf '%s\n' "$policy" >"$file"
        fi
        log "Chromium/Chrome managed policy written to $file"
      fi
    done
  fi
}

# ------------------------------ core: accounts & pam ------------------------------
log "Configuring password aging defaults (/etc/login.defs)"
run "sed -i -E 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 30/' /etc/login.defs"
run "sed -i -E 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS 1/' /etc/login.defs"
run "sed -i -E 's/^PASS_WARN_AGE.*/PASS_WARN_AGE 7/' /etc/login.defs"

log "Installing pwquality and enforcing complexity"
run "apt-get update -y"
run "apt-get install -y libpam-pwquality"
PWQ_CONF=/etc/security/pwquality.conf
run "sed -i 's/^#\\?minlen.*/minlen = 12/' $PWQ_CONF"
run "sed -i 's/^#\\?dcredit.*/dcredit = -1/' $PWQ_CONF"
run "sed -i 's/^#\\?ucredit.*/ucredit = -1/' $PWQ_CONF"
run "sed -i 's/^#\\?lcredit.*/lcredit = -1/' $PWQ_CONF"
run "sed -i 's/^#\\?ocredit.*/ocredit = -1/' $PWQ_CONF"

log "Removing 'nullok' and ensuring remember=5 in PAM common-password"
run "sed -i -E 's/[[:space:]]+nullok_secure//g; s/[[:space:]]+nullok//g' /etc/pam.d/common-* 2>/dev/null || true"
run "sed -i -E 's#pam_unix.so(.*)#pam_unix.so\\1 remember=5 sha512#g' /etc/pam.d/common-password"

log "Expiring passwords and enforcing aging for real users"
for u in $(user_ids_to_manage); do
  run "chage -M 30 -m 1 -W 7 $u"
  run "chage -d 0 $u"  # force change on next login
done

log "Sudoers cleanup (keep only authorized admins in sudo group if list provided)"
if [[ ${#AUTHORIZED_ADMINS[@]} -gt 0 ]]; then
  current_sudo=$(getent group sudo | awk -F: '{print $4}' | tr ',' ' ' || true)
  for u in $current_sudo; do
    if ! in_array "$u" "${AUTHORIZED_ADMINS[@]}"; then
      run "deluser $u sudo || true"
    fi
  done
  for a in "${AUTHORIZED_ADMINS[@]}"; do
    run "id -u $a >/dev/null 2>&1 && adduser $a sudo || true"
  done
fi

if [[ ${#AUTHORIZED_USERS[@]} -gt 0 ]]; then
  for u in "${AUTHORIZED_USERS[@]}"; do
    run "id -u $u >/dev/null 2>&1 && deluser $u sudo || true"
  done
fi

log "Hardening sudoers file permissions"
run "chown root:root /etc/sudoers && chmod 440 /etc/sudoers"
run "chown -R root:root /etc/sudoers.d 2>/dev/null || true"
run "chmod -R 440 /etc/sudoers.d 2>/dev/null || true"

log "Optionally remove unauthorized users (only if allowlists provided)"
if [[ ${#AUTHORIZED_ADMINS[@]} -gt 0 || ${#AUTHORIZED_USERS[@]} -gt 0 ]]; then
  allow=("${AUTHORIZED_ADMINS[@]}" "${AUTHORIZED_USERS[@]}")
  for u in $(user_ids_to_manage); do
    if ! in_array "$u" "${allow[@]}"; then
      run "userdel -r $u || true"
    fi
  done
fi

log "Core account and PAM configuration complete."

log "Locking local root account for login"
if ! $DRY_RUN; then
  passwd -l root >/dev/null 2>&1 || true
  if command -v usermod >/dev/null 2>&1; then
    usermod -s /usr/sbin/nologin root 2>/dev/null || usermod -s /bin/false root 2>/dev/null || true
  fi
fi

log "Hardening home directory permissions (chmod 750 on user homes)"
for u in $(user_ids_to_manage); do
  home_dir=$(getent passwd "$u" | awk -F: '{print $6}')
  if [[ -d "$home_dir" ]]; then
    run "chmod 750 \"$home_dir\""
  fi
done

# ------------------------------ SSH, UFW, sysctl ------------------------------
log "Configuring SSH daemon"
SSHD=/etc/ssh/sshd_config
if $KEEP_SSH; then
  if [[ ! -f "$SSHD" ]]; then
    log "Creating base sshd_config at $SSHD"
    : > "$SSHD"
  fi

  if $DRY_RUN; then
    log "[DRY RUN] Would configure sshd: PermitRootLogin=$SSH_PERMIT_ROOT_LOGIN PasswordAuthentication=$SSH_PASSWORD_AUTH PubkeyAuthentication=$SSH_PUBKEY_AUTH Port=$PORT_SSH"
  else
    if $SSH_PERMIT_ROOT_LOGIN; then
      sed -i -E 's/^#?PermitRootLogin.*/PermitRootLogin yes/' "$SSHD" || echo "PermitRootLogin yes" >>"$SSHD"
    else
      sed -i -E 's/^#?PermitRootLogin.*/PermitRootLogin no/' "$SSHD" || echo "PermitRootLogin no" >>"$SSHD"
    fi

    if $SSH_PASSWORD_AUTH; then
      sed -i -E 's/^#?PasswordAuthentication.*/PasswordAuthentication yes/' "$SSHD" || echo "PasswordAuthentication yes" >>"$SSHD"
    else
      sed -i -E 's/^#?PasswordAuthentication.*/PasswordAuthentication no/' "$SSHD" || echo "PasswordAuthentication no" >>"$SSHD"
    fi

    if $SSH_PUBKEY_AUTH; then
      sed -i -E 's/^#?PubkeyAuthentication.*/PubkeyAuthentication yes/' "$SSHD" || echo "PubkeyAuthentication yes" >>"$SSHD"
    else
      sed -i -E 's/^#?PubkeyAuthentication.*/PubkeyAuthentication no/' "$SSHD" || echo "PubkeyAuthentication no" >>"$SSHD"
    fi

    sed -i -E 's/^#?PermitEmptyPasswords.*/PermitEmptyPasswords no/' "$SSHD" || echo "PermitEmptyPasswords no" >>"$SSHD"

    # Port override
    if grep -qE '^#?Port ' "$SSHD"; then
      sed -i -E "s/^#?Port .*/Port $PORT_SSH/" "$SSHD"
    else
      echo "Port $PORT_SSH" >>"$SSHD"
    fi
  fi

  log "SSH will remain enabled."
  pkg_install_if_needed "openssh-server"
  run "systemctl enable --now ssh"
  run "systemctl restart ssh || true"
else
  log "SSH disabled per config; skipping sshd_config hardening and stopping service."
  run "systemctl disable --now ssh || true"
fi

log "Configuring UFW firewall"
pkg_install_if_needed "ufw"
run "ufw --force reset"
run "ufw default deny incoming"
run "ufw default allow outgoing"
if $KEEP_SSH; then
  run "ufw allow OpenSSH"
  run "ufw allow ${PORT_SSH}/tcp"
fi
# If web servers are preserved, allow HTTP/S (respect custom ports if set)
if preserve_service "apache2" || preserve_service "nginx"; then
  run "ufw allow ${PORT_HTTP}/tcp"
  run "ufw allow ${PORT_HTTPS}/tcp"
fi
run "ufw --force enable"

log "Applying sysctl hardening (SYN cookies, IPv6 setting)"
SYSCTL_FILE=/etc/sysctl.d/99-cyberpatriot.conf
{
  echo "net.ipv4.tcp_syncookies = 1"
  echo "kernel.randomize_va_space = 2"
  echo "kernel.kptr_restrict = 2"
  echo "kernel.perf_event_paranoid = 3"
  echo "kernel.yama.ptrace_scope = 3"
  echo "net.ipv4.ip_forward = 0"
  if $IPV6_DISABLE; then
    echo "net.ipv6.conf.all.disable_ipv6 = 1"
    echo "net.ipv6.conf.default.disable_ipv6 = 1"
  else
    echo "net.ipv6.conf.all.disable_ipv6 = 0"
    echo "net.ipv6.conf.default.disable_ipv6 = 0"
  fi
} > "$SYSCTL_FILE"
run "sysctl -p $SYSCTL_FILE || true"

# Disable IPv6 at boot via GRUB if requested
if $IPV6_DISABLE; then
  log "Disabling IPv6 at boot via GRUB"
  run "sed -i -E 's/^(GRUB_CMDLINE_LINUX_DEFAULT=)\"([^\"]*)\"/\\1\"\\2 ipv6.disable=1\"/' /etc/default/grub"
  run "update-grub"
fi

# ------------------------------ Services and packages ------------------------------
log "Disabling unneeded network services (nginx, apache2, vsftpd, telnetd, samba)"
for svc in nginx apache2 vsftpd inetd xinetd telnet.socket telnet smbd nmbd; do
  if preserve_service "$svc"; then
    log "Preserving service $svc"
  else
    run "systemctl disable --now $svc 2>/dev/null || true"
  fi
done

log "Disabling POP3/SMTP services (dovecot, postfix, exim4) if present"
run "systemctl disable --now dovecot dovecot-pop3d dovecot-imapd 2>/dev/null || true"
run "systemctl disable --now postfix exim4 2>/dev/null || true"

# If vsftpd is enabled, harden FTP config and root directory permissions
if systemctl is-enabled vsftpd >/dev/null 2>&1; then
  configure_vsftpd
  harden_ftp_root
fi

# If requested to preserve, ensure service is installed and enabled
if preserve_service "apache2"; then
  log "Installing and enabling apache2 as requested"
  pkg_install_if_needed "apache2"
  run "systemctl enable --now apache2"
  harden_apache
fi
if preserve_service "nginx"; then
  log "Installing and enabling nginx as requested"
  pkg_install_if_needed "nginx"
  run "systemctl enable --now nginx"
fi
if preserve_service "samba"; then
  log "Installing and enabling Samba as requested"
  pkg_install_if_needed "samba"
  run "systemctl enable --now smbd nmbd"
fi

# Explicit enable/disable overrides
apply_overrides() {
  if [[ ${#ENABLE_SERVICES[@]} -eq 0 && ${#DISABLE_SERVICES[@]} -eq 0 ]]; then
    return
  fi
  log "Applying service enable/disable overrides"
  # Enable set
  for svc in "${ENABLE_SERVICES[@]}"; do
    case "${svc,,}" in
      apache2)
        pkg_install_if_needed apache2
        run "systemctl enable --now apache2"
        run "ufw allow 80/tcp"; run "ufw allow 443/tcp"
        harden_apache
        ;;
      nginx)
        pkg_install_if_needed nginx
        run "systemctl enable --now nginx"
        run "ufw allow 80/tcp"; run "ufw allow 443/tcp"
        ;;
      samba)
        pkg_install_if_needed samba
        run "systemctl enable --now smbd nmbd"
        run "ufw allow Samba"
        ;;
      vsftpd)
        pkg_install_if_needed vsftpd
        run "systemctl enable --now vsftpd"
        run "ufw allow 21/tcp"
        ;;
      telnet)
        pkg_install_if_needed telnetd || true
        run "systemctl enable --now inetd 2>/dev/null || systemctl enable --now xinetd 2>/dev/null || true"
        run "ufw allow 23/tcp"
        ;;
      ssh)
        pkg_install_if_needed openssh-server
        run "systemctl enable --now ssh"
        run "ufw allow OpenSSH"
        ;;
      snmp|snmpd)
        pkg_install_if_needed snmpd
        run "systemctl enable --now snmpd"
        run "ufw allow 161/udp"
        ;;
      postfix|smtp)
        run "DEBIAN_FRONTEND=noninteractive apt-get install -y postfix"
        run "systemctl enable --now postfix"
        run "ufw allow 25/tcp"
        ;;
    esac
  done
  # Disable set
  for svc in "${DISABLE_SERVICES[@]}"; do
    case "${svc,,}" in
      apache2|nginx|smbd|nmbd|vsftpd|telnet|ssh|snmpd|postfix)
        run "systemctl disable --now $svc 2>/dev/null || true"
        ;;
      samba)
        run "systemctl disable --now smbd nmbd 2>/dev/null || true"
        ;;
      smtp)
        run "systemctl disable --now postfix 2>/dev/null || true"
        ;;
    esac
  done
}
apply_overrides

log "Removing prohibited software (wireshark, ophcrack, aisleriot, bittorrent clients)"
run "apt-get purge -y wireshark wireshark-qt wireshark-gtk ophcrack aisleriot transmission-common transmission-gtk qbittorrent || true"
run "apt-get purge -y ettercap-common ettercap-graphical deluge hydra aircrack-ng kismet freeciv freeciv-data pvpn pnscan || true"
run "apt-get autoremove -y || true"

log "Refreshing updates and installing security updates (unattended-upgrades)"
run "apt-get update -y"
run "apt-get install -y unattended-upgrades"
cat >/etc/apt/apt.conf.d/20auto-upgrades <<'EOCFG'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Unattended-Upgrade "1";
EOCFG
run "unattended-upgrade -d || true"
run "apt-get -y --only-upgrade install chromium gimp openssh-server systemd || true"

# Lightweight auditing and intrusion throttling similar to last year's intent
log "Enabling auditd and fail2ban"
pkg_install_if_needed "auditd"
pkg_install_if_needed "fail2ban"
run "systemctl enable --now auditd"
run "systemctl enable --now fail2ban"

# ------------------------------ Files and permissions ------------------------------
log "Fixing critical file permissions"
run "chown root:root /etc/passwd && chmod 644 /etc/passwd"
run "chown root:shadow /etc/shadow && chmod 640 /etc/shadow"
if [[ -f /boot/grub/grub.cfg ]]; then
  run "chown root:root /boot/grub/grub.cfg && chmod 640 /boot/grub/grub.cfg"
fi

log "Scrubbing shell aliases per config"
clean_aliases_file "/etc/profile"
clean_aliases_file "/etc/bash.bashrc"
for f in /etc/profile.d/*.sh /home/*/.bashrc /home/*/.bash_profile /home/*/.zshrc; do
  clean_aliases_file "$f"
done

log "Ensuring AppArmor is enabled and enforcing profiles"
pkg_install_if_needed "apparmor"
pkg_install_if_needed "apparmor-utils"
run "systemctl enable --now apparmor 2>/dev/null || true"
run "aa-enforce /etc/apparmor.d/* 2>/dev/null || true"

handle_media
configure_browser_policies

log "Linux Mint hardening complete."


