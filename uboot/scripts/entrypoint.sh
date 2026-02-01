#!/bin/bash
###############################################################################
# U-Boot Development Container Entrypoint
###############################################################################

# Source system profile for environment variables
source /etc/profile

# Start SSH daemon in background (optional, for remote access)
if [ -x /usr/sbin/sshd ]; then
    /usr/sbin/sshd
    echo "[entrypoint] SSH daemon started on port 22"
fi

# Display cross-compiler info
echo "=============================================="
echo "  U-Boot Development Environment"
echo "=============================================="
echo "  ARM32 Cross-Compiler: ${CROSS_COMPILE_ARM32}"
echo "  ARM64 Cross-Compiler: ${CROSS_COMPILE_ARM64}"
echo "  Active CROSS_COMPILE: ${CROSS_COMPILE}"
echo ""
echo "  To switch to ARM32:"
echo "    export CROSS_COMPILE=\${CROSS_COMPILE_ARM32}"
echo ""
echo "  To switch to ARM64:"
echo "    export CROSS_COMPILE=\${CROSS_COMPILE_ARM64}"
echo ""
echo "  Helper script: uboot-build <defconfig> [target]"
echo "=============================================="

# Execute the command passed to the container
exec "$@"
