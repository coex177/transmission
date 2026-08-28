#!/usr/bin/env bash
# Build the customised transmission-gtk from the current checkout and
# install it to /usr/local (outside every RPM-owned path, so
# `dnf update transmission-gtk` cannot clobber it).
#
#   ./rebuild-and-install.sh

set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

echo ">> configuring"
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DENABLE_GTK=ON -DENABLE_QT=OFF -DENABLE_DAEMON=ON -DENABLE_CLI=ON \
    -DENABLE_TESTS=OFF -DENABLE_WEB=OFF -DREBUILD_WEB=OFF >/dev/null

echo ">> building"
cmake --build build --target transmission-gtk -j"$(nproc)"

echo ">> installing to /usr/local/bin (stripped)"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
cp build/gtk/transmission-gtk "$tmp"
strip "$tmp"
sudo install -Dm755 "$tmp" /usr/local/bin/transmission-gtk

echo ">> refreshing the desktop override"
mkdir -p ~/.local/share/applications
sed -e 's|^Exec=transmission-gtk|Exec=/usr/local/bin/transmission-gtk|' \
    -e 's|^TryExec=transmission-gtk|TryExec=/usr/local/bin/transmission-gtk|' \
    /usr/share/applications/transmission-gtk.desktop \
    > ~/.local/share/applications/transmission-gtk.desktop
update-desktop-database ~/.local/share/applications

echo ">> done: $(/usr/local/bin/transmission-gtk --version)"
