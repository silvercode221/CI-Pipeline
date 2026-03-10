# Ubuntu Server 24.04.3 Golden Image ISO (Checkmate Kiosk)

Autoinstall-based golden image that installs Ubuntu Server 24.04.3 and configures an **ubuntu-frame** + **wpe-webkit-mir-kiosk** kiosk loading [Checkmate](https://www.itsacheckmate.com/) for digital menu board media players.

## Base ISO and build

- **Base ISO:** [Ubuntu Server 24.04.3 LTS live](https://releases.ubuntu.com/24.04.3/ubuntu-24.04.3-live-server-amd64.iso)
- **Build:** `build-iso.sh` downloads the base ISO from that URL when not present locally (e.g. in GitHub Actions), then overlays autoinstall data and scripts to produce a customized bootable ISO.

## Scripts (on the ISO under `/scripts/`)

| Script | Purpose |
|--------|---------|
| **install-packages.sh** | Installs required packages/libraries: `snapd`, `open-vm-tools`, `open-vm-tools-desktop`, `vim`, `curl`. Run first if configuring manually. |
| **configure-kiosk.sh** | Installs and configures **ubuntu-frame** and **wpe-webkit-mir-kiosk** only (snap install, daemon=true, connect, URL). Requires snapd (and optionally the snaps) already present. |

For automated installs, the image uses the autoinstall **snaps:** key and **user-data runcmd** (first boot); these scripts are on the ISO for manual or recovery use.

## Build locally

```bash
./build-iso.sh
```

Output: `out/golden-image-iso.iso` (default). You can pass a custom name: `./build-iso.sh product_2026.03.09.001+g1a2b3c4.iso`.

Optional: place `ubuntu-24.04.3-live-server-amd64.iso` in the repo root to avoid re-downloading.

## Get the ISO from GitHub Actions

The workflow runs on **push** and **pull_request** to **main** and **staging**, and on **workflow_dispatch**.

1. Push to `main` or `staging` (or run manually: **Actions → Build Ubuntu Checkmate Kiosk ISO → Run workflow**).
2. Open the completed run → **Artifacts**.
3. Download the **golden-image-iso** artifact. The file inside has the versioned name (see below).

**Output ISO naming (main and staging):**

| Branch   | Example output filename                    |
|----------|--------------------------------------------|
| **main** | `product_2026.03.09.001+g1a2b3c4.iso`     |
| **staging** | `staging_2026.03.09.001+g1a2b3c4.iso`  |

Version identifier components:

- **Build date (UTC)** – `YYYY.MM.DD` (e.g. 2026.03.09)
- **CI build number for that day** – Padded to 3 digits (e.g. 001)
- **Short Git commit SHA** – 7-character commit hash with `g` prefix (e.g. g1a2b3c4)

**Where is the ISO stored?**  
The workflow runs on a GitHub-hosted runner (`ubuntu-24.04`). The build writes the versioned ISO to `out/<name>.iso`. The **Upload ISO artifact** step attaches it to the run as the **golden-image-iso** artifact. Download from the run’s **Artifacts** section; retention is set in the repo (e.g. 90 days). The ISO is not stored in the repo itself.

## Test with QEMU

See [TESTING-VMWARE.md](TESTING-VMWARE.md) for VMware; for QEMU:

```bash
# Create disk and install from ISO
qemu-img create -f qcow2 checkmate-kiosk.qcow2 40G
qemu-system-x86_64 -m 4096 -smp 2 -cdrom out/golden-image-iso.iso \
  -drive file=checkmate-kiosk.qcow2,if=virtio -boot d -vga virtio -display sdl -serial mon:stdio

# After install and reboot, boot from disk (no -cdrom)
qemu-system-x86_64 -m 4096 -smp 2 -drive file=checkmate-kiosk.qcow2,if=virtio \
  -boot c -vga virtio -display sdl -serial mon:stdio
```

Use **Ctrl+Alt+F2** or **Ctrl+Alt+F7** to switch to the graphical VT and see the kiosk.
