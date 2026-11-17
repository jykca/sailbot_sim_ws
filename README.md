# sailbot_sim_ws
UBC Sailbot Simulator Water World + Boat Model

## Quick start 

Run ubuntu

```bash
git clone https://github.com/jykca/sailbot_sim_ws.git gazebo-boat-sim
cd gazebo-boat-sim
bash setup.sh          # once; installs Gazebo and builds the plugins (several minutes)
```

Open two new terminals, then:

```bash
bash run.sh            # terminal 1: starts the water world
bash spawn.sh          # terminal 2: drops the boat in
```
