#!/bin/bash
###############################################################################
# Linux Device Driver Development Container Entrypoint
###############################################################################

# Source system profile for environment variables (includes Linaro toolchain)
source /etc/profile

# Start SSH daemon in background
if [ -x /usr/sbin/sshd ]; then
    /usr/sbin/sshd
    echo "[entrypoint] SSH daemon started on port 22"
fi

# Display environment info
echo "=============================================="
echo "  Linux Device Driver Development Environment"
echo "=============================================="
echo "  ARCH:           ${ARCH}"
echo "  CROSS_COMPILE:  ${CROSS_COMPILE}"
echo ""
echo "  Available cross-compilers:"
echo "    ARM32 (Ubuntu):  ${CROSS_COMPILE_ARM32}"
echo "    ARM64 (Ubuntu):  ${CROSS_COMPILE_ARM64}"
echo "    Linaro GCC 7.5:  ${CROSS_COMPILE_LINARO}"
echo ""
echo "  To switch architecture:"
echo "    export ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf-"
echo "    export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-"
echo ""
echo "  VS Code Server: http://localhost:${VS_CODE_SERVER_PORT}"
echo "=============================================="

# Start the code-server
exec code-server --auth none --bind-addr 0.0.0.0:${VS_CODE_SERVER_PORT} /vs_code.code-workspace
