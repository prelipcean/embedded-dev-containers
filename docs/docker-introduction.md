# Docker Introduction for Embedded Development

A comprehensive guide to Docker for embedded systems developers.

---

## 📋 Table of Contents

1. [What is Docker?](#what-is-docker)
2. [Installation](#installation)
3. [Basic Concepts](#basic-concepts)
4. [Essential Commands](#essential-commands)
5. [Working with Images](#working-with-images)
6. [Working with Containers](#working-with-containers)
7. [Dockerfile Basics](#dockerfile-basics)
8. [Volumes and Data Persistence](#volumes-and-data-persistence)
9. [Networking](#networking)
10. [Docker Compose](#docker-compose)
11. [Best Practices](#best-practices)

---

## What is Docker?

Docker is a platform for developing, shipping, and running applications in **containers** — lightweight, isolated environments that package code and dependencies together.

### Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Docker Client  │ ──► │   Docker Host   │ ──► │ Image Registry  │
│  (CLI commands) │     │ (runs containers)│     │ (Docker Hub)    │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```

**Key Components:**
- **Docker Client**: Command-line tool you use (`docker` commands)
- **Docker Host/Daemon**: Background service that manages containers
- **Registry**: Storage for Docker images (Docker Hub, GHCR, etc.)

---

## Installation

### macOS

📖 [Official Mac Installation Guide](https://docs.docker.com/desktop/setup/install/mac-install/)

### Windows

📖 [Official Windows Installation Guide](https://docs.docker.com/desktop/setup/install/windows-install/)

### Ubuntu/Linux

📖 [Official Ubuntu Installation Guide](https://docs.docker.com/desktop/setup/install/linux/ubuntu/)

### Verify Installation

```bash
docker --version
# Output: Docker version 24.x.x, build xxxxxxx
```

### Test Docker

```bash
docker run hello-world
```

🎮 **Try Docker online:** [Play with Docker](https://labs.play-with-docker.com/)

---

## Running Docker Without sudo (Linux)

📖 [Post-installation steps](https://docs.docker.com/engine/install/linux-postinstall/)

### Step 1: Create the docker group

```bash
sudo groupadd docker
```

### Step 2: Add your user to the docker group

```bash
sudo usermod -aG docker $USER
```

### Step 3: Apply the changes

Log out and log back in, or run:

```bash
newgrp docker
```

> **Note:** If running Linux in a VM, you may need to restart the VM.

### Step 4: Verify

```bash
docker run hello-world
```

---

## Basic Concepts

### Images vs Containers

| Concept | Description | Analogy |
|---------|-------------|---------|
| **Image** | Read-only template with instructions | Recipe / Blueprint |
| **Container** | Running instance of an image | Cooked meal / Building |

### Image Tags

Images use tags to specify versions:

```bash
docker pull ubuntu:22.04    # Ubuntu 22.04 (Jammy)
docker pull ubuntu:20.04    # Ubuntu 20.04 (Focal)
docker pull ubuntu:latest   # Latest stable release
```

---

## Essential Commands

### Quick Reference

| Command | Description |
|---------|-------------|
| `docker --version` | Show Docker version |
| `docker --help` | Show help |
| `docker ps` | List running containers |
| `docker ps -a` | List all containers (including stopped) |
| `docker images` | List local images |
| `docker pull <image>` | Download an image |
| `docker run <image>` | Create and start a container |
| `docker stop <container>` | Stop a container gracefully |
| `docker kill <container>` | Force stop a container |
| `docker rm <container>` | Remove a container |
| `docker rmi <image>` | Remove an image |
| `docker logs <container>` | View container logs |
| `docker exec -it <container> <cmd>` | Run command in container |

---

## Working with Images

### Search for Images

```bash
docker search ubuntu
```

### Pull an Image

```bash
# Pull latest
docker pull nginx

# Pull specific version
docker pull ubuntu:22.04

# Pull all tags (use with caution)
docker pull --all-tags hello-world
```

### List Local Images

```bash
docker images

# Show only image IDs
docker images -q

# Show first 4 image IDs
docker images -q | head -n 4
```

### Remove Images

```bash
# Remove single image
docker rmi <image_id>

# Force remove
docker rmi -f <image_id>

# Remove all images
docker rmi $(docker images -q)
```

### Tag Images

```bash
# Tag for pushing to registry
docker tag myimage:latest username/myimage:v1.0.0

# Push to Docker Hub
docker push username/myimage:v1.0.0
```

### View Image History

```bash
# See layers and build history
docker history <image_name>
```

---

## Working with Containers

### Run a Container

```bash
# Basic run
docker run nginx

# Run in detached mode (background)
docker run -d nginx

# Run with port mapping
docker run -d -p 8080:80 nginx

# Run with name
docker run -d -p 8080:80 --name web-server nginx

# Run interactively with shell
docker run -it ubuntu:22.04 bash

# Run and remove after exit
docker run --rm -it ubuntu:22.04 bash
```

### Port Mapping Explained

```
-p <host_port>:<container_port>
-p 8080:80  # Access container's port 80 via localhost:8080
```

### Test a Container

```bash
curl http://localhost:8080
```

### Container Management

```bash
# List running containers
docker ps

# List all containers
docker ps -a

# Filter containers
docker ps --filter name=web-server

# Get container IDs only
docker ps -q
```

### Stop and Remove

```bash
# Stop gracefully
docker stop <container_name>

# Force stop
docker kill <container_name>

# Remove container
docker rm <container_id>

# Stop all running containers
docker stop $(docker ps -q)

# Remove all containers
docker rm $(docker ps -aq)

# Force remove all containers
docker rm -f $(docker ps -aq)
```

### Start Existing Container

```bash
# Start a stopped container
docker start <container_id>
```

### Pause and Unpause

```bash
docker pause <container_name>
docker unpause <container_name>
```

### View Logs

```bash
# View logs
docker logs <container_name>

# Follow logs in real-time
docker logs -f <container_name>
```

### Execute Commands in Container

```bash
# Interactive shell
docker exec -it <container_name> bash

# Run single command
docker exec <container_name> ls -la
```

### Container Stats

```bash
# View resource usage
docker stats
```

---

## Dockerfile Basics

A Dockerfile contains instructions to build an image.

### Simple Example

```dockerfile
# Use a base image
FROM ubuntu:22.04

# Install packages
RUN apt-get update && apt-get install -y \
    curl \
    vim

# Set working directory
WORKDIR /app

# Copy files
COPY . .

# Set environment variables
ENV PORT=3000

# Expose port
EXPOSE 3000

# Command to run
CMD ["bash"]
```

### Build an Image

```bash
# Build from current directory
docker build -t my-image .

# Build with specific Dockerfile
docker build -t my-image -f Dockerfile.dev .

# Build with build arguments
docker build --build-arg VERSION=1.0 -t my-image .
```

### Example: System Info Image

```dockerfile
# Use a base image
FROM ubuntu:latest

# Install necessary tools
RUN apt-get update && apt-get install -y procps

# Command to run when container starts
CMD ["/bin/bash", "-c", "echo 'Container Information:' && uname -a && echo 'OS Release:' && cat /etc/os-release"]
```

Build and run:

```bash
docker build -t kernel-info .
docker run kernel-info
```

### .dockerignore File

Exclude files from the build context:

```
# .dockerignore
node_modules
.git
.env*
*.log
```

---

## Environment Variables

### In Dockerfile

```dockerfile
ENV PORT=3000
ENV NODE_ENV=production
```

### At Runtime

```bash
# Single variable
docker run -e PORT=5000 my-image

# Multiple variables
docker run -e PORT=5000 -e DEBUG=true my-image

# From .env file
docker run --env-file .env.prod my-image
```

---

## Volumes and Data Persistence

### Types of Mounts

| Type | Use Case | Command |
|------|----------|---------|
| **Bind Mount** | Development (live code reload) | `-v ./src:/app/src` |
| **Named Volume** | Database storage, persistent data | `-v mydata:/data` |

### Bind Mounts

```bash
# Mount current directory
docker run -v $(pwd):/app my-image

# Mount specific folder
docker run -v ./src:/app/src my-image
```

### Named Volumes

```bash
# Create a volume
docker volume create my-data

# Use the volume
docker run -v my-data:/data my-image

# List volumes
docker volume ls

# Inspect volume
docker volume inspect my-data

# Remove volume
docker volume rm my-data

# Remove dangling volumes
docker volume rm $(docker volume ls -f dangling=true -q)
```

---

## Networking

### Network Types

| Type | Description |
|------|-------------|
| **bridge** | Default network, containers can communicate via IP |
| **host** | Container shares host's network (Linux only) |
| **none** | No network access |
| **custom** | User-defined networks with DNS resolution |

### List Networks

```bash
docker network ls
```

### Create Custom Network

```bash
docker network create app-net
```

### Run Container on Network

```bash
docker run -d --network app-net --name webserver nginx
```

### Connect Existing Container

```bash
docker network connect app-net <container_name>
```

### DNS Resolution

Custom networks provide automatic DNS resolution by container name:

```bash
# Create network and containers
docker network create app-net
docker run -d --network app-net --name webserver nginx

# From another container on same network
docker run -it --network app-net alpine sh
# Inside container:
curl webserver  # Works! DNS resolves "webserver"
```

> **Note:** Default bridge network does NOT support DNS resolution by name.

### Host Network (Linux Only)

```bash
docker run -d --network host nginx
# Container binds directly to host ports
curl http://localhost
```

### Inspect Network

```bash
docker network inspect bridge
docker network inspect app-net
```

### Remove Network

```bash
docker network rm app-net

# Remove unused networks
docker network prune
```

---

## Restart Policies

| Policy | Description |
|--------|-------------|
| `no` | Never restart (default) |
| `on-failure` | Restart only on failure |
| `on-failure:N` | Restart on failure, max N times |
| `always` | Always restart |
| `unless-stopped` | Restart unless manually stopped |

### Examples

```bash
# Restart on failure
docker run -d --restart on-failure my-app

# Restart on failure, max 3 attempts
docker run -d --restart on-failure:3 my-app

# Always restart
docker run -d --restart always my-app

# Restart unless stopped
docker run -d --restart unless-stopped my-app
```

### Check Restart Count

```bash
docker inspect <container> | grep Restart
```

---

## System Cleanup

### docker system prune

Removes unused resources:

```bash
# Remove stopped containers, unused networks, dangling images
docker system prune

# Also remove unused volumes (CAUTION!)
docker system prune --volumes

# Remove ALL unused images (not just dangling)
docker system prune -a

# Skip confirmation
docker system prune -f
```

**What it removes:**
- ✓ Stopped containers
- ✓ Unused networks
- ✓ Dangling images
- ✓ Build cache
- ✗ Volumes (unless `--volumes` flag)

---

## Docker Compose

Docker Compose manages multi-container applications.

### Check Version

```bash
docker compose version
# or older syntax:
docker-compose version
```

### Example docker-compose.yml

```yaml
version: '3.8'
services:
  web:
    build: .
    ports:
      - "3000:3000"
    volumes:
      - ./src:/app/src
    environment:
      - NODE_ENV=development
    depends_on:
      - db
  
  db:
    image: mongodb/mongodb-community-server:7.0.6-ubuntu2204
    volumes:
      - db-data:/data/db
    environment:
      - MONGODB_INITDB_ROOT_USERNAME=root
      - MONGODB_INITDB_ROOT_PASSWORD=secret

volumes:
  db-data:
```

### Compose Commands

```bash
# Start services
docker compose up

# Start in background
docker compose up -d

# Stop services
docker compose down

# Stop and remove volumes
docker compose down -v

# View logs
docker compose logs -f
```

---

## Common Docker Run Examples

### Development Container with VS Code Server

```bash
docker run --rm -it \
    -p 2222:22 \
    -p 8800:8800 \
    --name dev-container \
    -v "$(pwd)/workspace:/workspace" \
    -w /workspace \
    linux-dev-image:latest
```

**Flags explained:**
- `--rm` — Remove container on exit
- `-it` — Interactive terminal
- `-p 2222:22` — SSH port mapping
- `-p 8800:8800` — VS Code Server port
- `--name` — Container name
- `-v` — Mount local workspace
- `-w` — Set working directory

### Embedded Development Container

```bash
docker run --rm -it \
    -p 2222:22 \
    -p 8800:8800 \
    --name embedded-dev \
    -v "$(pwd)/workspace:/workspace" \
    -w /workspace \
    linux-dd:latest
```

---

## Useful Resources

### Official Documentation
- [Docker Documentation](https://docs.docker.com/)
- [Docker Hub](https://hub.docker.com/)
- [Dockerfile Reference](https://docs.docker.com/engine/reference/builder/)

### Additional Tools
- [Node.js Download](https://nodejs.org/en/download)
- [Node.js on WSL](https://learn.microsoft.com/en-us/windows/dev-environment/javascript/nodejs-on-wsl)

---

## Quick Command Cheatsheet

```bash
# Images
docker pull <image>              # Download image
docker images                    # List images
docker rmi <image>               # Remove image

# Containers
docker run -d -p 8080:80 <image> # Run detached with port
docker ps                        # List running
docker ps -a                     # List all
docker stop <container>          # Stop
docker rm <container>            # Remove
docker logs -f <container>       # Follow logs
docker exec -it <container> bash # Shell access

# Cleanup
docker system prune              # Clean unused resources
docker volume prune              # Clean unused volumes
docker network prune             # Clean unused networks

# Build
docker build -t <name> .         # Build image
docker build -f Dockerfile.dev . # Build with specific file
```
