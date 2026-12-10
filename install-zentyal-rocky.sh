#!/bin/bash
# Quick start wrapper for Zentyal on Rocky Linux
# This script provides an easy way to begin Zentyal installation

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_SCRIPT="$SCRIPT_DIR/extra/zenbuntu-core/rocky-linux-install"

echo "=================================================="
echo "   Zentyal for Rocky Linux - Quick Start"
echo "=================================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: This script must be run with sudo"
    echo "Usage: sudo bash $0"
    exit 1
fi

# Check if installation script exists
if [ ! -f "$INSTALL_SCRIPT" ]; then
    echo "ERROR: Installation script not found at $INSTALL_SCRIPT"
    exit 1
fi

# Display system information
echo "Detected System Information:"
grep "PRETTY_NAME\|VERSION_ID" /etc/os-release
echo ""

# Confirm before proceeding
echo "This will install Zentyal and all dependencies on Rocky Linux."
echo "This process may take 20-30 minutes depending on your system."
echo ""
read -p "Do you want to continue? (yes/no) " -r
echo ""

if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo "Installation cancelled."
    exit 1
fi

echo "Starting Zentyal installation..."
echo ""

# Run the installation script
bash "$INSTALL_SCRIPT"

echo ""
echo "=================================================="
echo "Installation complete!"
echo "=================================================="
echo ""
echo "Next steps:"
echo "1. Access Zentyal UI: https://localhost (or https://<server-ip>)"
echo "2. Review the installation summary: cat /opt/zentyal-installation-summary.txt"
echo "3. Configure modules via the web interface"
echo ""
echo "For more information, see: ROCKY_LINUX_INSTALL.md"
echo "=================================================="
