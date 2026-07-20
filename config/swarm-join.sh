#!/bin/sh
set -eu

# Run from inside a VM to join it to an existing swarm as a manager.
# MANAGER_IP and JOIN_TOKEN come from swarm-init.sh's output.

: "${MANAGER_IP:?set MANAGER_IP to the bootstrap node's advertise IP}"
: "${JOIN_TOKEN:?set JOIN_TOKEN to the manager join token from swarm-init.sh}"

if docker info 2>/dev/null | grep -q "Swarm: active"; then
  echo "swarm already active on this node"
else
  docker swarm join --token "$JOIN_TOKEN" "$MANAGER_IP:2377"
fi
