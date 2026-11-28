#!/usr/bin/env bash
# Drop a boat into the running world (start ./run.sh in another terminal first).
#
#   ./spawn.sh                      polaris at its default height
#   ./spawn.sh -0.19                polaris at height z = -0.19 m
#   MODEL=otherboat ./spawn.sh 0.5  another model from models/
#
# Height rule: spawn at  0.3 - z_w  where z_w is the waterline height in the model's link frame.
# The boat then falls about 0.3 m and settles.

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/env.sh"

MODEL="${MODEL:-polarisURDF}"
IN="$HERE/models/$MODEL/model.sdf.in"
OUT="$HERE/models/$MODEL/model.sdf"
WORLD_FILE="$HERE/gazebo_maritime/worlds/my_water.sdf"
[ -f "$IN" ] || { echo "No such model template: $IN" >&2; exit 1; }

# The service name contains the world's name, so read it from the world file (renaming the world is fine).
WORLD="$(grep -m1 -o -E "<world name=[\"'][^\"']+" "$WORLD_FILE" | sed -E "s/<world name=[\"']//")"
[ -n "$WORLD" ] || { echo "Could not read the world name from $WORLD_FILE" >&2; exit 1; }

if [ -n "${1:-}" ]; then
  Z="$1"
elif [ "$MODEL" = "polarisURDF" ]; then
  Z=-0.19
else
  echo "Usage: MODEL=$MODEL $0 Z" >&2
  exit 1
fi

# model.sdf.in holds @REPO@ placeholders; fill in this machine's repo path.
sed "s|@REPO@|$HERE|g" "$IN" > "$OUT"

gz service -s /world/$WORLD/create \
  --reqtype gz.msgs.EntityFactory --reptype gz.msgs.Boolean --timeout 5000 \
  --req "sdf_filename: \"$OUT\", name: \"$MODEL\", pose: {position: {x: -532, y: 162, z: $Z}}"
