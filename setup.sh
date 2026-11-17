#!/usr/bin/env bash
# One-time setup on a fresh Ubuntu (or Ubuntu under WSL2).
# Installs Gazebo Jetty, builds the wave/buoyancy plugins, and wires up your shell.

set -eo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "== 1/5  Base tools"
sudo apt-get update
sudo apt-get install -y curl lsb-release gnupg wget unzip build-essential cmake libeigen3-dev

echo "== 2/5  Gazebo Jetty"
if ! command -v gz >/dev/null 2>&1; then
  sudo curl -fsSL https://packages.osrfoundation.org/gazebo.gpg --output /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] https://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null
  sudo apt-get update
  sudo apt-get install -y gz-jetty
else
  echo "gz is already installed: $(gz sim --versions 2>/dev/null || true)"
fi
sudo apt-get install -y libgz-sim10-dev     # the plugins are compiled against this

echo "== 3/5  Build the plugins (takes a few minutes)"
rm -rf "$HERE/build" "$HERE/install"
cmake -S "$HERE/gazebo_maritime" -B "$HERE/build" -DCMAKE_INSTALL_PREFIX="$HERE/install"
cmake --build "$HERE/build" -j"$(nproc)"
cmake --install "$HERE/build"

echo "== 4/5  Shell environment"
LINE="source \"$HERE/env.sh\""
if ! grep -qxF "$LINE" "$HOME/.bashrc"; then
  { echo ""; echo "# gazebo-boat-sim"; echo "$LINE"; } >> "$HOME/.bashrc"
fi
source "$HERE/env.sh"

echo "== 5/5  Generate the boat model"
for t in "$HERE"/models/*/model.sdf.in; do
  [ -f "$t" ] || continue
  sed "s|@REPO@|$HERE|g" "$t" > "${t%.in}"
  echo "   generated ${t%.in}"
done

echo
echo "Checking the build:"
ls "$HERE"/install/lib/lib*.so
echo
echo "Done. Open a NEW terminal, then:"
echo "   ./run.sh      (terminal 1: starts the water world)"
echo "   ./spawn.sh    (terminal 2: drops the boat in)"
