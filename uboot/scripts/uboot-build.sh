#!/bin/bash
###############################################################################
# U-Boot Build Helper Script
###############################################################################
# Usage:
#   uboot-build <defconfig>           - Configure and build
#   uboot-build <defconfig> menuconfig - Configure, run menuconfig, then build
#   uboot-build <defconfig> clean     - Clean build
#   uboot-build --list                - List available defconfigs
#   uboot-build --help                - Show this help
#
# Examples:
#   uboot-build odroid-c2_defconfig
#   uboot-build am335x_evm_defconfig menuconfig
#   uboot-build rpi_4_defconfig
###############################################################################

set -e

UBOOT_DIR="${UBOOT_DIR:-/workspace/uboot}"
BUILD_DIR="${BUILD_DIR:-}"

show_help() {
    echo "U-Boot Build Helper"
    echo ""
    echo "Usage:"
    echo "  uboot-build <defconfig> [target]   Build U-Boot with specified defconfig"
    echo "  uboot-build --list                 List available defconfigs"
    echo "  uboot-build --help                 Show this help"
    echo ""
    echo "Targets:"
    echo "  (none)      Configure and build"
    echo "  menuconfig  Configure, run menuconfig, then build"
    echo "  clean       Run make clean"
    echo "  mrproper    Run make mrproper (full clean)"
    echo ""
    echo "Environment Variables:"
    echo "  CROSS_COMPILE  Cross-compiler prefix (default: aarch64-linux-gnu-)"
    echo "  UBOOT_DIR      U-Boot source directory (default: /workspace/uboot)"
    echo "  BUILD_DIR      Out-of-tree build directory (optional)"
    echo "  JOBS           Parallel jobs (default: nproc)"
    echo ""
    echo "Examples:"
    echo "  uboot-build odroid-c2_defconfig"
    echo "  uboot-build am335x_evm_defconfig menuconfig"
    echo "  CROSS_COMPILE=arm-linux-gnueabihf- uboot-build am335x_evm_defconfig"
}

list_defconfigs() {
    if [ ! -d "${UBOOT_DIR}/configs" ]; then
        echo "Error: ${UBOOT_DIR}/configs not found."
        echo "Make sure U-Boot source is cloned to ${UBOOT_DIR}"
        exit 1
    fi
    echo "Available defconfigs in ${UBOOT_DIR}/configs:"
    echo ""
    ls -1 "${UBOOT_DIR}/configs" | grep "_defconfig$" | sort
}

# Parse arguments
if [ $# -eq 0 ] || [ "$1" == "--help" ] || [ "$1" == "-h" ]; then
    show_help
    exit 0
fi

if [ "$1" == "--list" ] || [ "$1" == "-l" ]; then
    list_defconfigs
    exit 0
fi

DEFCONFIG="$1"
TARGET="${2:-}"

# Validate
if [ ! -d "${UBOOT_DIR}" ]; then
    echo "Error: U-Boot source directory not found at ${UBOOT_DIR}"
    echo "Clone U-Boot with:"
    echo "  git clone https://source.denx.de/u-boot/u-boot.git ${UBOOT_DIR}"
    exit 1
fi

cd "${UBOOT_DIR}"

# Check if defconfig exists
if [ ! -f "configs/${DEFCONFIG}" ]; then
    echo "Error: defconfig '${DEFCONFIG}' not found in configs/"
    echo "Run 'uboot-build --list' to see available configs"
    exit 1
fi

# Set up build command
MAKE_CMD="make"
if [ -n "${BUILD_DIR}" ]; then
    MAKE_CMD="make O=${BUILD_DIR}"
    mkdir -p "${BUILD_DIR}"
fi

# Set parallel jobs
JOBS="${JOBS:-$(nproc)}"

echo "=============================================="
echo "  Building U-Boot"
echo "=============================================="
echo "  Source:       ${UBOOT_DIR}"
echo "  Defconfig:    ${DEFCONFIG}"
echo "  CROSS_COMPILE: ${CROSS_COMPILE}"
echo "  Parallel jobs: ${JOBS}"
[ -n "${BUILD_DIR}" ] && echo "  Build dir:    ${BUILD_DIR}"
echo "=============================================="

case "${TARGET}" in
    clean)
        echo "[*] Cleaning..."
        ${MAKE_CMD} clean
        ;;
    mrproper)
        echo "[*] Full clean (mrproper)..."
        ${MAKE_CMD} mrproper
        ;;
    menuconfig)
        echo "[*] Configuring with ${DEFCONFIG}..."
        ${MAKE_CMD} "${DEFCONFIG}"
        echo "[*] Running menuconfig..."
        ${MAKE_CMD} menuconfig
        echo "[*] Building..."
        ${MAKE_CMD} -j${JOBS}
        ;;
    *)
        echo "[*] Configuring with ${DEFCONFIG}..."
        ${MAKE_CMD} "${DEFCONFIG}"
        echo "[*] Building..."
        ${MAKE_CMD} -j${JOBS}
        ;;
esac

echo ""
echo "[*] Build complete!"
echo "    Output files are in: ${BUILD_DIR:-${UBOOT_DIR}}"
