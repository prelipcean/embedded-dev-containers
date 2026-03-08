###############################################################################
# U-Boot Development Image for ARM Architecture
###############################################################################
# Provides a complete environment for building U-Boot for ARM32 and ARM64
# targets, including cross-compilers, device-tree tools, and Python utilities.
###############################################################################

## SETTINGS ##

# Ubuntu base image version (22.04 LTS for modern toolchain support)
ARG UBUNTU_VERSION_TAG=22.04

# Root password (change for production use)
ARG PASSWORD="temppwd"

# wget arguments
ARG WGET_ARGS="-q --show-progress --progress=bar:force:noscroll"

# Target host architecture (amd64 or arm64)
ARG TARGETARCH=amd64

###############################################################################
## BASE IMAGE ##
###############################################################################
FROM ubuntu:${UBUNTU_VERSION_TAG}

# Redeclare arguments after FROM
ARG PASSWORD
ARG WGET_ARGS
ARG TARGETARCH

# Set default shell during Docker image build to bash
SHELL ["/bin/bash", "-c"]

# Validate host architecture
RUN valid_archs="amd64 arm64"; \
    if [[ " $valid_archs " == *" $TARGETARCH "* ]]; then \
        echo "Host architecture $TARGETARCH is supported."; \
    else \
        echo "Error: Unsupported host architecture: $TARGETARCH. Valid: $valid_archs"; \
        exit 1; \
    fi

# Set non-interactive frontend for apt-get
ENV DEBIAN_FRONTEND=noninteractive

###############################################################################
# Core build dependencies (from U-Boot documentation)
###############################################################################
RUN apt-get update && apt-get install --no-install-recommends -y \
    # Compilers and build essentials
    bc \
    bison \
    build-essential \
    coccinelle \
    flex \
    gcc \
    make \
    swig \
    # ARM cross-compilers (32-bit and 64-bit)
    gcc-arm-linux-gnueabi \
    gcc-arm-linux-gnueabihf \
    gcc-aarch64-linux-gnu \
    # Device tree and firmware tools
    device-tree-compiler \
    dfu-util \
    efitools \
    u-boot-tools \
    # Disk and image utilities
    gdisk \
    graphviz \
    imagemagick \
    # Libraries
    libgnutls28-dev \
    libguestfs-tools \
    libncurses-dev \
    libpython3-dev \
    libsdl2-dev \
    libssl-dev \
    uuid-dev \
    # Compression tools
    lz4 \
    lzma \
    lzma-alone \
    lzop \
    xz-utils \
    zstd \
    # Python 3 and packages
    python3 \
    python3-asteval \
    python3-coverage \
    python3-dev \
    python3-filelock \
    python3-pip \
    python3-pkg-resources \
    python3-pycryptodome \
    python3-pyelftools \
    python3-pytest \
    python3-pytest-xdist \
    python3-sphinx-rtd-theme \
    python3-sphinxcontrib.apidoc \
    python3-subunit \
    python3-testtools \
    python3-venv \
    python3-virtualenv \
    # SSL and crypto
    openssl \
    pkg-config \
    # General utilities
    ca-certificates \
    curl \
    dos2unix \
    file \
    git \
    locales \
    mc \
    minicom \
    net-tools \
    openssh-server \
    tree \
    tmux \
    unzip \
    vim \
    wget \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

###############################################################################
# Set root password and configure SSH
###############################################################################
RUN echo "root:${PASSWORD}" | chpasswd

# Set up sshd working directory
RUN mkdir -p /var/run/sshd && chmod 0755 /var/run/sshd

# Allow root login via SSH
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Expose SSH port
EXPOSE 22

###############################################################################
# Initialize system locale (required by menuconfig)
###############################################################################
RUN sed -i '/^#.*en_US.UTF-8/s/^#//' /etc/locale.gen && \
    locale-gen en_US.UTF-8 && \
    update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

###############################################################################
# Set up working directories
###############################################################################
RUN mkdir -p /workspace/uboot && \
    mkdir -p /opt/toolchains

WORKDIR /workspace/uboot

###############################################################################
# Environment variables for cross-compilation
###############################################################################
# Default to ARM64 cross-compiler; override at runtime for ARM32
ENV CROSS_COMPILE_ARM32=arm-linux-gnueabihf-
ENV CROSS_COMPILE_ARM64=aarch64-linux-gnu-
ENV CROSS_COMPILE=${CROSS_COMPILE_ARM64}

# Add common build parallelism
ENV MAKEFLAGS="-j$(nproc)"

###############################################################################
# Helper scripts
###############################################################################
COPY scripts/entrypoint.sh /entrypoint.sh
COPY scripts/uboot-build.sh /usr/local/bin/uboot-build
RUN chmod +x /entrypoint.sh /usr/local/bin/uboot-build && \
    dos2unix /entrypoint.sh /usr/local/bin/uboot-build

###############################################################################
# Midnight Commander dark theme
###############################################################################
ENV MC_SKIN=dark

###############################################################################
# Labels
###############################################################################
LABEL maintainer="embedded-dev-containers"
LABEL description="U-Boot development environment for ARM32 and ARM64 targets"
LABEL version="1.0"

###############################################################################
# Entrypoint
###############################################################################
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]
