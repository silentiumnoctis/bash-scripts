#!/bin/bash

# ==========================================================
#         AUTOMATED RECONNAISSANCE SCRIPT
# This script checks for required tools and runs them
# against a target domain for initial information gathering.
# ==========================================================

# First, check if the script is being run with root privileges.
if [ "$EUID" -ne 0 ]; then
  echo "Error: This script requires root privileges to install tools."
  echo "Please run it with sudo: sudo ./auto_recon.sh <target>"
  exit 1
fi

# Now, check if a target domain was provided as an argument.
if [ -z "$1" ]; then
    echo "Error: No target domain provided."
    echo "Usage: ./auto_recon.sh <domain.com>"
    exit 1
fi

TARGET=$1

# ==========================================================
#          FUNCTION TO CHECK AND INSTALL TOOLS
# ==========================================================
# This function checks if a tool is installed. If not, it installs it using apt.
function install_tool {
    TOOL_NAME=$1
    echo -e "\n[*] Checking for $TOOL_NAME..."
    if ! command -v $TOOL_NAME &> /dev/null; then
        echo "[!] $TOOL_NAME is not found. Attempting to install..."
        # We redirect apt output to /dev/null to keep the screen clean.
        apt-get update > /dev/null
        apt-get install -y $TOOL_NAME > /dev/null
        echo "[+] Success! $TOOL_NAME has been installed."
    else
        echo "[+] $TOOL_NAME is already installed."
    fi
}

# ==========================================================
#                     MAIN EXECUTION
# ==========================================================

# Check for and install all necessary tools before starting the scan.
install_tool nmap
install_tool gobuster
install_tool subfinder

# Print a clear banner to start the scan.
echo -e "\n\e[1;32m==============================================="
echo "         STARTING RECONNAISSANCE SCAN"
echo "         TARGET: $TARGET"
echo "===============================================\e[0m"

# 1. Subdomain Enumeration
echo -e "\n\e[1;34m[+] Stage 1: Enumerating subdomains for $TARGET...\e[0m"
subfinder -d $TARGET -silent

# 2. Network Scanning
echo -e "\n\e[1;34m[+] Stage 2: Scanning for open ports and services on $TARGET...\e[0m"
nmap -sV -p- $TARGET

# 3. Web Directory Enumeration
echo -e "\n\e[1;34m[+] Stage 3: Searching for hidden directories and files on http://$TARGET...\e[0m"
gobuster dir -u http://$TARGET -w /usr/share/wordlists/dirbuster/directory-list-2.3-medium.txt -q -t 50

echo -e "\n\e[1;32m[+] Reconnaissance complete. Review the output above.\e[0m"