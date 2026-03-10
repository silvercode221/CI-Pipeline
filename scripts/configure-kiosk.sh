#!/usr/bin/env bash
set -euo pipefail

# Configure ubuntu-frame and wpe-webkit-mir-kiosk only.
# Requires snapd and the snaps to be installed (via autoinstall or install-packages.sh + snap install).

echo "[configure-kiosk] Installing snaps: ubuntu-frame, wpe-webkit-mir-kiosk..."
snap install ubuntu-frame
snap install wpe-webkit-mir-kiosk

echo "[configure-kiosk] Configuring ubuntu-frame daemon mode..."
snap set ubuntu-frame daemon=true

echo "[configure-kiosk] Connecting wpe-webkit-mir-kiosk:wayland to ubuntu-frame:wayland..."
snap connect wpe-webkit-mir-kiosk:wayland ubuntu-frame:wayland || true

echo "[configure-kiosk] Enabling wpe-webkit-mir-kiosk daemon mode..."
snap set wpe-webkit-mir-kiosk daemon=true

echo "[configure-kiosk] Connecting wpe-webkit-mir-kiosk:system-observe..."
snap connect wpe-webkit-mir-kiosk:system-observe :system-observe || true

echo "[configure-kiosk] Setting kiosk URL..."
snap set wpe-webkit-mir-kiosk url="https://www.itsacheckmate.com"

echo "[configure-kiosk] Kiosk configuration completed. Services will start automatically."
