# Overview

This repository provides Docker/Dev Container images for embedded, RTOS, robotics, and C/C++ testing workflows.

---

## What Problem Does This Solve?

Embedded development traditionally requires:
- Installing specific compiler versions
- Managing multiple toolchains for different targets
- Setting up complex build environments
- Dealing with "it works on my machine" issues

**This repository solves these problems** by packaging everything into Docker containers that work identically on any machine.

---

## How Docker Containers Work (Simplified)

```
┌─────────────────────────────────────────────────────────┐
│                    Your Computer                        │
│  ┌─────────────────┐  ┌─────────────────┐              │
│  │  U-Boot         │  │  Linux Driver   │              │
│  │  Container      │  │  Container      │  ...more     │
│  │                 │  │                 │              │
│  │ • ARM compiler  │  │ • ARM compiler  │              │
│  │ • Build tools   │  │ • Kernel tools  │              │
│  │ • U-Boot source │  │ • VS Code Server│              │
│  └─────────────────┘  └─────────────────┘              │
│                                                         │
│  ┌─────────────────────────────────────────────────┐   │
│  │              Docker Engine                       │   │
│  └─────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

Each container is isolated — you can have multiple versions of compilers without conflicts.

---

## Stacks Covered

| Stack | Folder | Status | Description |
|-------|--------|--------|-------------|
| U-Boot | `uboot/` | ✅ Ready | Bootloader for ARM32/ARM64 boards |
| Linux Drivers | `linux_dd/` | ✅ Ready | Kernel module development |
| Yocto | `yocto/` | 🔜 Planned | Custom Linux distro builder |
| Buildroot | `buildroot/` | 🔜 Planned | Lightweight embedded Linux |
| Zephyr | `zephyr/` |  ✅ Ready | Real-time OS for microcontrollers |
| FreeRTOS | `freertos/` | 🔜 Planned | Popular embedded RTOS |
| Bare metal | `baremetal/` | 🔜 Planned | No-OS toolchains |
| Rust | `rust/` | 🔜 Planned | Embedded Rust development |
| ROS 2 | `ros2/` | 🔜 Planned | Robot Operating System |
| Robotics | `robotics/` | 🔜 Planned | Gazebo, MoveIt2, etc. |
| Testing | `testing/` | 🔜 Planned | Unity, GoogleTest for C/C++ |
| Android | `android/` | 🔜 Planned | AOSP build environment |
| Debug Tools | `debug-tools/` | 🔜 Planned | OpenOCD, J-Link, Sigrok |
| Simulation | `simulation/` | 🔜 Planned | QEMU, Renode, Verilator |

---

## Quick Start Guide

### Step 1: Install Docker

**Windows/macOS:**
1. Download Docker Desktop: https://www.docker.com/products/docker-desktop
2. Install and start Docker Desktop
3. Verify: `docker --version`

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get update
sudo apt-get install docker.io
sudo systemctl start docker
sudo usermod -aG docker $USER  # Log out and back in
```

### Step 2: Choose Your Stack

Navigate to the folder for your target:

```bash
cd uboot/        # For bootloader development
cd linux_dd/     # For Linux driver development
```

### Step 3: Build the Image

```bash
docker build -t <image-name> -f <Dockerfile> .

# Examples:
docker build -t uboot-dev -f Dockerfile .
docker build -t linux-dd -f Dockerfile.ldd .
```

### Step 4: Run the Container

```bash
docker run -it --rm -v /your/source:/workspace <image-name>

# Example with volume mount:
docker run -it --rm -v ~/projects/uboot:/workspace/uboot uboot-dev
```

---

## Understanding Common Commands

| Command | What It Does |
|---------|-------------|
| `docker build -t name .` | Build an image from Dockerfile |
| `docker run -it image` | Run container interactively |
| `docker run --rm image` | Remove container when it exits |
| `-v host:container` | Mount host folder into container |
| `-p 8080:80` | Map host port 8080 to container port 80 |
| `docker ps` | List running containers |
| `docker images` | List available images |
| `docker stop container` | Stop a running container |

---

## Registry and Distribution

Images are intended to be published to GitHub Container Registry (GHCR):

```bash
# Pull pre-built image (when available)
docker pull ghcr.io/your-org/uboot-dev:latest

# Or build locally from this repo
docker build -t uboot-dev -f uboot/Dockerfile uboot/
```

---

## Getting Help

- Check the README.md in each stack folder for specific instructions
- See `docs/usage/` for detailed guides
- Open an issue on GitHub for questions