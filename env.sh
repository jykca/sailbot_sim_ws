# Source this file (do not run it). It points Gazebo at the plugins and models in this repo.

GZ_WATER_REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export GZ_WATER_REPO

_gz_water_add() {
  local var="$1" dir="$2" cur="${!1:-}"
  case ":$cur:" in
    *":$dir:"*) ;;                                  # already there
    *) export "$var=${cur:+$cur:}$dir" ;;
  esac
}
_gz_water_add GZ_SIM_RESOURCE_PATH "$GZ_WATER_REPO/install/share/gazebo_maritime/models"
_gz_water_add GZ_SIM_RESOURCE_PATH "$GZ_WATER_REPO/models"
_gz_water_add GZ_SIM_SYSTEM_PLUGIN_PATH "$GZ_WATER_REPO/install/lib"
_gz_water_add LD_LIBRARY_PATH "$GZ_WATER_REPO/install/lib"
unset -f _gz_water_add
