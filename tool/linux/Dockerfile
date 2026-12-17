# What the Linux app is built in: an older system on purpose, so that what it builds runs on it and on every newer one.
FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git unzip xz-utils zstd file clang cmake ninja-build pkg-config libstdc++-12-dev \
      libgtk-3-dev liblzma-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev \
    && rm -rf /var/lib/apt/lists/*
RUN git config --system --add safe.directory '*'
