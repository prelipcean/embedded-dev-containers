# Zephyr RTOS Development Container

A complete Docker-based development environment for Zephyr RTOS with the official Zephyr SDK and West meta-tool.

---

## Overview

The Zephyr container provides everything needed to develop, build, and flash Zephyr RTOS applications:

- **Zephyr SDK 0.17.0** with toolchains for ARM, RISC-V, x86, and Xtensa
- **West** meta-tool for repository management and building
- **Python virtual environment** with all Zephyr dependencies
- **QEMU** emulators for hardware-free testing
- **ccache** for faster builds

---

## Quick Start

### Build the Image

```bash
cd zephyr
docker build -t zephyr-dev:latest .
```

### Run the Container

```bash
docker run -it --rm \
    -v $(pwd)/projects:/workspace/projects \
    --name zephyr \
    zephyr-dev:latest
```

### Initialize Zephyr Workspace

```bash
# Inside the container
zephyr-setup
```

This downloads Zephyr source code and modules (~1-2GB, takes 10-30 minutes).

### Build and Run a Sample

```bash
cd /workspace/zephyrproject/zephyr
west build -p always -b qemu_cortex_m3 samples/basic/blinky
west build -t run
```

---

## Image Tags

| Tag | Zephyr SDK | Description |
|-----|------------|-------------|
| `latest` | 0.17.0 | Current stable release |
| `0.17.0` | 0.17.0 | Specific SDK version |

### Build Custom Version

```bash
docker build -t zephyr-dev:0.16.8 \
    --build-arg ZEPHYR_SDK_VERSION=0.16.8 .
```

---

## Included Toolchains

The container includes the minimal SDK plus these toolchains:

| Toolchain | Architectures |
|-----------|---------------|
| `arm-zephyr-eabi` | ARM Cortex-M, Cortex-R, Cortex-A |
| `riscv64-zephyr-elf` | RISC-V 32-bit and 64-bit |
| `x86_64-zephyr-elf` | x86 and x86_64 |
| `xtensa-espressif_esp32_zephyr-elf` | ESP32 |

### Add More Toolchains

Inside the container:
```bash
cd /opt/zephyr-sdk
./setup.sh -t <toolchain-name>
```

Available toolchains:
- `arc-zephyr-elf`
- `arc64-zephyr-elf`
- `nios2-zephyr-elf`
- `sparc-zephyr-elf`
- `xtensa-nxp_imx_adsp_zephyr-elf`

---

## Run Options

### With USB Access for Flashing

```bash
# Linux
docker run -it --rm \
    --privileged \
    -v /dev:/dev \
    -v $(pwd)/projects:/workspace/projects \
    zephyr-dev:latest

# Windows (requires USB/IP or pass-through)
docker run -it --rm \
    -v ${PWD}/projects:/workspace/projects \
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

ssh root@localhost -p 2222  # Password: temppwd
```

### Persistent Workspace

```bash
docker volume create zephyr-workspace

docker run -it --rm \
    -v zephyr-workspace:/workspace \
    zephyr-dev:latest
```

---

## Common Commands

### West Commands

| Command | Description |
|---------|-------------|
| `west init <dir>` | Initialize workspace |
| `west update` | Update all modules |
| `west build -b <board> <path>` | Build project |
| `west build -p always` | Clean build |
| `west build -t run` | Run in QEMU |
| `west flash` | Flash to hardware |
| `west debug` | Debug with GDB |
| `west boards` | List all boards |

### Example Workflow

```bash
# Build for STM32F4 Discovery
cd /workspace/zephyrproject/zephyr
west build -p always -b stm32f4_disco samples/basic/blinky

# Flash to board
west flash

# Or debug
west debug
```

---

## Popular Boards

| Board | West Name | Architecture |
|-------|-----------|--------------|
| QEMU Cortex-M3 | `qemu_cortex_m3` | ARM (emulator) |
| Native POSIX | `native_posix` | x86 (simulator) |
| nRF52840 DK | `nrf52840dk/nrf52840` | ARM Cortex-M4 |
| STM32F4 Discovery | `stm32f4_disco` | ARM Cortex-M4 |
| ESP32 DevKit | `esp32_devkitc_wroom` | Xtensa |
| RISC-V QEMU | `qemu_riscv32` | RISC-V |

---

## Environment Variables

| Variable | Value | Description |
|----------|-------|-------------|
| `ZEPHYR_SDK_INSTALL_DIR` | `/opt/zephyr-sdk` | SDK location |
| `ZEPHYR_TOOLCHAIN_VARIANT` | `zephyr` | Use Zephyr SDK toolchain |
| `VENV_PATH` | `/opt/zephyr-venv` | Python virtual environment |

---

## Troubleshooting

### West Not Found

```bash
source /opt/zephyr-venv/bin/activate
```

### Board Not Found

```bash
# Check exact board name
west boards | grep -i <name>

# Use correct format (Zephyr 3.7+)
west build -b nrf52840dk/nrf52840 ...  # Not nrf52840dk_nrf52840
```

### Slow Builds

ccache is pre-configured. Ensure workspace is persistent:
```bash
docker volume create zephyr-cache
docker run -v zephyr-cache:/workspace/.ccache ...
```

---

## Additional Resources

- [Zephyr Documentation](https://docs.zephyrproject.org/)
- [Zephyr GitHub](https://github.com/zephyrproject-rtos/zephyr)
- [Supported Boards](https://docs.zephyrproject.org/latest/boards/index.html)
- [Zephyr Samples](https://docs.zephyrproject.org/latest/samples/index.html)