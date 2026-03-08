# U-Boot Development Container

Docker image for building U-Boot bootloader for ARM32 and ARM64 targets.

---

## 🎓 What is U-Boot?

**U-Boot (Universal Boot Loader)** is software that runs first when you power on an embedded board. Think of it like the BIOS on your PC — it initializes hardware and loads the operating system.

### Boot Sequence

```
Power On → U-Boot → Linux Kernel → User Applications
              ↑
         You are here
```

U-Boot is essential for:
- Loading Linux (or other OS) from SD card, eMMC, or network
- Configuring boot parameters
- Recovering bricked devices
- Hardware bring-up and debugging

---

## Features

- **Cross-compilers included:**
  - `arm-linux-gnueabi-` (ARM32 soft-float)
  - `arm-linux-gnueabihf-` (ARM32 hard-float)
  - `aarch64-linux-gnu-` (ARM64)
- **All U-Boot build dependencies** from official documentation
- **Device tree compiler** and Python libfdt bindings
- **Helper script** `uboot-build` for simplified builds
- **SSH access** for remote development

---

## Quick Start

### Build the image

```bash
docker build -t uboot-dev -f Dockerfile .
```

### Run interactively

```bash
docker run -it --rm -v /path/to/uboot:/workspace/uboot uboot-dev
```

### Clone and build U-Boot

```bash
# Inside the container
cd /workspace/uboot
git clone https://source.denx.de/u-boot/u-boot.git .

# List available board configs
uboot-build --list | grep -i odroid

# Build for a specific board (ARM64 example)
uboot-build odroid-c2_defconfig

# Build for ARM32 board
export CROSS_COMPILE=${CROSS_COMPILE_ARM32}
uboot-build am335x_evm_defconfig
```

### Manual build commands

```bash
# ARM64 build
export CROSS_COMPILE=aarch64-linux-gnu-
make <board>_defconfig
make menuconfig  # optional
make -j$(nproc)

# ARM32 build (hard-float)
export CROSS_COMPILE=arm-linux-gnueabihf-
make <board>_defconfig
make -j$(nproc)
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `CROSS_COMPILE` | `aarch64-linux-gnu-` | Active cross-compiler prefix |
| `CROSS_COMPILE_ARM32` | `arm-linux-gnueabihf-` | ARM32 cross-compiler |
| `CROSS_COMPILE_ARM64` | `aarch64-linux-gnu-` | ARM64 cross-compiler |
| `UBOOT_DIR` | `/workspace/uboot` | U-Boot source directory |
| `BUILD_DIR` | (empty) | Out-of-tree build directory |

## Helper Script: `uboot-build`

```bash
uboot-build <defconfig>              # Configure and build
uboot-build <defconfig> menuconfig   # Configure, menuconfig, build
uboot-build <defconfig> clean        # Clean build
uboot-build --list                   # List available defconfigs
uboot-build --help                   # Show help
```

## Common Board Configs

| Board | Defconfig | Architecture |
|-------|-----------|--------------|
| BeagleBone Black | `am335x_evm_defconfig` | ARM32 |
| Raspberry Pi 4 | `rpi_4_defconfig` | ARM64 |
| Raspberry Pi 3 | `rpi_3_defconfig` | ARM64 |
| Odroid C2 | `odroid-c2_defconfig` | ARM64 |
| Orange Pi PC | `orangepi_pc_defconfig` | ARM32 |
| NVIDIA Jetson Nano | `p3450-0000_defconfig` | ARM64 |

## Out-of-tree builds

```bash
# Using BUILD_DIR environment variable
export BUILD_DIR=/tmp/uboot-build
uboot-build rpi_4_defconfig

# Using make O= directly
make O=/tmp/build rpi_4_defconfig
make O=/tmp/build -j$(nproc)
```

## SSH Access

The container exposes SSH on port 22. Default credentials:
- Username: `root`
- Password: `temppwd` (change via `PASSWORD` build arg)

```bash
docker run -d -p 2222:22 -v /path/to/uboot:/workspace/uboot uboot-dev
ssh root@localhost -p 2222
```

## Docker Compose Example

```yaml
version: '3.8'
services:
  uboot-dev:
    build:
      context: .
      dockerfile: Dockerfile
    volumes:
      - ./uboot-src:/workspace/uboot
    ports:
      - "2222:22"
    stdin_open: true
    tty: true
```

---

## Installed Packages

All dependencies from the official U-Boot documentation are included:

### Build Essentials
- `bc`, `bison`, `build-essential`, `coccinelle`, `flex`, `gcc`, `make`, `swig`

### Cross-Compilers
- `gcc-arm-linux-gnueabi` (ARM32 soft-float)
- `gcc-arm-linux-gnueabihf` (ARM32 hard-float)
- `gcc-aarch64-linux-gnu` (ARM64)

### Device Tree & Firmware Tools
- `device-tree-compiler`, `dfu-util`, `efitools`, `u-boot-tools`

### Libraries
- `libgnutls28-dev`, `libguestfs-tools`, `libncurses-dev`, `libpython3-dev`
- `libsdl2-dev`, `libssl-dev`, `uuid-dev`

### Compression Tools
- `lz4`, `lzma`, `lzma-alone`, `lzop`, `xz-utils`, `zstd`

### Python Packages
- `python3`, `python3-asteval`, `python3-coverage`, `python3-dev`
- `python3-filelock`, `python3-pip`, `python3-pkg-resources`
- `python3-pycryptodome`, `python3-pyelftools`, `python3-pytest`
- `python3-pytest-xdist`, `python3-sphinx-rtd-theme`
- `python3-sphinxcontrib.apidoc`, `python3-subunit`, `python3-testtools`
- `python3-venv`, `python3-virtualenv`

### Utilities
- `ca-certificates`, `curl`, `dos2unix`, `file`, `git`, `graphviz`
- `gdisk`, `imagemagick`, `locales`, `mc`, `minicom`, `net-tools`
- `openssl`, `openssh-server`, `pkg-config`, `tree`, `tmux`, `unzip`
- `vim`, `wget`

---

## Verification Steps

After building the image, verify the installation with these commands:

### 1. Build the Docker image

```bash
docker build -t uboot-dev -f Dockerfile .
```

Expected output:
```
[+] Building 129.6s (17/17) FINISHED
 => exporting to image
 => => naming to docker.io/library/uboot-dev:latest
```

### 2. Verify ARM64 cross-compiler

```bash
docker run --rm uboot-dev aarch64-linux-gnu-gcc --version
```

Expected output:
```
aarch64-linux-gnu-gcc (Ubuntu 11.4.0-1ubuntu1~22.04) 11.4.0
Copyright (C) 2021 Free Software Foundation, Inc.
```

### 3. Verify ARM32 cross-compiler (hard-float)

```bash
docker run --rm uboot-dev arm-linux-gnueabihf-gcc --version
```

Expected output:
```
arm-linux-gnueabihf-gcc (Ubuntu 11.4.0-1ubuntu1~22.04) 11.4.0
Copyright (C) 2021 Free Software Foundation, Inc.
```

### 4. Verify essential build tools

```bash
docker run --rm uboot-dev bash -c "which dtc flex bison make swig && dtc --version"
```

Expected output:
```
/usr/bin/dtc
/usr/bin/flex
/usr/bin/bison
/usr/bin/make
/usr/bin/swig
Version: DTC 1.6.1
```

### 5. Verify helper script

```bash
docker run --rm uboot-dev uboot-build --help
```

Expected output:
```
U-Boot Build Helper

Usage:
  uboot-build <defconfig> [target]   Build U-Boot with specified defconfig
  uboot-build --list                 List available defconfigs
  uboot-build --help                 Show this help

Targets:
  (none)      Configure and build
  menuconfig  Configure, run menuconfig, then build
  clean       Run make clean
  mrproper    Run make mrproper (full clean)
...
```

### 6. Check image size

```bash
docker images uboot-dev --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
```

Expected output:
```
REPOSITORY   TAG       SIZE
uboot-dev    latest    2.29GB
```

---

## Container Entrypoint Banner

When you run the container, you'll see this helpful banner:

```
==============================================
  U-Boot Development Environment
==============================================
  ARM32 Cross-Compiler: arm-linux-gnueabihf-
  ARM64 Cross-Compiler: aarch64-linux-gnu-
  Active CROSS_COMPILE: aarch64-linux-gnu-

  To switch to ARM32:
    export CROSS_COMPILE=${CROSS_COMPILE_ARM32}

  To switch to ARM64:
    export CROSS_COMPILE=${CROSS_COMPILE_ARM64}

  Helper script: uboot-build <defconfig> [target]
==============================================
```

---

## File Structure

```
uboot/
├── Dockerfile              # Main container definition
├── README.md               # This file
└── scripts/
    ├── entrypoint.sh       # Container entrypoint script
    └── uboot-build.sh      # Helper script for building U-Boot
```

---

## References

- [U-Boot Documentation](https://docs.u-boot.org/)
- [U-Boot Source Repository](https://source.denx.de/u-boot/u-boot)
- [Board-specific Documentation](https://docs.u-boot.org/en/latest/board/index.html)
- [U-Boot Build Instructions](https://docs.u-boot.org/en/latest/build/gcc.html)
