###############################################################################
# Zephyr RTOS Development Container
###############################################################################
# Complete development environment for Zephyr RTOS including:
# - Zephyr SDK with toolchains for ARM, RISC-V, x86, and more
# - West meta-tool for repository management and building
# - QEMU for hardware emulation
# - All required build dependencies
###############################################################################

## SETTINGS ##

# Ubuntu base image (24.04 LTS provides Python 3.12 required for Zephyr 4.x)
ARG UBUNTU_VERSION=24.04

# Zephyr SDK version
ARG ZEPHYR_SDK_VERSION=0.17.0

# Root password (change for production)
ARG PASSWORD="temppwd"

# Python virtual environment path
ARG VENV_PATH=/opt/zephyr-venv

###############################################################################
## BASE IMAGE ##
###############################################################################
FROM ubuntu:${UBUNTU_VERSION}

# Redeclare arguments after FROM
ARG PASSWORD
ARG ZEPHYR_SDK_VERSION
ARG VENV_PATH

# Set default shell
SHELL ["/bin/bash", "-c"]

# Set non-interactive frontend
ENV DEBIAN_FRONTEND=noninteractive

###############################################################################
# Install Zephyr dependencies (from official documentation)
###############################################################################
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Build essentials
    build-essential \
    ccache \
    file \
    gcc \
    gcc-multilib \
    g++-multilib \
    gperf \
    make \
    ninja-build \
    # Version control
    git \
    # Device tools
    device-tree-compiler \
    dfu-util \
    # Python
    python3 \
    python3-dev \
    python3-pip \
    python3-setuptools \
    python3-tk \
    python3-venv \
    python3-wheel \
    # Libraries
    libmagic1 \
    libsdl2-dev \
    libssl-dev \
    # Utilities
    ca-certificates \
    curl \
    dos2unix \
    gnupg \
    locales \
    lsb-release \
    mc \
    net-tools \
    openssh-server \
    sudo \
    tmux \
    tree \
    unzip \
    vim \
    wget \
    xz-utils \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

###############################################################################
# Install CMake 3.28+ (required for Zephyr main branch / v4.x)
# Ubuntu 22.04 has CMake 3.22 which is too old for latest Zephyr
###############################################################################
ARG CMAKE_VERSION=3.28.3
RUN cd /tmp && \
    wget -q https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-linux-x86_64.tar.gz && \
    tar -xzf cmake-${CMAKE_VERSION}-linux-x86_64.tar.gz && \
    cp -r cmake-${CMAKE_VERSION}-linux-x86_64/bin/* /usr/local/bin/ && \
    cp -r cmake-${CMAKE_VERSION}-linux-x86_64/share/* /usr/local/share/ && \
    rm -rf cmake-${CMAKE_VERSION}-linux-x86_64* && \
    cmake --version

###############################################################################
# Set root password and configure SSH
###############################################################################
RUN echo "root:${PASSWORD}" | chpasswd

# Set up sshd
RUN mkdir -p /var/run/sshd && chmod 0755 /var/run/sshd

# Allow root login via SSH
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

EXPOSE 22

###############################################################################
# Initialize system locale
###############################################################################
RUN sed -i '/^#.*en_US.UTF-8/s/^#//' /etc/locale.gen && \
    locale-gen en_US.UTF-8 && \
    update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

###############################################################################
# Configure Git to trust mounted directories (fixes dubious ownership errors)
###############################################################################
RUN git config --global --add safe.directory '*'

###############################################################################
# Create Python virtual environment and install west
###############################################################################
ENV VENV_PATH=${VENV_PATH}
ENV PATH="${VENV_PATH}/bin:${PATH}"

RUN python3 -m venv ${VENV_PATH} && \
    ${VENV_PATH}/bin/pip install --upgrade pip setuptools wheel && \
    ${VENV_PATH}/bin/pip install west && \
    # Pre-install common Zephyr Python dependencies
    ${VENV_PATH}/bin/pip install \
        jsonschema \
        pyyaml \
        pykwalify \
        canopen \
        packaging \
        progress \
        psutil \
        pyelftools \
        pylint \
        anytree \
        intelhex \
        esptool>=5.0.2

###############################################################################
# Set up workspace directories
###############################################################################
RUN mkdir -p /workspace/zephyrproject \
             /opt/zephyr-sdk

WORKDIR /workspace

###############################################################################
# Install Zephyr SDK
###############################################################################
ENV ZEPHYR_SDK_VERSION=${ZEPHYR_SDK_VERSION}
ENV ZEPHYR_SDK_INSTALL_DIR=/opt/zephyr-sdk

RUN cd /tmp && \
    wget -q https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64_minimal.tar.xz && \
    tar -xf zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64_minimal.tar.xz -C /opt/zephyr-sdk --strip-components=1 && \
    rm zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64_minimal.tar.xz && \
    cd /opt/zephyr-sdk && \
    ./setup.sh -h -c && \
    # Install common toolchains (ARM, RISC-V, x86, Xtensa)
    ./setup.sh -t arm-zephyr-eabi && \
    ./setup.sh -t riscv64-zephyr-elf && \
    ./setup.sh -t x86_64-zephyr-elf && \
    ./setup.sh -t xtensa-espressif_esp32_zephyr-elf && \
    ./setup.sh -t xtensa-espressif_esp32s3_zephyr-elf

###############################################################################
# Environment variables for Zephyr
###############################################################################
ENV ZEPHYR_TOOLCHAIN_VARIANT=zephyr
ENV ZEPHYR_SDK_INSTALL_DIR=/opt/zephyr-sdk

###############################################################################
# Initialize Zephyr workspace (optional - can be done at runtime)
# Uncomment if you want Zephyr pre-installed in the image
###############################################################################
# RUN cd /workspace && \
#     west init zephyrproject && \
#     cd zephyrproject && \
#     west update && \
#     west zephyr-export && \
#     ${VENV_PATH}/bin/pip install -r zephyr/scripts/requirements.txt

###############################################################################
# Helper scripts
###############################################################################
COPY scripts/entrypoint.sh /entrypoint.sh
COPY scripts/zephyr-setup.sh /usr/local/bin/zephyr-setup
RUN chmod +x /entrypoint.sh /usr/local/bin/zephyr-setup && \
    dos2unix /entrypoint.sh /usr/local/bin/zephyr-setup

###############################################################################
# Midnight Commander dark theme
###############################################################################
ENV MC_SKIN=dark

###############################################################################
# Labels
###############################################################################
LABEL maintainer="embedded-dev-containers"
LABEL description="Zephyr RTOS development environment with SDK and west"
LABEL version="1.0"
LABEL zephyr.sdk.version="${ZEPHYR_SDK_VERSION}"

###############################################################################
# Entrypoint
###############################################################################
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]
