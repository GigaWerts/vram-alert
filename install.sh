#!/usr/bin/env bash
# Install the VRAM Alert script, user service and default config file.
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

install -d "$HOME/.local/bin" "$HOME/.config/systemd/user" "$HOME/.config"
install -m 0755 "$repo_dir/vram-alert" "$HOME/.local/bin/vram-alert"
install -m 0644 "$repo_dir/vram-alert.service" "$HOME/.config/systemd/user/vram-alert.service"
if [ ! -f "$HOME/.config/vram-alert.env" ]; then
    install -m 0644 "$repo_dir/vram-alert.env.example" "$HOME/.config/vram-alert.env"
fi

systemctl --user daemon-reload
systemctl --user enable --now vram-alert.service
systemctl --user --no-pager --lines=5 status vram-alert.service || true
