#!/bin/bash
###############################################################################
# Zephyr Workspace Setup Script
###############################################################################
# This script initializes a complete Zephyr workspace with all dependencies.
# Run this after starting the container for the first time.
###############################################################################

set -e

WORKSPACE_DIR="${WORKSPACE_DIR:-/workspace/zephyrproject}"
VENV_PATH="${VENV_PATH:-/opt/zephyr-venv}"

echo "=============================================="
echo "  Zephyr Workspace Setup"
echo "=============================================="
echo ""

# Activate virtual environment
source ${VENV_PATH}/bin/activate

# Check if workspace already exists
if [ -d "${WORKSPACE_DIR}/zephyr" ]; then
    echo "[!] Zephyr workspace already exists at ${WORKSPACE_DIR}"
    echo "    To update, run:"
    echo "      cd ${WORKSPACE_DIR}"
    echo "      west update"
    echo ""
    read -p "Do you want to update the existing workspace? (y/N): " response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        cd ${WORKSPACE_DIR}
        echo "[*] Updating Zephyr workspace..."
        west update
        echo "[*] Exporting Zephyr CMake package..."
        west zephyr-export
        echo "[*] Installing Python dependencies..."
        pip install -r zephyr/scripts/requirements.txt
        echo ""
        echo "[✓] Workspace updated successfully!"
    fi
    exit 0
fi

echo "[*] Creating Zephyr workspace at ${WORKSPACE_DIR}..."
mkdir -p ${WORKSPACE_DIR}

echo "[*] Initializing west workspace..."
cd /workspace
west init zephyrproject

echo "[*] Updating Zephyr modules (this may take a while)..."
cd ${WORKSPACE_DIR}
west update

echo "[*] Exporting Zephyr CMake package..."
west zephyr-export

echo "[*] Installing Python dependencies..."
pip install -r zephyr/scripts/requirements.txt

echo ""
echo "=============================================="
echo "  Zephyr Workspace Setup Complete!"
echo "=============================================="
echo ""
echo "  Workspace location: ${WORKSPACE_DIR}"
echo ""
echo "  Next steps:"
echo "    1. cd ${WORKSPACE_DIR}/zephyr"
echo "    2. west build -p always -b <board> samples/basic/blinky"
echo "    3. west flash (if board connected)"
echo ""
echo "  Example boards:"
echo "    - native_posix    (Linux simulator)"
echo "    - qemu_cortex_m3  (QEMU emulator)"
echo "    - nrf52840dk/nrf52840  (Nordic nRF52840 DK)"
echo "    - stm32f4_disco   (STM32F4 Discovery)"
echo "    - esp32_devkitc_wroom (ESP32 DevKit)"
echo ""
echo "  List all boards:"
echo "    west boards"
echo ""
echo "=============================================="
