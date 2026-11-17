#!/usr/bin/env bash
# Start the water world.   Usage: ./run.sh [extra gz sim arguments]
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/env.sh"
if [ ! -f "$HERE/install/lib/libSurface.so" ]; then
  echo "The wave plugins are not built yet. Run ./setup.sh first." >&2
  exit 1
fi
exec gz sim -r "$HERE/gazebo_maritime/worlds/my_water.sdf" "$@"
