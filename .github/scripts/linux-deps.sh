#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y \
  libgl1-mesa-dev \
  libglu1-mesa-dev \
  g++-multilib \
  gcc-multilib \
  libasound2-dev \
  libx11-dev \
  libxext-dev \
  libxi-dev \
  libxrandr-dev \
  libxinerama-dev \
  libpulse-dev
