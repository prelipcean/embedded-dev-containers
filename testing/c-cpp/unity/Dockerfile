FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        git \
        python3 \
        python3-pip \
        ca-certificates \
        make \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt

RUN git clone https://github.com/ThrowTheSwitch/Unity.git unity && \
    cd unity && \
    git submodule update --init --recursive

ENV UNITY_ROOT=/opt/unity

WORKDIR /work

CMD ["/bin/bash"]
