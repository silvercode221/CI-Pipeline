#!/usr/bin/env bash
set -euo pipefail

# Build a customized autoinstall ISO for Ubuntu Server 24.04.3 that
# configures an ubuntu-frame + wpe-webkit-mir-kiosk kiosk loading
# https://www.itsacheckmate.com on first boot.
#
# Base ISO is downloaded from ISO_URL when not present locally (e.g. in GitHub Actions).
# We overlay: NoCloud user-data/meta-data, scripts (install-packages.sh, configure-kiosk.sh),
# and a patched grub.cfg. Boot structure is preserved via xorriso -boot_image any replay.

ISO_URL="https://releases.ubuntu.com/24.04.3/ubuntu-24.04.3-live-server-amd64.iso"
ISO_NAME="ubuntu-24.04.3-live-server-amd64.iso"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="${REPO_ROOT}/work"
DOWNLOAD_DIR="${WORK_DIR}/downloads"
GRUB_WORK="${WORK_DIR}/grub"
OUTPUT_DIR="${REPO_ROOT}/out"
# Optional first argument overrides output ISO name (e.g. for CI: product_2026.03.09.001+g1a2b3c4.iso)
OUTPUT_ISO_NAME="${1:-golden-image-iso.iso}"
OUTPUT_ISO="${OUTPUT_DIR}/${OUTPUT_ISO_NAME}"

# Version string to embed into the installed system.
# CI sets GOLDEN_VERSION explicitly; locally we derive it from the ISO filename (strip .iso).
GOLDEN_VERSION="${GOLDEN_VERSION:-${OUTPUT_ISO_NAME%.iso}}"

mkdir -p "${DOWNLOAD_DIR}" "${GRUB_WORK}" "${OUTPUT_DIR}"

echo "[build-iso] Using golden image version: ${GOLDEN_VERSION}"
echo "[build-iso] Resolving base ISO (use local if present, else download from URL)..."

LOCAL_ISO="${REPO_ROOT}/${ISO_NAME}"
BASE_ISO_PATH=""

if [ -f "${LOCAL_ISO}" ]; then
  echo "[build-iso] Using local ISO: ${LOCAL_ISO}"
  BASE_ISO_PATH="${LOCAL_ISO}"
elif [ -f "${DOWNLOAD_DIR}/${ISO_NAME}" ]; then
  echo "[build-iso] Using cached ISO: ${DOWNLOAD_DIR}/${ISO_NAME}"
  BASE_ISO_PATH="${DOWNLOAD_DIR}/${ISO_NAME}"
else
  echo "[build-iso] Downloading base ISO from ${ISO_URL}..."
  mkdir -p "${DOWNLOAD_DIR}"
  curl -fL "${ISO_URL}" -o "${DOWNLOAD_DIR}/${ISO_NAME}"
  BASE_ISO_PATH="${DOWNLOAD_DIR}/${ISO_NAME}"
fi

if ! command -v xorriso >/dev/null 2>&1; then
  echo "[build-iso] ERROR: xorriso is not installed. Please install it (e.g., sudo apt install xorriso) and re-run." >&2
  exit 1
fi

echo "[build-iso] Extracting original grub.cfg from ISO..."
ORIG_GRUB_CFG="${GRUB_WORK}/grub.cfg"
rm -f "${ORIG_GRUB_CFG}"
xorriso -osirrox on -indev "${BASE_ISO_PATH}" -extract /boot/grub/grub.cfg "${ORIG_GRUB_CFG}"

echo "[build-iso] Patching grub.cfg to add autoinstall parameters..."
if grep -q "autoinstall" "${ORIG_GRUB_CFG}"; then
  echo "[build-iso] grub.cfg already contains autoinstall parameters, skipping patch."
else
  sed -i \
    's|\(linux.*\) ---|\1 autoinstall ds=nocloud\\;s=/cdrom/nocloud/ ---|' \
    "${ORIG_GRUB_CFG}"
fi

echo "[build-iso] Rebuilding ISO with overlaid files (NoCloud + scripts + grub.cfg, with version token)..."

# Patch user-data with the actual version string so cloud-init writes it to /etc/golden-image-version
USER_DATA_SRC="${REPO_ROOT}/autoinstall/user-data"
USER_DATA_PATCHED="${WORK_DIR}/user-data-patched"
mkdir -p "${WORK_DIR}"
sed "s/__GOLDEN_IMAGE_VERSION__/${GOLDEN_VERSION}/g" "${USER_DATA_SRC}" > "${USER_DATA_PATCHED}"

xorriso \
  -indev "${BASE_ISO_PATH}" \
  -outdev "${OUTPUT_ISO}" \
  -volid "UBUNTU_24_04_3_AUTOINSTALL" \
  -map "${ORIG_GRUB_CFG}" /boot/grub/grub.cfg \
  -map "${USER_DATA_PATCHED}" /nocloud/user-data \
  -map "${REPO_ROOT}/autoinstall/meta-data" /nocloud/meta-data \
  -map "${REPO_ROOT}/scripts/install-packages.sh" /scripts/install-packages.sh \
  -map "${REPO_ROOT}/scripts/configure-kiosk.sh" /scripts/configure-kiosk.sh \
  -boot_image any replay

echo "[build-iso] Done. Output ISO: ${OUTPUT_ISO}"

