#!/bin/bash
###############################################################################
# Zephyr Development Container Entrypoint
###############################################################################

# Activate the virtual environment
source ${VENV_PATH}/bin/activate

# Start SSH daemon in background
if [ -x /usr/sbin/sshd ]; then
    /usr/sbin/sshd
    echo "[entrypoint] SSH daemon started on port 22"
fi

# Display environment info
echo "=============================================="
echo "  Zephyr RTOS Development Environment"
echo "=============================================="
echo ""
echo "  Zephyr SDK Version: ${ZEPHYR_SDK_VERSION}"
echo "  SDK Install Dir:    ${ZEPHYR_SDK_INSTALL_DIR}"
echo "  Python venv:        ${VENV_PATH}"
echo ""
echo "  West version:       $(west --version 2>/dev/null || echo 'not installed')"
echo ""
echo "  Quick Start:"
echo "    1. Initialize workspace:"
echo "       zephyr-setup"
echo ""
echo "    2. Or manually:"
echo "       cd /workspace"
echo "       west init zephyrproject"
echo "       cd zephyrproject"
echo "       west update"
echo "       west zephyr-export"
echo ""
echo "    3. Build a sample:"
echo "       cd zephyrproject/zephyr"
echo "       west build -p always -b <board> samples/basic/blinky"
echo ""
echo "    4. List available boards:"
echo "       west boards"
echo ""
echo "=============================================="

# Execute the command passed to the container
exec "$@"
