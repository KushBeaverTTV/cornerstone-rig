# Cornerstone Rig

![Cornerstone Rig](assets/banner.png)

A status bar panel for optional desktop hardware and services: a LAN mouse, a
streaming host, a voice wake word, audio, a storage mount, a cloud drive, and the
power profile. A row appears only when its device or service is found on this
machine, so a laptop with none of them sees a short panel.

## Screenshots

<img src="assets/screenshots/panel.png" alt="The Cornerstone Rig panel listing power profile, wake word, LAN Mouse, audio and mounts" width="330">

The panel on the author's desktop: power profile, wake word, LAN Mouse, audio and mounts.

Taken on the author's Omarchy desktop with real data.

## What it does

- **Bar icon**: a gear with a status dot when something it watches needs attention:
  a missing audio device, an unmounted storage mount, or an offline drive. The dot is
  also lit when Sunshine is live or LAN Mouse is paused.
- **Panel rows**, each with its state and one action:
  - Power profile (only where `powerprofilesctl` works): cycles the profile.
  - Jarvis Wake Word (only when the `cornerstone-jarvis` user service is installed and running or enabled): turns the wake word on or off.
  - LAN Mouse (only with a `lan-mouse` unit or command): starts or pauses it.
  - Sunshine Stream Host (only with a `sunshine` unit or command): starts or stops it.
  - Elgato Wave:3 audio (only when the device is seen on ALSA or USB, or a reset
    script is configured): resets the USB device. Needs a reset script, see Configure.
  - PipeWire Audio Graph: restarts PipeWire and WirePlumber.
  - Storage mount (only when the mount is configured or present): remounts it through
    a `cornerstone-storage` user service, if you have one.
  - OneDrive Mount (only when the `onedrive-mount` user service is installed): restarts it.
- **Clicks and keys**: left click opens the panel. Right click pauses or resumes LAN
  Mouse, or cycles the power profile on machines without LAN Mouse. In the panel, `j`
  and `k` move, Enter acts, and `l`, `s`, `p` run LAN Mouse, Sunshine and the power
  profile.

## Install

Needs an Omarchy shell with plugin support and `python3`.

```sh
omarchy plugin add https://github.com/KushBeaverTTV/cornerstone-rig.git --enable
```

## Configure

Two optional settings, read from the environment of the shell. Set them in your
Hyprland config with `env = NAME,value`, then restart the shell.

| Setting | Default | What it does |
|---|---|---|
| `CORNERSTONE_RIG_STORAGE` | `/mnt/storage` | The mount the storage row watches. The row shows only if this path is a mount point, a directory, or listed in `/etc/fstab`. |
| `CORNERSTONE_RIG_ELGATO_RESET` | empty | Path to a script that resets the Elgato Wave:3 USB device. It runs with `sudo` in a terminal. Empty means the reset button says it is not set up. |

Everything else is detected. Nothing needs to be listed.

## Troubleshooting

- **The USB reset says "not set up".** Set `CORNERSTONE_RIG_ELGATO_RESET` to your reset
  script and restart the shell.
- **The remount says "No cornerstone-storage user service was found".** This plugin
  does not ship that service. Remount the disk yourself, or write a user service with
  that name.
- **The panel is empty.** Run `python3 bin/rig-state.py` from the plugin folder. It
  prints a JSON snapshot. If it fails, the panel shows no rows.

## Tests

```sh
node tests/run.js
```

The tests use fixed state values. They do not touch the system.

## Where this came from

Part of the Cornerstone set of Omarchy shell plugins by Kush Beaver Productionz. The
probe reads ALSA and USB device names, user systemd units and `powerprofilesctl`.

## Not finished

- The Jarvis row is tied to a user service called `cornerstone-jarvis`. It is not
  generic yet.
- The Elgato reset needs a script from you. This plugin does not provide one.
- Not run on a laptop with Sunshine, LAN Mouse or OneDrive present (see the PR).

## Licence

MIT. See [LICENSE](LICENSE).
