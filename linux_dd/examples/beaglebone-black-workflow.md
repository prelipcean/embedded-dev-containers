# BeagleBone Black Development Workflow

Step-by-step guide for kernel module development on BeagleBone Black using the `linux-dd` Docker container.

---

## 📋 Prerequisites

- BeagleBone Black with Debian installed
- BeagleBone connected to your network (e.g., via USB or Ethernet)
- `linux-dd` Docker container running

---

## 1️⃣ Connect to BeagleBone Black

### SSH into the board

```bash
ssh debian@192.168.1.230
```

> **Note:** Default password is usually `temppwd` or check your Debian image documentation.

### Copy files to remote board

```bash
scp update.sh debian@192.168.1.230:/home/debian/
```

---

## 2️⃣ Get Board Information

Run these commands **on the BeagleBone** to identify the kernel version:

```bash
uname -a
# Output: Linux BeagleBone 5.10.168-ti-r82 #1bullseye SMP PREEMPT Wed Feb 5 22:13:25 UTC 2025 armv7l GNU/Linux

uname -r
# Output: 5.10.168-ti-r82
```

**Important:** Note the kernel version (`5.10.168-ti-r82`) — you need to build your modules against this exact version!

---

## 3️⃣ Clone the Matching Kernel Source

Run this **inside the Docker container**:

```bash
cd /workspace/kernel

# Clone only the branch matching your board's kernel
git clone --single-branch --branch v5.10.168-ti-r82 https://github.com/beagleboard/linux.git .
```

### Useful Git Commands

```bash
# If repo was cloned from host (not inside Docker), fix permissions
git config --global --add safe.directory /workspace/kernel

# Clean all build artifacts
git clean -xfd

# Check status
git status
```

---

## 4️⃣ Verify Cross-Compiler

```bash
which arm-linux-gnueabihf-gcc
# Output: /usr/bin/arm-linux-gnueabihf-gcc

arm-linux-gnueabihf-gcc --version
# Output: arm-linux-gnueabihf-gcc (Ubuntu 11.4.0-1ubuntu1~22.04) 11.4.0
```

---

## 5️⃣ Configure the Kernel

### Clean previous builds (optional)

```bash
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- distclean
```

### Find available device configurations

```bash
find ./arch/arm/ -name "*defconfig*" -type f

# View BeagleBone config
cat ./arch/arm/configs/bb.org_defconfig
```

### Apply BeagleBone configuration

```bash
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- bb.org_defconfig
```

### (Optional) Customize configuration

```bash
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- menuconfig
```

---

## 6️⃣ Build the Kernel (Optional)

If you need to build the full kernel image:

```bash
# Build uImage and device tree blobs
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- uImage dtbs LOADADDR=0x80008000 -j16
```

---

## 7️⃣ Build Kernel Modules

### Build all in-tree modules

```bash
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- modules -j16
```

### Install modules to a root filesystem folder

```bash
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- INSTALL_MOD_PATH=/path/to/rootfs modules_install
```

---

## 8️⃣ Build Your Out-of-Tree Module

### Example Makefile for a custom driver

Create `Makefile` in your driver directory:

```makefile
# Driver object file
obj-m := pcd.o

# Cross-compilation settings
ARCH = arm
CROSS_COMPILE = arm-linux-gnueabihf-

# Kernel source directories
KERN_DIR = /workspace/kernel/
HOST_KERN_DIR = /lib/modules/$(shell uname -r)/build/

# Build for ARM target (BeagleBone)
all:
	make ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE) -C $(KERN_DIR) M=$(PWD) modules

# Clean build artifacts
clean:
	make -C $(HOST_KERN_DIR) M=$(PWD) clean
	make ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE) -C $(KERN_DIR) M=$(PWD) clean

# Show available make targets
help:
	make ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE) -C $(KERN_DIR) M=$(PWD) help

# Build for host machine (for testing on x86)
host:
	make -C $(HOST_KERN_DIR) M=$(PWD) modules
```

### Build the module

```bash
cd /workspace/drivers/pcd
make
```

**Output:** `pcd.ko` — your loadable kernel module

---

## 9️⃣ Deploy to BeagleBone Black

### Copy module from Docker container to board

```bash
scp pcd.ko debian@192.168.1.230:/home/debian/
```

---

## 🔟 Test on BeagleBone Black

### Using tmux for split terminal (recommended)

```bash
# Start tmux
tmux

# Split terminal vertically
# Press: CTRL+B then %

# Move to right pane
# Press: CTRL+B then → (right arrow)

# Watch kernel messages in real-time
sudo dmesg -WT

# Move back to left pane
# Press: CTRL+B then ← (left arrow)
```

### Load and test the module

```bash
# Load the module
sudo insmod pcd.ko

# Check if device class was created
cd /sys/class/pcd_class/

# View device number (major:minor)
cat pcd/dev

# View device events
cat pcd/uevent

# Check device node
ls -l /dev/pcd

# Return home
cd ~

# Unload the module
sudo rmmod pcd

# Verify it's removed
ls /sys/class/
```

### Testing device read/write (as root)

```bash
# Switch to root
su -

# Load module
insmod pcd.ko

# Write to device
echo "Hello World!" > /dev/pcd

# Read from device
cat /dev/pcd

# Unload module
rmmod pcd
```

---

## 📝 Quick Reference

### Environment Variables

```bash
export ARCH=arm
export CROSS_COMPILE=arm-linux-gnueabihf-
export KERN_DIR=/workspace/kernel
```

### Common Commands

| Task | Command |
|------|---------|
| Configure kernel | `make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- bb.org_defconfig` |
| Build modules | `make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- modules -j16` |
| Clean build | `make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- distclean` |
| Load module | `sudo insmod module.ko` |
| Unload module | `sudo rmmod module` |
| View kernel log | `sudo dmesg -WT` |

### Tmux Shortcuts

| Action | Keys |
|--------|------|
| Split vertical | `CTRL+B` then `%` |
| Split horizontal | `CTRL+B` then `"` |
| Move right | `CTRL+B` then `→` |
| Move left | `CTRL+B` then `←` |
| Detach session | `CTRL+B` then `d` |
| Reattach session | `tmux attach` |

---

## 🔗 References

- [BeagleBone Linux Kernel](https://github.com/beagleboard/linux)
- [BeagleBone Documentation](https://docs.beagleboard.org/)
- [Linux Kernel Module Programming Guide](https://tldp.org/LDP/lkmpg/2.6/html/)
