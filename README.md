# embedded-dev-containers

Containerized development and CI environments for embedded systems, RTOSes, robotics, and C/C++ testing.

## Scope

This repo collects Docker/Dev Container images for:

* **Firmware and OS build stacks** (Yocto, Buildroot, U-Boot)
* **RTOSes** (Zephyr, FreeRTOS)
* **Bare-metal toolchains** (ARM, RISC-V, etc.)
* **Embedded and host Rust toolchains**
* **ROS 2 and robotics frameworks**
* **C/C++ unit testing and analysis** (Unity, GoogleTest, Catch2, GCOV, etc.)
* **Hardware Debugging & Logic Analysis** (OpenOCD, Sigrok, GDB, etc.)
* **Virtual Hardware & Simulation** (QEMU, Renode, Wokwi, etc.)
* **Android AOSP build environments**

## High-level layout

* `common/`         Shared base images and helper scripts
* `yocto/`          Yocto build images
* `buildroot/`      Buildroot images
* `uboot/`          U-Boot build images
* `zephyr/`         Zephyr SDK / west-based images
* `freertos/`       FreeRTOS build images
* `baremetal/`      Bare-metal toolchain images
* `rust/`           Rust host + embedded images
* `debug-tools/`    Hardware interface tools (OpenOCD, J-Link, Sigrok/PulseView for Logic Analysis)
* `simulation/`     Virtual hardware (QEMU, Renode, Verilator)
* `android/`        Android AOSP build images
* `ros2/`           ROS 2 distributions
* `robotics/`       Other robotics stacks and SDKs
* `testing/`        C/C++ test and embedded CI images
* `docs/`           Documentation and usage guides

---

## Detailed Additions

### Debug & Logic Analysis (`debug-tools/`)

Bridging the gap between the container and physical silicon.

* **On-Chip Debugging:** Support for OpenOCD, pyOCD, and Segger J-Link GDB servers.
* **Logic Analysis:** Includes `sigrok-cli` and `PulseView` (via X11 forwarding) for capturing and decoding digital signals (I2C, SPI, UART) using low-cost analyzers.
* **Terminal:** Serial monitors like `minicom` and `picocom`.

### Simulation & Emulation (`simulation/`)

Enabling "Hardware-less" development and automated CI testing.

* **Processor Emulation:** QEMU for executing ARM, RISC-V, and PPC binaries on the host.
* **System Simulation:** Renode for complex multi-node simulation, including peripherals and wireless connectivity.
* **HDL Simulation:** Verilator for FPGA/ASIC design verification.

See `docs/overview.md` for a more detailed description and planned image matrix.

---

## Supported Architectures (baremetal/)

Tailored images for silicon-specific development without a heavy OS:

* **ARM:** arm-none-eabi-gcc for STM32, NRF52, SAM, and more.
* **RISC-V:** riscv64-unknown-elf (supporting both 32 and 64-bit) for ESP32-C series, SiFive, and GD32.
* **AVR (ATmega):** avr-gcc and avrdude for Arduino-style hardware and industrial ATmega/ATtiny chips.
* **PIC:** Support for Microchip's 8-bit and 16-bit lines using XC8/XC16.
* **8051:** SDCC (Small Device C Compiler) for classic 8-bit microcontrollers.

---

### A Note on USB Passthrough

To use the tools in `debug-tools/`, you must pass the host USB device to the container. On Linux, this is typically handled via:

```bash
--device /dev/bus/usb:/dev/bus/usb
```

On Windows/macOS, `usbipd-win` or similar bridges are required.
