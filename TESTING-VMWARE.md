# Testing the Golden Image in VMware – Graphical Display (Kiosk)

**How it works:** The installer installs `ubuntu-frame` and `wpe-webkit-mir-kiosk` via the autoinstall `snaps:` key. On **first boot**, cloud-init runs `user-data.runcmd` to configure them (daemon=true, connect, URL). After ~1–2 minutes the kiosk should start.

After install you may see only a text login (tty1). Use these steps to get the graphical kiosk (Checkmate website) to show.

## 1. VMware settings

- **Display:** VM → Settings → Display. Ensure the VM has a display adapter (default). Optionally enable **Accelerate 3D graphics**.
- **View:** Use the **main VM window** (the one that looks like a monitor). Do **not** use a “Serial port” or “Console” view that only shows text.
- **Boot order:** After the first install reboot, set the hard disk as the first boot device (or disconnect the ISO) so the VM boots from the installed system.

## 2. After logging in on tty1

Check whether the kiosk services are running:

```bash
sudo systemctl status snap.ubuntu-frame.daemon.service
sudo systemctl status snap.wpe-webkit-mir-kiosk.daemon.service
snap list | grep -E 'ubuntu-frame|wpe-webkit'
```

- If they are **active**: the kiosk is running. Switch to the **graphical virtual terminal**:
  - Try **Ctrl+Alt+F2** or **Ctrl+Alt+F7** (in VMware you may need **Ctrl+Alt+Shift+F2** or **Alt+F2**). One of these should show the full-screen kiosk (Checkmate website).
- If they are **inactive** or **not found**: the kiosk did not install or start. Run the configuration script manually:
  ```bash
  sudo /usr/local/sbin/configure-kiosk.sh
  sudo reboot
  ```
  Then log in again and repeat the steps above.

## 3. Rebuild ISO for better VMware graphics (optional)

The autoinstall now includes **open-vm-tools** and **open-vm-tools-desktop** so the VM has proper display and resolution in VMware. Rebuild and reinstall to use them:

```bash
./build-iso.sh
```

Then create a new VM with the new ISO and install again. After reboot, use the main VM window and, if needed, switch VTs as in step 2.
