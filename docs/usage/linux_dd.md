# Linux Device Driver Development Images

Docker images for Linux kernel module and device driver development targeting ARM32 and ARM64 boards.

---

## What is a Device Driver?

A **device driver** is code that allows the operating system to communicate with hardware. When you plug in a USB device, click a mouse, or read from a sensor, a device driver handles that communication.

### Types of Drivers

| Type | Description | Example |
|------|-------------|---------|
| **Character device** | Byte-by-byte access | Serial ports, sensors |
| **Block device** | Block-by-block access | Hard drives, SD cards |
| **Network device** | Packet-based | Ethernet, WiFi |

### Why Write Your Own Driver?

- Interface with custom hardware
- Learn how Linux works internally
- Optimize performance for specific use cases
- Add features to existing drivers

---

## What is a Kernel Module?

A **kernel module** is code that can be loaded into the Linux kernel at runtime — without rebooting. This is how most drivers work:

```bash
# Load a module
sudo insmod mydriver.ko

# List loaded modules
lsmod

# Remove a module
sudo rmmod mydriver
```

---

## Quick Start (Step-by-Step)

### 1. Build the Docker Image

```bash
cd linux_dd/
docker build -t linux-dd -f Dockerfile.ldd .
```

### 2. Run the Container

```bash
docker run -it --rm \
    -v /path/to/linux-kernel:/workspace/kernel \
    -v /path/to/your-drivers:/workspace/drivers \
    -p 8800:8800 \
    linux-dd
```

**Port 8800** gives you VS Code in your browser!

### 3. Access VS Code Server

Open: `http://localhost:8800`

You now have a full IDE with C/C++ support, connected to your driver source code.

---

## Understanding Cross-Compilation

Your PC uses an **x86/x64** processor. Your embedded board (BeagleBone, Raspberry Pi) uses an **ARM** processor. You need a **cross-compiler** to build code on your PC that runs on ARM.

```
┌─────────────────┐         ┌─────────────────┐
│   Your PC       │         │  Target Board   │
│   (x86_64)      │  ───►   │  (ARM)          │
│                 │  copy   │                 │
│  Cross-compile  │  .ko    │  insmod driver  │
│  driver here    │  file   │                 │
└─────────────────┘         └─────────────────┘
```

### Setting Up Cross-Compilation

```bash
# For BeagleBone Black (ARM32)
export ARCH=arm
export CROSS_COMPILE=arm-linux-gnueabihf-

# For Raspberry Pi 4 (ARM64)
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
```

---

## Building Your First Kernel Module

### Step 1: Get the Kernel Source

Your module must be built against the **same kernel version** running on your target board.

```bash
# Clone BeagleBone kernel
git clone https://github.com/beagleboard/linux.git /workspace/kernel
cd /workspace/kernel
git checkout 5.10  # Match your board's kernel version

# Or clone Raspberry Pi kernel
git clone https://github.com/raspberrypi/linux.git /workspace/kernel
```

### Step 2: Configure the Kernel

```bash
cd /workspace/kernel

# For BeagleBone
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- bb.org_defconfig

# For Raspberry Pi 4
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2711_defconfig
```

### Step 3: Prepare for Module Building

```bash
make ARCH=$ARCH CROSS_COMPILE=$CROSS_COMPILE modules_prepare
```

This creates the necessary headers and configuration — you don't need to build the entire kernel!

### Step 4: Write Your Driver

Create `/workspace/drivers/hello/hello.c`:

```c
#include <linux/init.h>
#include <linux/module.h>
#include <linux/kernel.h>

MODULE_LICENSE("GPL");              // Required - use GPL for kernel modules
MODULE_AUTHOR("Your Name");
MODULE_DESCRIPTION("My first driver");
MODULE_VERSION("1.0");

// Called when module is loaded (insmod)
static int __init hello_init(void)
{
    printk(KERN_INFO "Hello from my driver!\n");
    return 0;  // 0 = success
}

// Called when module is unloaded (rmmod)
static void __exit hello_exit(void)
{
    printk(KERN_INFO "Goodbye from my driver!\n");
}

// Register the functions
module_init(hello_init);
module_exit(hello_exit);
```

### Step 5: Create the Makefile

Create `/workspace/drivers/hello/Makefile`:

```makefile
# Object file to build
obj-m := hello.o

# Path to kernel source
KERNEL_SRC ?= /workspace/kernel

# Current directory
PWD := $(shell pwd)

# Build target
all:
	$(MAKE) -C $(KERNEL_SRC) M=$(PWD) modules

# Clean target
clean:
	$(MAKE) -C $(KERNEL_SRC) M=$(PWD) clean
```

### Step 6: Build the Module

```bash
cd /workspace/drivers/hello
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf-
```

**Output:** `hello.ko` — this is your loadable kernel module!

### Step 7: Copy to Target and Test

```bash
# Copy to your board (via SSH, SD card, or NFS)
scp hello.ko root@beaglebone:/root/

# On the board:
sudo insmod hello.ko
dmesg | tail          # See "Hello from my driver!"
sudo rmmod hello
dmesg | tail          # See "Goodbye from my driver!"
```

---

## Environment Variables Reference

| Variable | Default | Description |
|----------|---------|-------------|
| `ARCH` | `arm` | Target architecture |
| `CROSS_COMPILE` | `arm-linux-gnueabihf-` | Compiler prefix |
| `KERNEL_SRC` | `/workspace/kernel` | Kernel source path |

---

## Available Cross-Compilers

| Prefix | Target | Use Case |
|--------|--------|----------|
| `arm-linux-gnueabihf-` | ARM32 | BeagleBone, RPi Zero/1/2 |
| `aarch64-linux-gnu-` | ARM64 | RPi 3/4, Jetson, modern boards |
| Linaro GCC 7.5 | ARM32 | Older kernels (< 5.0) |

---

## Debugging Tools Included

| Tool | Purpose | Example |
|------|---------|---------|
| `gdb-multiarch` | Debug ARM code from x86 | `gdb-multiarch vmlinux` |
| `strace` | Trace system calls | `strace ./myapp` |
| `ltrace` | Trace library calls | `ltrace ./myapp` |
| `sparse` | Kernel code checker | `make C=1 modules` |
| `cppcheck` | C/C++ static analysis | `cppcheck mydriver.c` |

---

## Common Errors and Solutions

### "No rule to make target 'modules'"

**Cause:** Kernel not configured.  
**Fix:** Run `make <defconfig>` then `make modules_prepare`.

### "version magic" mismatch when loading

**Cause:** Module built against different kernel version.  
**Fix:** Build against the exact kernel running on your target.

### "Unknown symbol in module"

**Cause:** Missing dependency or kernel config.  
**Fix:** Enable the required kernel option in menuconfig.

### Cross-compiler not found

**Cause:** Not inside the container, or wrong CROSS_COMPILE.  
**Fix:** Verify you're in the container and `which arm-linux-gnueabihf-gcc` works.

---

## Typical Development Workflow

```
1. Boot your target board with a known kernel
2. Clone matching kernel source in container
3. Configure kernel with board's defconfig
4. Run modules_prepare
5. Write/edit your driver code
6. Build: make ARCH=... CROSS_COMPILE=...
7. Copy .ko to target
8. Test: insmod, check dmesg, rmmod
9. Repeat steps 5-8
```

---

## Supported Boards

| Board | ARCH | CROSS_COMPILE | Kernel Source |
|-------|------|---------------|---------------|
| BeagleBone Black | `arm` | `arm-linux-gnueabihf-` | github.com/beagleboard/linux |
| BeagleBone AI-64 | `arm64` | `aarch64-linux-gnu-` | github.com/beagleboard/linux |
| Raspberry Pi 3/4 | `arm64` | `aarch64-linux-gnu-` | github.com/raspberrypi/linux |
| Raspberry Pi Zero | `arm` | `arm-linux-gnueabihf-` | github.com/raspberrypi/linux |
| Orange Pi | `arm` | `arm-linux-gnueabihf-` | github.com/orangepi-xunlong/linux-orangepi |
| NVIDIA Jetson | `arm64` | `aarch64-linux-gnu-` | developer.nvidia.com |

---

## References

- [Linux Kernel Documentation](https://www.kernel.org/doc/html/latest/)
- [Linux Device Drivers, 3rd Edition (LDD3)](https://lwn.net/Kernel/LDD3/) — Free online!
- [Bootlin Training Materials](https://bootlin.com/training/kernel/)
- [BeagleBone Kernel Building](https://elinux.org/BeagleBone_Kernel_Compilation)
- [Raspberry Pi Kernel Building](https://www.raspberrypi.com/documentation/computers/linux_kernel.html)
