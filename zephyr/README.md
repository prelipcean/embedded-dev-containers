# Zephyr RTOS Development Container

A complete Docker-based development environment for Zephyr RTOS, including the Zephyr SDK with toolchains for multiple architectures.

---

## 📋 Table of Contents

- [What is Zephyr?](#what-is-zephyr)
- [Container Features](#container-features)
- [Quick Start](#quick-start)
- [Building the Container](#building-the-container)
- [Verify Installation](#verify-installation)
- [Running the Container](#running-the-container)
- [Zephyr Development Workflow](#zephyr-development-workflow)
- [Supported Boards](#supported-boards)
- [Common Commands](#common-commands)
- [Troubleshooting](#troubleshooting)
- [Additional Resources](#additional-resources)

---

## 🤔 What is Zephyr?

**Zephyr** is a scalable, real-time operating system (RTOS) designed for resource-constrained devices including:
- Microcontrollers (ARM Cortex-M, RISC-V, x86, Xtensa)
- IoT devices and wearables
- Safety-critical embedded systems

### Key Features of Zephyr:
- **Small footprint**: Runs on devices with as little as 8KB of memory
- **Multi-architecture**: ARM, RISC-V, x86, Xtensa, ARC, and more
- **Security**: Built-in security features, PSA certified
- **Connectivity**: BLE, Wi-Fi, LoRa, Thread, Zigbee, USB, CAN
- **Real-time**: Deterministic scheduling with low latency

### What is West?

**West** is Zephyr's meta-tool that handles:
- Repository management (downloading Zephyr and modules)
- Building projects (`west build`)
- Flashing devices (`west flash`)
- Debugging (`west debug`)

---

## 🎁 Container Features

| Feature | Description |
|---------|-------------|
| **Ubuntu 22.04** | LTS base with all Zephyr dependencies |
| **Zephyr SDK 0.17.0** | Official toolchains for ARM, RISC-V, x86, Xtensa |
| **West** | Pre-installed in Python virtual environment |
| **QEMU** | Hardware emulation (via SDK) |
| **ccache** | Build caching for faster recompilation |
| **SSH Server** | Remote development support |

### Included Toolchains:
- `arm-zephyr-eabi` - ARM Cortex-M/R/A
- `riscv64-zephyr-elf` - RISC-V 32/64-bit
- `x86_64-zephyr-elf` - x86/x86_64
- `xtensa-espressif_esp32_zephyr-elf` - ESP32

---

## 🚀 Quick Start

### 1. Build the Docker Image

```bash
docker build -t zephyr-dev:latest .
```

### 2. Run the Container

```bash
docker run -it --rm \
    -v $(pwd)/projects:/workspace \
    --name zephyr \
    zephyr-dev:latest
```

### 3. Initialize Zephyr (inside container)

```bash
zephyr-setup
```

### 4. Build Your First Application

```bash
cd /workspace/zephyrproject/zephyr
west build -p always -b qemu_cortex_m3 samples/basic/blinky
west build -t run  # Run in QEMU
```

> 📖 **See also**: [Hello World Quickstart](examples/hello-world-quickstart.md) for a detailed step-by-step guide.

---

## 🔧 Building the Container

### Standard Build

```bash
cd zephyr
docker build -t zephyr-dev:latest .
```

### Build with Custom SDK Version

```bash
docker build -t zephyr-dev:0.16.8 \
    --build-arg ZEPHYR_SDK_VERSION=0.16.8 .
```

### Build with Zephyr Pre-initialized

To include Zephyr source in the image (larger image, faster startup):

1. Edit Dockerfile and uncomment the "Initialize Zephyr workspace" section
2. Build the image:
```bash
docker build -t zephyr-dev:with-source .
```

---

## ✅ Verify Installation

After building the image, run these checks to verify everything is installed correctly.

### Quick Verification (All-in-One)

```bash
docker run --rm zephyr-dev:latest bash -c '
echo "=== Zephyr Container Verification ==="
echo ""
echo "1. West version:"
west --version
echo ""
echo "2. Zephyr SDK version:"
cat /opt/zephyr-sdk/sdk_version
echo ""
echo "3. Installed toolchains:"
ls -d /opt/zephyr-sdk/*-zephyr-* 2>/dev/null | xargs -n1 basename
echo ""
echo "4. CMake version:"
cmake --version | head -1
echo ""
echo "5. Python version:"
python3 --version
echo ""
echo "6. Device Tree Compiler:"
dtc --version
echo ""
echo "7. Ninja version:"
ninja --version
echo ""
echo "=== All checks passed! ==="
'
```

### Individual Checks

#### Check West Installation
```bash
docker run --rm zephyr-dev:latest west --version
# Expected: West version: v1.5.0 (or newer)
```

#### Check Zephyr SDK Version
```bash
docker run --rm zephyr-dev:latest cat /opt/zephyr-sdk/sdk_version
# Expected: 0.17.0
```

#### Check Installed Toolchains
```bash
docker run --rm zephyr-dev:latest ls /opt/zephyr-sdk/ | grep zephyr
# Expected:
#   arm-zephyr-eabi
#   riscv64-zephyr-elf
#   x86_64-zephyr-elf
#   xtensa-espressif_esp32_zephyr-elf
```

#### Verify ARM Toolchain
```bash
docker run --rm zephyr-dev:latest /opt/zephyr-sdk/arm-zephyr-eabi/bin/arm-zephyr-eabi-gcc --version
# Expected: arm-zephyr-eabi-gcc (Zephyr SDK 0.17.0) 12.2.0
```

#### Verify RISC-V Toolchain
```bash
docker run --rm zephyr-dev:latest /opt/zephyr-sdk/riscv64-zephyr-elf/bin/riscv64-zephyr-elf-gcc --version
# Expected: riscv64-zephyr-elf-gcc (Zephyr SDK 0.17.0) 12.2.0
```

#### Check CMake Version (Zephyr requires >= 3.20.5)
```bash
docker run --rm zephyr-dev:latest cmake --version
# Expected: cmake version 3.22.x or higher
```

#### Check Python Version (Zephyr requires >= 3.10)
```bash
docker run --rm zephyr-dev:latest python3 --version
# Expected: Python 3.10.x or higher
```

#### Check Device Tree Compiler (Zephyr requires >= 1.4.6)
```bash
docker run --rm zephyr-dev:latest dtc --version
# Expected: Version: DTC 1.6.x
```

#### Check Environment Variables
```bash
docker run --rm zephyr-dev:latest bash -c 'echo "SDK: $ZEPHYR_SDK_INSTALL_DIR"; echo "Toolchain: $ZEPHYR_TOOLCHAIN_VARIANT"; echo "Venv: $VENV_PATH"'
# Expected:
#   SDK: /opt/zephyr-sdk
#   Toolchain: zephyr
#   Venv: /opt/zephyr-venv
```

#### Verify Python Virtual Environment
```bash
docker run --rm zephyr-dev:latest bash -c 'source /opt/zephyr-venv/bin/activate && pip list | grep -E "west|pip|setuptools"'
# Expected: west, pip, setuptools listed
```

### Functional Test (Build Sample)

After initializing the workspace with `zephyr-setup`, verify building works:

```bash
# Inside the container
cd /workspace/zephyrproject/zephyr
west build -p always -b native_posix samples/hello_world
./build/zephyr/zephyr.exe
# Expected output: "Hello World! native_posix"
```

### QEMU Emulation Test

```bash
# Build and run in QEMU
west build -p always -b qemu_cortex_m3 samples/hello_world
west build -t run
# Expected: "Hello World! qemu_cortex_m3" then Ctrl+A, X to exit
```

---

## 🏃 Running the Container

### Interactive Development

```bash
docker run -it --rm \
    -v $(pwd)/projects:/workspace/projects \
    --name zephyr \
    zephyr-dev:latest
```

### With USB Device Access (for flashing)

```bash
# Linux
docker run -it --rm \
    -v $(pwd)/projects:/workspace/projects \
    --device=/dev/ttyUSB0:/dev/ttyUSB0 \
    --device=/dev/ttyACM0:/dev/ttyACM0 \
    --privileged \
    --name zephyr \
    zephyr-dev:latest

# Windows with USB/IP
docker run -it --rm \
    -v ${PWD}/projects:/workspace/projects \
    --name zephyr \
    zephyr-dev:latest
```

### With SSH Access

```bash
docker run -d \
    -p 2222:22 \
    -v $(pwd)/projects:/workspace/projects \
    --name zephyr \
    zephyr-dev:latest \
    tail -f /dev/null

# Connect via SSH
ssh root@localhost -p 2222
# Password: temppwd
```

---

## 📖 Zephyr Development Workflow

### Step 1: Initialize Workspace

After starting the container, run the setup script:

```bash
zephyr-setup
```

This will:
1. Initialize west workspace
2. Download Zephyr source and modules
3. Export CMake package
4. Install Python dependencies

**Note**: This downloads ~1-2GB of data and takes 10-30 minutes.

### Step 2: Navigate to Zephyr

```bash
cd /workspace/zephyrproject/zephyr
```

### Step 3: List Available Boards

```bash
west boards
# Or filter by architecture
west boards -n arm
west boards -n riscv
```

### Step 4: Build a Sample Application

```bash
# Build for QEMU (emulator)
west build -p always -b qemu_cortex_m3 samples/basic/blinky

# Build for real hardware
west build -p always -b nrf52840dk/nrf52840 samples/basic/blinky
west build -p always -b stm32f4_disco samples/basic/blinky
```

### Step 5: Run or Flash

```bash
# Run in QEMU emulator
west build -t run

# Flash to connected hardware
west flash

# Debug with GDB
west debug
```

---

## 🎯 Supported Boards

### Popular Development Boards:

| Board | Command | Description |
|-------|---------|-------------|
| QEMU Cortex-M3 | `qemu_cortex_m3` | Emulator (no hardware needed) |
| Native POSIX | `native_posix` | Linux process simulation |
| nRF52840 DK | `nrf52840dk/nrf52840` | Nordic BLE development kit |
| STM32F4 Discovery | `stm32f4_disco` | STMicro ARM Cortex-M4 |
| ESP32 DevKit | `esp32_devkitc_wroom` | Espressif Wi-Fi+BLE |
| Nucleo F401RE | `nucleo_f401re` | STM32 Nucleo-64 |
| BBC micro:bit V2 | `bbc_microbit_v2` | Educational board |

### Full Board List

```bash
# List all supported boards
west boards | less

# Search for specific board
west boards | grep -i stm32
west boards | grep -i nrf
west boards | grep -i esp32
```

---

## 📝 Common Commands

### West Commands

```bash
# Workspace management
west init <directory>      # Initialize new workspace
west update                # Update all modules
west list                  # List workspace projects

# Building
west build -p always -b <board> <path>  # Clean build
west build -b <board> <path>            # Incremental build
west build -t menuconfig                # Kconfig menu
west build -t guiconfig                 # GUI configuration

# Hardware
west flash                 # Flash to connected board
west debug                 # Start GDB debugger
west debugserver           # Start GDB server only

# Information
west boards                # List supported boards
west boards -n <arch>      # Filter by architecture
```

### CMake Commands

```bash
# Alternative to west build
cmake -B build -DBOARD=qemu_cortex_m3 samples/basic/blinky
cmake --build build
```

### QEMU Emulation

```bash
# Build and run in one command
west build -p always -b qemu_cortex_m3 samples/basic/blinky -t run

# Or separate steps
west build -p always -b qemu_cortex_m3 samples/basic/blinky
west build -t run
```

---

## 🔍 Troubleshooting

### "West not found"

Ensure the virtual environment is activated:
```bash
source /opt/zephyr-venv/bin/activate
```

### "CMake version too old"

The container includes CMake 3.22+ which meets Zephyr requirements.

### "Board not found"

1. Check exact board name:
```bash
west boards | grep -i <board-name>
```

2. Some boards need board qualifiers:
```bash
# Old style
west build -b nrf52840dk_nrf52840 ...

# New style (Zephyr 3.7+)
west build -b nrf52840dk/nrf52840 ...
```

### "Python dependencies missing"

Reinstall after initializing workspace:
```bash
pip install -r /workspace/zephyrproject/zephyr/scripts/requirements.txt
```

### "Permission denied" when flashing

Add USB device permissions:
```bash
# Linux host: Add udev rules
sudo cp /opt/zephyr-sdk/sysroots/x86_64-pokysdk-linux/usr/share/openocd/contrib/60-openocd.rules /etc/udev/rules.d/
sudo udevadm control --reload
```

### Build taking too long

Enable ccache (already configured):
```bash
export CCACHE_DIR=/workspace/.ccache
west build -p always -b <board> <path>
```

---

## 📚 Additional Resources

### Official Documentation

- [Zephyr Getting Started Guide](https://docs.zephyrproject.org/latest/develop/getting_started/index.html)
- [Zephyr Application Development](https://docs.zephyrproject.org/latest/develop/application/index.html)
- [Supported Boards](https://docs.zephyrproject.org/latest/boards/index.html)
- [West Documentation](https://docs.zephyrproject.org/latest/develop/west/index.html)

### Sample Applications

The Zephyr source includes many samples:
```bash
ls /workspace/zephyrproject/zephyr/samples/
# basic/        - Blinky, Hello World, etc.
# bluetooth/    - BLE examples
# net/          - Networking
# drivers/      - Hardware drivers
# sensor/       - Sensor interfaces
```

### Community

- [Zephyr Discord](https://chat.zephyrproject.org/)
- [Zephyr GitHub](https://github.com/zephyrproject-rtos/zephyr)
- [Zephyr Mailing Lists](https://lists.zephyrproject.org/)

---

## 🏗️ Project Structure

```
zephyr/
├── Dockerfile              # Container definition
├── README.md               # This file
├── examples/
│   └── hello-world-quickstart.md  # Step-by-step Hello World guide
└── scripts/
    ├── entrypoint.sh       # Container startup script
    └── zephyr-setup.sh     # Zephyr workspace initializer
```

### Workspace Structure (after initialization)

```
/workspace/
├── zephyrproject/          # West workspace root
│   ├── .west/              # West configuration
│   ├── zephyr/             # Zephyr source code
│   ├── modules/            # External modules
│   │   ├── hal/            # Hardware abstraction layers
│   │   ├── lib/            # Libraries
│   │   └── ...
│   └── bootloader/         # MCUboot, etc.
└── projects/               # Your custom projects (mounted)
```

---

## 👥 For Beginners

### What You Need to Know

1. **Zephyr is an RTOS** - A small operating system for microcontrollers
2. **West is the build tool** - Like `npm` for Node.js or `cargo` for Rust
3. **Devicetree** - Describes hardware configuration
4. **Kconfig** - Configures kernel and driver options

### First Project Walkthrough

```bash
# 1. Start container
docker run -it --rm -v $(pwd)/projects:/workspace/projects zephyr-dev:latest

# 2. Set up Zephyr
zephyr-setup

# 3. Go to Zephyr directory
cd /workspace/zephyrproject/zephyr

# 4. Build the "Hello World" sample for QEMU
west build -p always -b qemu_cortex_m3 samples/hello_world

# 5. Run it in the emulator
west build -t run

# You should see:
# *** Booting Zephyr OS build v3.x.x ***
# Hello World! qemu_cortex_m3
```

### Creating Your Own Application

```bash
# 1. Create project structure
mkdir -p /workspace/projects/my_app/src

# 2. Create main.c
cat > /workspace/projects/my_app/src/main.c << 'EOF'
#include <zephyr/kernel.h>

int main(void)
{
    while (1) {
        printk("Hello from my app!\n");
        k_sleep(K_SECONDS(1));
    }
    return 0;
}
EOF

# 3. Create CMakeLists.txt
cat > /workspace/projects/my_app/CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.20.0)
find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})
project(my_app)
target_sources(app PRIVATE src/main.c)
EOF

# 4. Create prj.conf (empty for minimal config)
touch /workspace/projects/my_app/prj.conf

# 5. Build and run
cd /workspace/zephyrproject/zephyr
west build -p always -b qemu_cortex_m3 /workspace/projects/my_app
west build -t run
```

---

**Happy Zephyr development!** 🎉
