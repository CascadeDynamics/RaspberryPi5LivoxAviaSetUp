#!/usr/bin/env bash

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get the current directory where the scripts are located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Raspberry Pi 5 Livox Setup Script${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Function to print status messages
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to run a script with error handling
run_script() {
    local script_name="$1"
    local script_path="$SCRIPT_DIR/$script_name"
    
    if [ ! -f "$script_path" ]; then
        print_error "Script not found: $script_path"
        exit 1
    fi
    
    if [ ! -x "$script_path" ]; then
        print_status "Making $script_name executable..."
        chmod +x "$script_path"
    fi
    
    print_status "Running $script_name..."
    echo ""
    
    if bash "$script_path"; then
        print_status "$script_name completed successfully!"
    else
        print_error "$script_name failed with exit code $?"
        exit 1
    fi
    
    echo ""
    echo -e "${BLUE}----------------------------------------${NC}"
    echo ""
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_warning "Running as root. This is not recommended."
    print_warning "Please run this script as a regular user with sudo privileges."
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Check if all required scripts exist
required_scripts=("build_sdk.sh" "set_ip.sh" "setup_logging.sh" "create_autostart_service.sh")
for script in "${required_scripts[@]}"; do
    if [ ! -f "$SCRIPT_DIR/$script" ]; then
        print_error "Required script not found: $script"
        exit 1
    fi
done

print_status "All required scripts found. Starting setup process..."
echo ""

# Step 1: Build SDK
print_status "Step 1/4: Building Livox SDK..."
run_script "build_sdk.sh"

# Step 2: Set IP configuration
print_status "Step 2/4: Configuring network settings..."
print_warning "This will configure a static IP address (192.168.1.50)"
print_warning "Make sure this IP is available on your network!"
read -p "Continue with IP configuration? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    run_script "set_ip.sh"
    print_warning "Network configuration applied. You may need to reconnect."
else
    print_warning "Skipping IP configuration."
fi

# Step 3: Setup logging configuration
print_status "Step 3/4: Configuring LiDAR logging..."
print_warning "You will be prompted for:"
print_warning "  - Livox LiDAR broadcast code"
print_warning "  - Scanning time in seconds"
echo ""
run_script "setup_logging.sh"

# Step 4: Create autostart service
print_status "Step 4/4: Setting up autostart service..."
print_warning "This will create a systemd service to run logging.sh on boot"
read -p "Create autostart service? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    run_script "create_autostart_service.sh"
else
    print_warning "Skipping autostart service creation."
fi

# Final summary
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Setup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
print_status "Setup completed successfully!"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "1. If you configured a static IP, reconnect to the new IP address"
echo "2. Test the LiDAR logging: sudo systemctl start livox-logging"
echo "3. Check service status: sudo systemctl status livox-logging"
echo "4. View logs: sudo journalctl -u livox-logging -f"
echo "5. The service will start automatically on next boot"
echo ""
echo -e "${YELLOW}Important files:${NC}"
echo "  - LiDAR data will be saved to: ~/lvx_data/"
echo "  - Service logs: sudo journalctl -u livox-logging"
echo "  - Service management: sudo systemctl [start|stop|restart] livox-logging"
echo ""
print_status "Setup script completed!"
