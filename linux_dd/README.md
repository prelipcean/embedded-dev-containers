# Linux Device Driver Development Container

Docker image for Linux kernel module and device driver development targeting ARM32 and ARM64 boards such as BeagleBone Black, Raspberry Pi, and other embedded platforms.

---

## 🎓 What Are Device Drivers?

A **device driver** is code that lets the Linux kernel communicate with hardware. Every piece of hardware — USB ports, sensors, displays, network chips — needs a driver.

### How It Works

```
┌──────────────────────────────────────────────────┐
│              User Application                     │
├──────────────────────────────────────────────────┤
│              Linux Kernel                         │
│   ┌──────────┐ ┌──────────┐ ┌──────────┐        │
│   │ Driver A │ │ Driver B │ │ Driver C │ ← You write these
│   └────┬─────┘ └────┬─────┘ └────┬─────┘        │
├────────┼───────────┼────────────┼────────────────┤
│        ▼           ▼            ▼                │
│    Hardware    Hardware     Hardware             │
└──────────────────────────────────────────────────┘
```

### Why This Container?

Building drivers requires:
1. **Cross-compilers** for ARM targets
2. **Kernel headers** matching your board
3. **Build tools** like make, gcc, device-tree-compiler
4. **Debugging tools** for troubleshooting

This container has **everything pre-installed** — just mount your code and start building!

---

## Features

- **Cross-compilers included:**
  - `arm-linux-gnueabi-` (ARM32 soft-float)
  - `arm-linux-gnueabihf-` (ARM32 hard-float)
  - `aarch64-linux-gnu-` (ARM64)
  - Linaro GCC 7.5.0 (legacy kernel compatibility)
- **Kernel build tools:** `bc`, `bison`, `flex`, `libelf-dev`, `libssl-dev`, `libncurses-dev`
- **Device tree compiler** for DTB/DTS files
- **Static analysis:** `sparse`, `cppcheck`, `coccinelle`
- **Debugging:** `gdb-multiarch`, `strace`, `ltrace`, `valgrind`
- **VS Code Server** with C/C++, CMake, and Hex Editor extensions
- **SSH access** for remote development
- **Network boot tools:** NFS client, TFTP

---

## Quick Start

### Build the image

```bash
cd linux_dd/
docker build -t linux-dd -f Dockerfile.ldd .
```

### Run interactively

```bash
docker run -it --rm \
    -v /path/to/linux-kernel:/workspace/kernel \
    -v /path/to/your-drivers:/workspace/drivers \
    -p 8800:8800 \
    -p 2222:22 \
    linux-dd
```

### Access VS Code Server

Open your browser and navigate to: `http://localhost:8800`

---

## Cross-Compiling a Kernel Module

### 1. Set up environment for your target

```bash
# For BeagleBone Black (ARM32)
export ARCH=arm
export CROSS_COMPILE=arm-linux-gnueabihf-

# For Raspberry Pi 4 (ARM64)
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

# For older kernels (use Linaro GCC 7.5)
export ARCH=arm
export CROSS_COMPILE=/opt/toolchains/gcc-linaro-7.5.0-2019.12-x86_64_arm-linux-gnueabihf/bin/arm-linux-gnueabihf-
```

### 2. Build the kernel (or just prepare headers)

```bash
cd /workspace/kernel

# Configure for BeagleBone
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- bb.org_defconfig

# Or for Raspberry Pi
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2711_defconfig

# Prepare kernel for module building
make ARCH=$ARCH CROSS_COMPILE=$CROSS_COMPILE modules_prepare
```

### 3. Build your out-of-tree module

```bash
cd /workspace/drivers/my_driver

# Simple Makefile example
make ARCH=$ARCH CROSS_COMPILE=$CROSS_COMPILE \
     KERNEL_SRC=/workspace/kernel \
     modules
```

---

## Example: Simple Kernel Module

Create `/workspace/drivers/hello/hello.c`:

```c
#include <linux/init.h>
#include <linux/module.h>
#include <linux/kernel.h>

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Your Name");
MODULE_DESCRIPTION("Hello World Driver");
MODULE_VERSION("1.0");

static int __init hello_init(void)
{
    printk(KERN_INFO "Hello, World!\n");
    return 0;
}

static void __exit hello_exit(void)
{
    printk(KERN_INFO "Goodbye, World!\n");
}

module_init(hello_init);
module_exit(hello_exit);
```

Create `/workspace/drivers/hello/Makefile`:

```makefile
obj-m := hello.o

KERNEL_SRC ?= /workspace/kernel
PWD := $(shell pwd)

all:
	$(MAKE) -C $(KERNEL_SRC) M=$(PWD) modules

clean:
	$(MAKE) -C $(KERNEL_SRC) M=$(PWD) clean
```

Build:

```bash
cd /workspace/drivers/hello
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- KERNEL_SRC=/workspace/kernel
```

---

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `ARCH` | `arm` | Target architecture (`arm` or `arm64`) |
| `CROSS_COMPILE` | `arm-linux-gnueabihf-` | Cross-compiler prefix |
| `CROSS_COMPILE_ARM32` | `arm-linux-gnueabihf-` | ARM32 cross-compiler |
| `CROSS_COMPILE_ARM64` | `aarch64-linux-gnu-` | ARM64 cross-compiler |
| `CROSS_COMPILE_LINARO` | `/opt/toolchains/.../arm-linux-gnueabihf-` | Linaro GCC 7.5 |
| `VS_CODE_SERVER_PORT` | `8800` | VS Code Server port |

---

## Installed Packages

### Build Essentials
- `bc`, `bison`, `build-essential`, `coccinelle`, `cpio`, `flex`, `gcc`, `make`, `patch`, `rsync`, `swig`

### Cross-Compilers
- `gcc-arm-linux-gnueabi` (ARM32 soft-float)
- `gcc-arm-linux-gnueabihf` (ARM32 hard-float)
- `gcc-aarch64-linux-gnu` (ARM64)
- Linaro GCC 7.5.0 (for older kernel compatibility)

### Device Tree & Firmware Tools
- `device-tree-compiler`, `dfu-util`, `efitools`, `u-boot-tools`

### Kernel/Module Development Libraries
- `libelf-dev`, `libgnutls28-dev`, `libmpc-dev`
- `libncurses-dev`, `libncurses5-dev`, `libncursesw5-dev`
- `libpython3-dev`, `libsdl2-dev`, `libssl-dev`

### Static Analysis & Debugging
- `cppcheck` – C/C++ static analysis
- `sparse` – Linux kernel semantic checker
- `coccinelle` – Semantic patching
- `gdb-multiarch` – Multi-architecture debugger
- `strace`, `ltrace` – System/library call tracing
- `valgrind` – Memory debugging

### Python Packages
- `python3`, `python3-dev`, `python3-pip`
- `python3-pyelftools`, `python3-pycryptodome`
- `python3-pytest`, `python3-coverage`

### Compression Tools
- `lz4`, `lzma`, `lzma-alone`, `lzop`, `xz-utils`, `zstd`

### Network Boot/Transfer
- `nfs-common` – NFS client for mounting root filesystem
- `tftp-hpa` – TFTP client for kernel/DTB loading

### Serial Communication
- `minicom`, `picocom`, `screen`

### VS Code Server Extensions
- C/C++ (`ms-vscode.cpptools`)
- CMake Tools (`ms-vscode.cmake-tools`)
- Hex Editor (`ms-vscode.hexeditor`)

---

## Verification Steps

### 1. Build the Docker image

```bash
docker build -t linux-dd -f Dockerfile.ldd .
```

### 2. Verify ARM32 cross-compiler

```bash
docker run --rm linux-dd arm-linux-gnueabihf-gcc --version
```

Expected output:
```
arm-linux-gnueabihf-gcc (Ubuntu 11.4.0-1ubuntu1~22.04) 11.4.0
```

### 3. Verify ARM64 cross-compiler

```bash
docker run --rm linux-dd aarch64-linux-gnu-gcc --version
```

### 4. Verify Linaro toolchain

```bash
docker run --rm linux-dd bash -c "source /etc/profile && /opt/toolchains/gcc-linaro-7.5.0-2019.12-x86_64_arm-linux-gnueabihf/bin/arm-linux-gnueabihf-gcc --version"
```

Expected output:
```
arm-linux-gnueabihf-gcc (Linaro GCC 7.5-2019.12) 7.5.0
```

### 5. Verify kernel build tools

```bash
docker run --rm linux-dd bash -c "which dtc flex bison sparse && dtc --version"
```

### 6. Verify debugging tools

```bash
docker run --rm linux-dd bash -c "which gdb-multiarch strace cppcheck"
```

### 7. Check image size

```bash
docker images linux-dd --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
```

---

## Container Entrypoint Banner

When you run the container, you'll see:

```
==============================================
  Linux Device Driver Development Environment
==============================================
  ARCH:           arm
  CROSS_COMPILE:  arm-linux-gnueabihf-

  Available cross-compilers:
    ARM32 (Ubuntu):  arm-linux-gnueabihf-
    ARM64 (Ubuntu):  aarch64-linux-gnu-
    Linaro GCC 7.5:  /opt/toolchains/.../arm-linux-gnueabihf-

  To switch architecture:
    export ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf-
    export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-

  VS Code Server: http://localhost:8800
==============================================
```

---

## SSH Access

Default credentials:
- Username: `root`
- Password: `temppwd` (change via `PASSWORD` build arg)

```bash
docker run -d -p 2222:22 -p 8800:8800 linux-dd
ssh root@localhost -p 2222
```

---

## Docker Compose Example

```yaml
version: '3.8'
services:
  linux-dd:
    build:
      context: .
      dockerfile: Dockerfile.ldd
    volumes:
      - ./kernel:/workspace/kernel
      - ./drivers:/workspace/drivers
      - ./modules:/workspace/modules
    ports:
      - "8800:8800"   # VS Code Server
      - "2222:22"     # SSH
    environment:
      - ARCH=arm
      - CROSS_COMPILE=arm-linux-gnueabihf-
    stdin_open: true
    tty: true
```

---

## Typical Workflow

1. **Clone the kernel source** matching your target board
2. **Configure the kernel** with the appropriate defconfig
3. **Run `modules_prepare`** to prepare headers
4. **Develop your driver** in `/workspace/drivers/`
5. **Build modules** against the prepared kernel
6. **Copy `.ko` files** to your target via NFS, SSH, or SD card
7. **Load on target** with `insmod` or `modprobe`

---

## File Structure

```
linux_dd/
├── Dockerfile.ldd              # Main container definition
├── README.md                   # This file
└── scripts/
    ├── entrypoint.sh           # Container entrypoint
    └── vs_code.code-workspace  # VS Code workspace config
```

---

## Supported Boards (Examples)

| Board | ARCH | CROSS_COMPILE | Defconfig |
|-------|------|---------------|-----------|
| BeagleBone Black | `arm` | `arm-linux-gnueabihf-` | `bb.org_defconfig` |
| BeagleBone AI-64 | `arm64` | `aarch64-linux-gnu-` | `bb.org_defconfig` |
| Raspberry Pi 3 | `arm64` | `aarch64-linux-gnu-` | `bcm2711_defconfig` |
| Raspberry Pi 4 | `arm64` | `aarch64-linux-gnu-` | `bcm2711_defconfig` |
| Raspberry Pi Zero | `arm` | `arm-linux-gnueabihf-` | `bcmrpi_defconfig` |
| Orange Pi PC | `arm` | `arm-linux-gnueabihf-` | `sunxi_defconfig` |
| NVIDIA Jetson Nano | `arm64` | `aarch64-linux-gnu-` | `tegra_defconfig` |

---

## References

- [Linux Kernel Documentation](https://www.kernel.org/doc/html/latest/)
- [BeagleBone Kernel Build](https://github.com/beagleboard/linux)
- [Raspberry Pi Kernel Build](https://www.raspberrypi.com/documentation/computers/linux_kernel.html)
- [Device Tree Usage](https://elinux.org/Device_Tree_Usage)
- [Linux Driver Development (LDD3)](https://lwn.net/Kernel/LDD3/)
