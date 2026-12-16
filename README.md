# VRAM Alert

Background user service for Linux that watches NVIDIA GPU memory usage and shows
a desktop notification (plus an optional sound) when VRAM gets close to full.
It is meant to prevent freezes caused by VRAM exhaustion during games and
screen recording, especially on 4 GB GPUs.

## How it works

- Polls `nvidia-smi` every 2 seconds (configurable).
- Sends a **warning** notification at 85% usage.
- Sends a **critical** notification at 94% usage.
- Repeats the active alert every 60 seconds while usage stays high.
- Resets the alert state only after usage drops to 80% or less (hysteresis).
- Sends a short recovery notification when usage returns to normal.
- Reuses a **single notification bubble**: warning, critical and repeat alerts
  replace the existing notification instead of stacking new ones.
- On recovery, the alert is replaced by a transient notice that closes
  automatically after about 6 seconds.
- Stores the last notification ID in
  `~/.local/state/vram-alert/notification-id`; stale notifications left by a
  previous run are closed on startup.
- Logs state changes to the systemd user journal.

Notifications use `notify-send` with `--print-id` and `--replace-id`, and are
closed through `gdbus`; alerts also play a freedesktop sound through
`canberra-gtk-play` (falling back to `pw-play`).

## Requirements

- NVIDIA proprietary driver with `nvidia-smi` available in `PATH`
- `notify-send` (libnotify)
- `canberra-gtk-play` or `pw-play` for alert sounds (optional)
- systemd user session

## Installation

```bash
cd ~/vram-alert
./install.sh
```

The installer copies `vram-alert` to `~/.local/bin`, installs the user unit
`~/.config/systemd/user/vram-alert.service`, creates
`~/.config/vram-alert.env` if it does not exist, enables the service and starts
it immediately.

## Configuration

Edit `~/.config/vram-alert.env` and restart the service:

```bash
systemctl --user restart vram-alert.service
```

| Variable | Default | Description |
| --- | --- | --- |
| `VRAM_WARN_PCT` | `85` | Warning threshold in percent |
| `VRAM_CRIT_PCT` | `94` | Critical threshold in percent |
| `VRAM_RESET_PCT` | `80` | Usage must fall to this value to re-arm alerts |
| `VRAM_INTERVAL` | `2` | Polling interval in seconds |
| `VRAM_REPEAT` | `60` | Repeat interval for active alerts in seconds (`0` disables) |
| `VRAM_GPU` | `0` | GPU index accepted by `nvidia-smi --id` |
| `VRAM_SOUND` | `1` | Play alert sounds (`1` on, `0` off) |
| `VRAM_RECOVERY` | `1` | Show recovery notification (`1` on, `0` off) |

## Usage and testing

```bash
vram-alert --status   # print current VRAM usage
vram-alert --test     # send a test notification and sound
systemctl --user status vram-alert.service
journalctl --user -u vram-alert.service -f
```

Example status output:

```text
NVIDIA GeForce GTX 1650: 1771 / 4096 MiB (43.2%)
```

To stop or remove the service:

```bash
systemctl --user disable --now vram-alert.service
rm -f ~/.local/bin/vram-alert ~/.config/systemd/user/vram-alert.service \
      ~/.config/vram-alert.env
systemctl --user daemon-reload
```

## Repository files

- `vram-alert` — monitor script (Python 3, standard library only)
- `vram-alert.service` — systemd user unit
- `vram-alert.env.example` — default configuration template
- `install.sh` — installs and enables the service

## Credits

- `nvidia-smi`, provided by the NVIDIA driver, for GPU memory readings.
- `notify-send` (libnotify / freedesktop.org Desktop Notifications) for alerts.
- `canberra-gtk-play` (libcanberra) and `pw-play` (PipeWire) for alert sounds.
- systemd user services for background supervision.

## Usage notice

Personal, non-commercial project. It is not intended for sale, resale or
commercial distribution.

## AI usage

Part of this project was created, reviewed or documented with the help of AI
tools, including **OpenCode**.
