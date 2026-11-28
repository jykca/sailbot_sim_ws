# sailbot_sim_ws
UBC Sailbot Simulator Water World + Boat Model

## Quick start 

Run ubuntu

```bash
git clone <this-repo-url> gazebo-boat-sim
cd gazebo-boat-sim
bash setup.sh          # once; installs Gazebo and builds the plugins (several minutes)
```

Open two new terminals, then:

```bash
cd gazebo-boat-sim
bash run.sh            # terminal 1: starts the water world
bash spawn.sh          # terminal 2: drops the boat in
```

This may take 2 minutes to load and also run at 1 fps because its unoptimzed rn
