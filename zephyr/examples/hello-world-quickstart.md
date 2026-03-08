# Zephyr Hello World Quickstart

A step-by-step guide to run your first Zephyr application — the classic Hello World program.

---

## 🎯 Goal

By the end of this guide, you will:
1. Initialize a Zephyr workspace
2. Build the Hello World sample
3. Run it in the QEMU emulator
4. See the output: `Hello World! qemu_x86`

---

## 📋 Prerequisites

- Docker installed and running
- Zephyr container built (`docker build -t zephyr-dev:latest .`)

---

## 🚀 Step-by-Step Instructions

### Step 1: Start the Container

```bash
# Start the Zephyr development container
docker run -it --rm \
    -v $(pwd)/projects:/workspace/projects \
    --name zephyr \
    zephyr-dev:latest
```

**Windows PowerShell:**
```powershell
docker run -it --rm `
    -v ${PWD}/projects:/workspace/projects `
    --name zephyr `
    zephyr-dev:latest
```

You should see the welcome banner:
```
==============================================
  Zephyr RTOS Development Environment
==============================================

  Zephyr SDK Version: 0.17.0
  SDK Install Dir:    /opt/zephyr-sdk
  Python venv:        /opt/zephyr-venv

  West version:       West version: v1.5.0
  ...
```

---

### Step 2: Initialize Zephyr Workspace

Create a new folder and initialize the Zephyr workspace:

```bash
# Create and enter workspace directory
cd /projects
mkdir -p zephyrproject
cd zephyrproject

# Initialize west workspace with Zephyr
west init -m https://github.com/zephyrproject-rtos/zephyr

# Enter the zephyr directory
cd zephyr

# Download all Zephyr modules and dependencies
west update

# Install Python requirements (IMPORTANT!)
pip install -r scripts/requirements.txt
```

> **⏱️ Note**: The `west update` command downloads ~1-2GB of data. This may take 10-30 minutes depending on your internet connection.

> **⚠️ Important**: The `pip install -r scripts/requirements.txt` step is required! Without it, you'll get errors like `ModuleNotFoundError: No module named 'jsonschema'`.

---

### Step 3: Build Hello World

Build the Hello World sample for the QEMU x86 emulator:

```bash
# Build for QEMU x86 target
west build -b qemu_x86 samples/hello_world
```

**Expected output:**
```
-- west build: generating a build system
Loading Zephyr default modules (Zephyr base).
-- Application: /workspace/projects/zephyrproject/zephyr/samples/hello_world
-- CMake version: 3.28.3
-- Found Python3: /opt/zephyr-venv/bin/python3 (found suitable version "3.10.12", minimum required is "3.10")
-- Cache files will be written to: /root/.cache/zephyr
-- Zephyr version: 4.3.99 (/workspace/projects/zephyrproject/zephyr)
-- Found west (found suitable version "1.5.0", minimum required is "0.14.0")
-- Board: qemu_x86, qualifiers: atom
-- Found host-tools: zephyr 0.17.0 (/opt/zephyr-sdk)
-- Found toolchain: zephyr 0.17.0 (/opt/zephyr-sdk)
-- Found Dtc: /opt/zephyr-sdk/sysroots/x86_64-pokysdk-linux/usr/bin/dtc (found suitable version "1.6.0")
...
-- The C compiler identification is GNU 12.2.0
-- Using ccache: /usr/bin/ccache
-- Configuring done
-- Generating done
-- Build files have been written to: /workspace/projects/zephyrproject/zephyr/build
-- west build: building application
[1/131] Generating include/generated/zephyr/version.h
-- Zephyr version: 4.3.99, build: v4.3.0-5193-g4f3478391a3c
...
[131/131] Linking C executable zephyr/zephyr.elf
Memory region         Used Size  Region Size  %age Used
             RAM:      106656 B        31 MB      0.33%
        IDT_LIST:          0 GB         2 KB      0.00%
Generating files from .../zephyr.elf for board: qemu_x86/atom
```

---

### Step 4: Run in QEMU Emulator

Run the built application in QEMU:

```bash
west build -t run
```

**Or use the shorthand:**
```bash
west run
```

---

### Step 5: Verify Output ✅

If everything works correctly, you'll see:

```
[0/1] To exit from QEMU enter: 'CTRL+a, x'[QEMU] CPU: qemu32,+nx,+pae
SeaBIOS (version zephyr-v1.0.0-0-g31d4e0e-dirty-20200714_234759-fv-az50-zephyr)
Booting from ROM..
*** Booting Zephyr OS build v4.3.0-5193-g4f3478391a3c ***
Hello World! qemu_x86/atom
```

**🎉 Congratulations!** You've successfully run your first Zephyr application!

> **To exit QEMU**: Press `Ctrl+A`, then `X` (QEMU will show `QEMU: Terminated`)

---

## 🔄 Quick Reference (All Commands)

Here's the complete sequence for copy-paste:

```bash
# Inside the container
cd /workspace
mkdir -p zephyrproject
cd zephyrproject

# Initialize and update
west init -m https://github.com/zephyrproject-rtos/zephyr
cd zephyr
west update

# Install Python requirements (required!)
pip install -r scripts/requirements.txt

# Build and run
west build -b qemu_x86 samples/hello_world
west run
```

---

## 🔧 Alternative: Use the Setup Script

The container includes a helper script that automates workspace initialization:

```bash
# Run the setup script
zephyr-setup

# Then build and run
cd /workspace/zephyrproject/zephyr
west build -b qemu_x86 samples/hello_world
west run
```

---

## 🎯 Try Other Boards

Once Hello World works, try other targets:

### QEMU ARM Cortex-M3
```bash
west build -p always -b qemu_cortex_m3 samples/hello_world
west run
```
**Output:** `Hello World! qemu_cortex_m3`

### Native POSIX (Linux Process)
```bash
west build -p always -b native_posix samples/hello_world
./build/zephyr/zephyr.exe
```
**Output:** `Hello World! native_posix`

### QEMU RISC-V
```bash
west build -p always -b qemu_riscv32 samples/hello_world
west run
```
**Output:** `Hello World! qemu_riscv32`

> **Note**: The `-p always` flag forces a clean rebuild (pristine build).

---

## 🐛 Troubleshooting

### "West not found"
```bash
source /opt/zephyr-venv/bin/activate
```

### "Board not found"
```bash
# List available boards
west boards | grep -i qemu
west boards | grep -i native
```

### Build errors after `west update`
```bash
# Install Python requirements
pip install -r scripts/requirements.txt
```

### QEMU doesn't exit
Press `Ctrl+A`, then `X` to exit QEMU.

---

## 📚 Next Steps

1. **Explore more samples:**
   ```bash
   ls samples/
   # basic/     - Blinky, Hello World, etc.
   # bluetooth/ - BLE examples
   # net/       - Networking
   # drivers/   - Hardware drivers
   ```

2. **Try the Blinky sample:**
   ```bash
   west build -p always -b qemu_cortex_m3 samples/basic/blinky
   west run
   ```

3. **Create your own application** — see the README for instructions.

---

## 📖 References

- [Zephyr Getting Started Guide](https://docs.zephyrproject.org/latest/develop/getting_started/index.html)
- [Zephyr Hello World Sample](https://docs.zephyrproject.org/latest/samples/hello_world/README.html)
- [Zephyr Supported Boards](https://docs.zephyrproject.org/latest/boards/index.html)
