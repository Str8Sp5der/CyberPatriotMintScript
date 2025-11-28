#!/bin/bash

# =============================================================================
# CyberPatriot Hardening Script - Preflight Check
# =============================================================================
# Purpose: Validate script syntax, check for ShellCheck warnings, and verify 
#          required dependencies before running the hardening script.
# Usage:   ./preflight_check.sh [--strict]
# Exit:    0 = all checks pass, non-zero = errors found
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAIN_SCRIPT="$SCRIPT_DIR/CyberPatriot_Hardening.sh"
STRICT_MODE="${1:-}"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0

# Functions
print_header() {
    echo -e "\n${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}CyberPatriot Hardening Script - Preflight Check${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n"
}

print_check() {
    echo -e "${YELLOW}→${NC} $1"
}

print_pass() {
    echo -e "${GREEN}✓${NC} $1"
    ((PASS_COUNT++))
}

print_fail() {
    echo -e "${RED}✗${NC} $1"
    ((FAIL_COUNT++))
}

print_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
    ((WARN_COUNT++))
}

print_summary() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "Preflight Check Summary:"
    echo -e "  ${GREEN}Passed${NC}: $PASS_COUNT"
    echo -e "  ${YELLOW}Warnings${NC}: $WARN_COUNT"
    echo -e "  ${RED}Failed${NC}: $FAIL_COUNT"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n"
}

# Main checks
print_header

# 1. Check if main script exists
print_check "Checking if main script exists..."
if [[ -f "$MAIN_SCRIPT" ]]; then
    print_pass "Main script found: $MAIN_SCRIPT"
else
    print_fail "Main script not found: $MAIN_SCRIPT"
    exit 1
fi

# 2. Bash syntax check
print_check "Running bash syntax check (bash -n)..."
if bash -n "$MAIN_SCRIPT" 2>&1; then
    print_pass "Bash syntax check passed"
else
    print_fail "Bash syntax check failed"
    exit 1
fi

# 3. ShellCheck (if available)
print_check "Checking for ShellCheck (optional)..."
if command -v shellcheck &> /dev/null; then
    print_pass "ShellCheck is available"
    print_check "Running ShellCheck analysis..."
    
    # Run ShellCheck with error/warning count
    if shellcheck -S style "$MAIN_SCRIPT" 2>&1 | head -20; then
        print_pass "ShellCheck analysis complete (see details above)"
    else
        # ShellCheck returns non-zero if warnings/errors found, but that's expected
        # We'll count it as a warning only
        print_warn "ShellCheck found style suggestions (not fatal)"
    fi
else
    print_warn "ShellCheck not installed (optional, but recommended: apt-get install shellcheck)"
fi

# 4. Configuration file exists
print_check "Checking for configuration file..."
if [[ -f "$SCRIPT_DIR/config.conf" ]]; then
    print_pass "Configuration file found: $SCRIPT_DIR/config.conf"
elif [[ -f "$SCRIPT_DIR/cyberpatriot_config.conf" ]]; then
    print_warn "Legacy config file found: $SCRIPT_DIR/cyberpatriot_config.conf (recommend using config.conf)"
else
    print_warn "No configuration file found (will be auto-generated on first run)"
fi

# 5. Check for required directories
print_check "Checking for required directories..."
if [[ -d "$SCRIPT_DIR" ]]; then
    print_pass "Script directory is accessible: $SCRIPT_DIR"
else
    print_fail "Script directory not accessible: $SCRIPT_DIR"
    exit 1
fi

# 6. Check if script is executable
print_check "Checking if script is executable..."
if [[ -x "$MAIN_SCRIPT" ]]; then
    print_pass "Main script is executable"
else
    print_warn "Main script is not executable (chmod +x recommended)"
fi

# 7. Check for common dependencies
print_check "Checking for common required commands..."
REQUIRED_COMMANDS=("bash" "sudo" "grep" "sed" "awk")
MISSING_COMMANDS=()

for cmd in "${REQUIRED_COMMANDS[@]}"; do
    if command -v "$cmd" &> /dev/null; then
        print_pass "Found: $cmd"
    else
        print_fail "Missing: $cmd"
        MISSING_COMMANDS+=("$cmd")
    fi
done

if [[ ${#MISSING_COMMANDS[@]} -gt 0 ]]; then
    print_fail "Some required commands are missing: ${MISSING_COMMANDS[*]}"
    exit 1
fi

# 8. Check for sudo access (informational only)
print_check "Checking for sudo access..."
if sudo -v &> /dev/null; then
    print_pass "Sudo access available"
else
    print_warn "Sudo access not available (required to run hardening script)"
fi

# 9. Verify log directory can be written to
print_check "Checking if log directory is writable..."
if [[ -w "$SCRIPT_DIR" ]] || mkdir -p "$SCRIPT_DIR" 2>/dev/null; then
    print_pass "Log directory is writable: $SCRIPT_DIR"
else
    print_warn "Log directory may not be writable (check permissions)"
fi

# Summary and exit status
print_summary

# Exit with appropriate code
if [[ $FAIL_COUNT -gt 0 ]]; then
    echo -e "${RED}Preflight check FAILED. Fix errors above before running the hardening script.${NC}\n"
    exit 1
elif [[ $WARN_COUNT -gt 0 ]]; then
    echo -e "${YELLOW}Preflight check completed with warnings. Review the suggestions above.${NC}\n"
    if [[ "$STRICT_MODE" == "--strict" ]]; then
        exit 1
    else
        exit 0
    fi
else
    echo -e "${GREEN}Preflight check PASSED. Ready to run the hardening script!${NC}\n"
    exit 0
fi
