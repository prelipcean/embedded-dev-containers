# U-Boot Images

Docker images for building the U-Boot bootloader for ARM32 and ARM64 targets.

---

## What is U-Boot?

**U-Boot (Universal Boot Loader)** is the first software that runs when you power on an embedded board. It:

1. Initializes hardware (RAM, clocks, peripherals)
2. Loads the Linux kernel (or other OS) from storage
3. Passes configuration to the kernel and starts it

Think of U-Boot like the BIOS/UEFI on your PC, but for embedded devices like Raspberry Pi, BeagleBone, etc.

### Why Build U-Boot Yourself?

- Add support for custom hardware
- Enable/disable features (USB, network boot, etc.)
- Debug boot issues
- Learn how embedded systems start up

---

## Available Images

| Image | Description | Cross-compilers |
|-------|-------------|-----------------|
| `uboot-dev` | Full U-Boot build environment | ARM32, ARM64 |

---

## Quick Start (Step-by-Step)

### 1. Build the Docker Image

```bash
# Navigate to the uboot folder
cd uboot/

# Build the image (takes ~2 minutes)
docker build -t uboot-dev -f Dockerfile .
```

**What this does:** Creates a Docker image named `uboot-dev` with all compilers and tools pre-installed.

### 2. Run the Container

```bash
# Run interactively with a volume mount
docker run -it --rm -v /path/to/uboot:/workspace/uboot uboot-dev
```

**Explanation of flags:**
- `-it` = Interactive terminal (you can type commands)
- `--rm` = Delete container when you exit
- `-v /path/to/uboot:/workspace/uboot` = Mount your host folder into the container

### 3. Clone U-Boot Source (Inside Container)

```bash
cd /workspace/uboot
git clone https://source.denx.de/u-boot/u-boot.git .
```

### 4. Build for Your Board

```bash
# See available board configurations
uboot-build --list | grep -i raspberry

# Build for Raspberry Pi 4
uboot-build rpi_4_defconfig
```

**Output files:** `u-boot.bin`, `u-boot.img` in the source directory.

---

## Cross-Compilers Included

A **cross-compiler** runs on your PC (x86) but produces code for a different architecture (ARM).

| Compiler Prefix | Target Architecture | Example Boards |
|-----------------|---------------------|----------------|
| `arm-linux-gnueabi-` | ARM32 (soft-float) | Older ARM boards |
| `arm-linux-gnueabihf-` | ARM32 (hard-float) | BeagleBone, RPi Zero |
| `aarch64-linux-gnu-` | ARM64 / ARMv8 | RPi 3/4, Jetson |

### How to Switch Architectures

```bash
# For ARM64 boards (Raspberry Pi 4, Jetson)
export CROSS_COMPILE=aarch64-linux-gnu-

# For ARM32 boards (BeagleBone Black)
export CROSS_COMPILE=arm-linux-gnueabihf-
```

---

## Building Manually (Without Helper Script)

```bash
# 1. Set the cross-compiler
export CROSS_COMPILE=aarch64-linux-gnu-

# 2. Configure for your board
make odroid-c2_defconfig

# 3. (Optional) Customize configuration
make menuconfig

# 4. Build
make -j$(nproc)
```

**What is `-j$(nproc)`?** It runs the build in parallel using all CPU cores for faster compilation.

---

## Helper Script: `uboot-build`

The container includes a helper script to simplify builds:

```bash
uboot-build <defconfig>              # Configure and build
uboot-build <defconfig> menuconfig   # Configure, customize, build
uboot-build <defconfig> clean        # Clean build artifacts
uboot-build --list                   # List all board configs
uboot-build --help                   # Show help
```

---

## Common Board Configurations

| Board | Command | Architecture |
|-------|---------|--------------|
| BeagleBone Black | `uboot-build am335x_evm_defconfig` | ARM32 |
| Raspberry Pi 4 | `uboot-build rpi_4_defconfig` | ARM64 |
| Raspberry Pi 3 | `uboot-build rpi_3_defconfig` | ARM64 |
| Raspberry Pi Zero | `uboot-build rpi_0_w_defconfig` | ARM32 |
| Odroid C2 | `uboot-build odroid-c2_defconfig` | ARM64 |
| Orange Pi PC | `uboot-build orangepi_pc_defconfig` | ARM32 |

---

## Understanding the Build Output

After a successful build, you'll see files like:

| File | Description |
|------|-------------|
| `u-boot` | ELF executable (for debugging) |
| `u-boot.bin` | Raw binary image |
| `u-boot.img` | Image with header (for some boards) |
| `u-boot.dtb` | Device tree blob |
| `SPL` or `MLO` | Secondary Program Loader (first-stage bootloader) |

---

## Troubleshooting

### "No rule to make target"
You probably haven't configured yet. Run `make <board>_defconfig` first.

### "arm-linux-gnueabihf-gcc: not found"
The cross-compiler isn't in PATH. Make sure you're inside the container.

### Build fails with missing headers
Run `make mrproper` to clean everything, then reconfigure.

---

## Next Steps After Building

1. **Copy to SD card:** Place `u-boot.bin` or `u-boot.img` in the boot partition
2. **Test on hardware:** Connect serial console (115200 baud) to see U-Boot messages
3. **Configure boot:** Set up U-Boot environment variables for your kernel

---

## References

- [U-Boot Official Documentation](https://docs.u-boot.org/)
- [U-Boot Git Repository](https://source.denx.de/u-boot/u-boot)
- [U-Boot Mailing List Archives](https://lists.denx.de/pipermail/u-boot/)
