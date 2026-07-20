#!/bin/sh
set -eu

# Run from inside the VM that bootstraps the swarm. Prints the advertise IP
# and manager join token; use them with swarm-join.sh on the other VMs.

PARENT_IF="${PARENT_IF:-eth0}"
ADVERTISE_IP="$(ip -4 -o addr show "$PARENT_IF" | awk '{print $4}' | cut -d/ -f1)"

if docker info 2>/dev/null | grep -q "Swarm: active"; then
  echo "swarm already active on this node"
else
  docker swarm init --advertise-addr "$ADVERTISE_IP"
fi

echo "advertise ip: $ADVERTISE_IP"
echo "manager join token:"
docker swarm join-token -q manager
