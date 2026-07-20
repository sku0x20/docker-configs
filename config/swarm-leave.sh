#!/bin/sh
set -eu

# Run from inside a VM to remove it from the swarm.

docker swarm leave --force
