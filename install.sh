#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

echo "==> Checking ocean-sound-theme..."
if ! pacman -Q ocean-sound-theme >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm ocean-sound-theme
fi

echo "==> Configuring & building Caelestia plugin..."
if [ ! -f build/build.ninja ]; then
    cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DINSTALL_QSCONFDIR="$HOME/.config/quickshell/caelestia"
fi
cmake --build build -j"$(nproc)"

echo "==> Installing plugin & shell..."
sudo cmake --install build

echo "==> Syncing GTK3/GTK4 sound theme (ocean)..."
python3 - <<'PY'
import pathlib

for ver in ("gtk-3.0", "gtk-4.0"):
    p = pathlib.Path.home() / ".config" / ver / "settings.ini"
    p.parent.mkdir(parents=True, exist_ok=True)
    lines = p.read_text().splitlines() if p.exists() else ["[Settings]"]
    if not any(l.strip() == "[Settings]" for l in lines):
        lines.insert(0, "[Settings]")
    updates = {
        "gtk-sound-theme-name": "ocean",
        "gtk-enable-event-sounds": "1",
    }
    found = set()
    new_lines = []
    for l in lines:
        key = l.split("=", 1)[0].strip() if "=" in l else ""
        if key in updates:
            new_lines.append(f"{key}={updates[key]}")
            found.add(key)
        else:
            new_lines.append(l)
    for k, v in updates.items():
        if k not in found:
            new_lines.append(f"{k}={v}")
    p.write_text("\n".join(new_lines) + "\n")
PY

echo "==> Restarting caelestia-shell..."
qs -c caelestia kill >/dev/null 2>&1 || true
for _ in 1 2 3 4 5 6; do
    pgrep -f 'qs -c caelestia' >/dev/null || break
    sleep 0.3
done
qs -c caelestia -n -d
echo "==> Done!"
