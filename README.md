# Dell Inspiron 13z 5323 — Alps Touchpad (`ACPI\DLL055B`) Linux Driver Config

Standalone cross-distro Linux configuration restoring native Windows-grade glide, light tap-to-click, two-finger scrolling, and palm rejection for the **Dell Inspiron 13z 5323** Alps PS/2 GlidePoint (`ALPS_PROTO_V5` Dolphin, `79×42 mm`).

## Confirmed Hardware Profile
- **Target:** Dell Inspiron 13z 5323 (`Dell Inc.` / `Inspiron 5323`, Baseboard `0J4MPR A00`, BIOS `A18`)
- **Hardware ID / Bus:** `ACPI\DLL055B` (`\_SB.PCI0.LPCB.PS2M`, PS/2 `i8042`)
- **Linux Protocol (`psmouse`):** `AlpsPS/2 ALPS GlidePoint`, `Version=0500` (`ALPS_PROTO_V5` Dolphin, `PROP=9` semi-MT)
- **Active Area (from `Apfiltr.inf`):** `79 mm × 42 mm` (`1120 × 544`)

## Install & Rollback

```bash
sudo bash install.sh      # Install DMI-scoped libinput quirks, Xorg fallback & DE defaults
sudo bash uninstall.sh    # Exact manifest-driven rollback (restores original files & gsettings)
```

- **Physically validated:** Ubuntu 26.04.1 LTS (Kernel `7.0.0-56-generic`, Secure Boot enabled) — reported on par with Windows.
- **Cross-distro ready:** Supports `sudo`/`doas`/`pkexec`, SELinux `restorecon`, GNOME/Cinnamon/MATE defaults, and global `libinput` quirks on Fedora, Arch, Debian, Ubuntu, openSUSE, KDE Plasma, XFCE, Sway, and Hyprland.

## Diagnostic Probe
```bash
sudo bash scripts/probe-alps.sh
```
