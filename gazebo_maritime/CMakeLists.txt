cmake_minimum_required(VERSION 3.10.2 FATAL_ERROR)

project(gazebo_maritime)

find_package(gz-sim REQUIRED)
set(GZ_SIM_VER "")
find_package(gz-common REQUIRED COMPONENTS graphics)
set(GZ_COMMON_VER "")
find_package(gz-math REQUIRED)
set(GZ_MATH_VER "")
find_package(gz-msgs REQUIRED)
set(GZ_MSGS_VER "")
find_package(gz-transport REQUIRED)
set(GZ_TRANSPORT_VER "")
find_package(gz-plugin REQUIRED COMPONENTS loader register)
set(GZ_PLUGIN_VER "")
find_package(gz-rendering REQUIRED)
set(GZ_RENDERING_VER "")
find_package(gz-sensors REQUIRED)
set(GZ_SENSORS_VER "")
find_package(gz-utils REQUIRED)
set(GZ_UTILS_VER "")
find_package(sdformat REQUIRED)
find_package(Eigen3 REQUIRED)

# Waves
add_library(Waves SHARED
  src/Wavefield.cc
)
target_link_libraries(Waves PUBLIC
  Eigen3::Eigen
  gz-common${GZ_COMMON_VER}::gz-common${GZ_COMMON_VER}
  gz-math${GZ_MATH_VER}
  gz-msgs${GZ_MSGS_VER}::gz-msgs${GZ_MSGS_VER}
  gz-sim${GZ_SIM_VER}::core
)
install(
  TARGETS Waves
  DESTINATION lib)

# Other plugins
list(APPEND MARITIME_GZ_PLUGINS
  PublisherPlugin
  Surface
  WaveVisual
)

foreach(PLUGIN ${MARITIME_GZ_PLUGINS})
  add_library(${PLUGIN} SHARED src/${PLUGIN}.cc)
  target_link_libraries(${PLUGIN} PUBLIC
    Eigen3::Eigen
    gz-plugin${GZ_PLUGIN_VER}::gz-plugin${GZ_PLUGIN_VER}
    gz-rendering${GZ_RENDERING_VER}::gz-rendering${GZ_RENDERING_VER}
    gz-sensors${GZ_SENSORS_VER}::gz-sensors${GZ_SENSORS_VER}
    gz-sim${GZ_SIM_VER}::core
    gz-transport${GZ_TRANSPORT_VER}::gz-transport${GZ_TRANSPORT_VER}
    gz-utils${GZ_UTILS_VER}::gz-utils${GZ_UTILS_VER}
    Waves
  )
endforeach()

install(
  TARGETS ${MARITIME_GZ_PLUGINS}
  DESTINATION lib)

#============================================================================
# Resources
install(DIRECTORY
  models
  worlds
  DESTINATION share/${PROJECT_NAME})
