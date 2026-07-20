#!/bin/sh
set -eu

# Run from inside a VM to join it to an existing swarm as a manager.
# MANAGER_IP and JOIN_TOKEN come from swarm-init.sh's output.

if [ -z "${MANAGER_IP:-}" ] || [ -z "${JOIN_TOKEN:-}" ]; then
  echo "set MANAGER_IP and JOIN_TOKEN (from swarm-init.sh's output)" >&2
  exit 1
fi

if docker info 2>/dev/null | grep -q "Swarm: active"; then
  echo "swarm already active on this node"
else
  docker swarm join --token "$JOIN_TOKEN" "$MANAGER_IP:2377"
fi
