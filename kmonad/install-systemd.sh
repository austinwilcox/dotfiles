#!/usr/bin/env bash
# Install kmonad as a systemd system service. Run with sudo.
#
# Copies (not symlinks) the binary, layout and unit into root-owned locations,
# so a process running as your user cannot replace what the root service runs.
# Re-run after editing the layout or unit in the repo.
#
# The kmonad binary is not tracked in git. Put a static build at
# kmonad/kmonad (https://github.com/kmonad/kmonad/releases) or pass a path:
#   sudo ./install-systemd.sh [/path/to/kmonad]
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_SRC="${1:-$DOTFILES_DIR/kmonad}"
KBD_SRC="$DOTFILES_DIR/kmonad-layouts/colemak-dh-extend-ansi-homerow.kbd"
UNIT_SRC="$DOTFILES_DIR/kmonad.service"

BIN_DST=/usr/local/bin/kmonad
KBD_DST=/etc/kmonad/colemak-dh-extend-ansi-homerow.kbd
UNIT_DST=/etc/systemd/system/kmonad.service
CRONTAB=/etc/crontab

if [[ $EUID -ne 0 ]]; then
  echo "error: must run as root (sudo $0)" >&2
  exit 1
fi

for f in "$BIN_SRC" "$KBD_SRC" "$UNIT_SRC"; do
  [[ -f "$f" ]] || { echo "error: $f not found" >&2; exit 1; }
done

# Drop any old symlinked unit before writing a real file in its place.
[[ -L "$UNIT_DST" ]] && rm -f "$UNIT_DST"

install -o root -g root -m 0755 "$BIN_SRC" "$BIN_DST"
install -o root -g root -m 0755 -d /etc/kmonad
install -o root -g root -m 0644 "$KBD_SRC" "$KBD_DST"
install -o root -g root -m 0644 "$UNIT_SRC" "$UNIT_DST"
echo "installed $BIN_DST, $KBD_DST, $UNIT_DST"

# Drop the old @reboot line so kmonad is not started twice.
if grep -q '^@reboot root .*kmonad' "$CRONTAB"; then
  cp -a "$CRONTAB" "$CRONTAB.bak.$(date +%Y%m%d%H%M%S)"
  sed -i '/^@reboot root .*kmonad/d' "$CRONTAB"
  echo "removed @reboot kmonad line from $CRONTAB (backup saved)"
fi

systemctl daemon-reload
systemctl enable kmonad.service
systemctl restart kmonad.service
systemctl --no-pager status kmonad.service || true
