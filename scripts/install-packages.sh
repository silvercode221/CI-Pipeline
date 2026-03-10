#!/usr/bin/env bash
set -euo pipefail

# Install necessary packages and libraries for the golden image.
# Run this first; then run configure-kiosk.sh for ubuntu-frame and kiosk.

echo "[install-packages] Updating package lists..."
apt-get update -y

echo "[install-packages] Installing snapd, open-vm-tools, and utilities..."
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  snapd \
  open-vm-tools \
  open-vm-tools-desktop \
  vim \
  curl

echo "[install-packages] Done. Run configure-kiosk.sh to set up ubuntu-frame and the kiosk."
