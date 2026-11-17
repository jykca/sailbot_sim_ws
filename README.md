# sailbot_sim_ws
UBC Sailbot Simulator Water World + Boat Model

## Quick start 

Run ubuntu

```bash
git clone <this-repo-url> gazebo-boat-sim
cd gazebo-boat-sim
./setup.sh          # once; installs Gazebo and builds the plugins (several minutes)
```

Open two new terminals, then:

```bash
./run.sh            # terminal 1: starts the water world
./spawn.sh          # terminal 2: drops the boat in
```
