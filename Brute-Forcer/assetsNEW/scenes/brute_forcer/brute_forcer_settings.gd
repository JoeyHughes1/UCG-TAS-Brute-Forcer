class_name BFSettings
extends Node

# Simulation
## How much to multiply the time scale of the game by when running simulations in process.
## Should be high enough that physics is being calculated full speed.
const SPEED_MULTIPLIER := 275


# Coordinator
## If this is true, then does not spawn worker processes to simulate and just simulates in this process
const SIMULATE_IN_PROCESS := false

## How many workers to have when coordinating simulations
const NUM_WORKER_PROCESSES: int = 12


## How many workers to spawn on this machine automatically
const WORKERS_TO_CREATE := NUM_WORKER_PROCESSES   # 12 total locally worked fastest for my machine

## The port that the coordinator server will be running on.
const SERVER_PORT: int = 9000
