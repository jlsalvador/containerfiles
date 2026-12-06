# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Slim default image: only small, frequently used tools.
# Package payload: about 76 MB compressed (about 337 MB installed).
# ---------------------------------------------------------------------------
FROM debian:trixie-slim AS base

ENV DEBIAN_FRONTEND=noninteractive \
	OPENCODE_UPDATE=1 \
	PATH="/home/opencode/.opencode/bin:/home/opencode/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

RUN apt-get update && apt-get install -y --no-install-recommends \
	procps ca-certificates curl git git-lfs openssh-client ripgrep jq \
	sudo tzdata unzip gnupg2 python3 make \
	file xxd time sqlite3 rsync zip xz-utils squashfs-tools \
	ninja-build pkg-config cmake \
	&& rm -rf /var/lib/apt/lists/*

RUN groupmod -g 985 users \
	&& useradd -m -s /bin/bash -g users opencode \
	&& echo "opencode ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/opencode \
	&& chmod 0440 /etc/sudoers.d/opencode

USER opencode

COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

WORKDIR /workspace
EXPOSE 4096
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# ---------------------------------------------------------------------------
# Optional build/test image.
# Build with: docker build --target dev .
# Adds about 216 MB compressed (about 960 MB installed).
# ---------------------------------------------------------------------------
FROM base AS dev

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
	build-essential scons \
	xvfb xauth xfonts-base \
	libgl1 libegl1 libglu1-mesa libgl1-mesa-dri mesa-vulkan-drivers libvulkan1 \
	libgomp1 libfontconfig1 libx11-6 libxi6 libxrandr2 libxinerama1 libxcursor1 \
	libxkbcommon0 libwayland-cursor0 libusb-1.0-0 \
	libvulkan-dev libcairo2-dev libglib2.0-dev libharfbuzz-dev libjson-c-dev \
	libpango1.0-dev libpipewire-0.3-dev libsdl2-dev libwayland-dev libwayland-bin \
	libx11-dev libxcb1-dev libxkbcommon-dev libxext-dev libxi-dev zlib1g-dev \
	libsystemd-dev \
	gdb binutils elfutils clang-format \
	python3-numpy python3-pil librsvg2-bin \
	&& rm -rf /var/lib/apt/lists/*

USER opencode

# ---------------------------------------------------------------------------
# Default target: keep the slim image as the default build result.
# ---------------------------------------------------------------------------
FROM base AS default
