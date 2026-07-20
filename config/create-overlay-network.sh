#!/bin/sh
set -eu

# Run once on any swarm manager. Attachable overlay network so separate
# stacks can share it and resolve each other by service name.

NETWORK_NAME="${NETWORK_NAME:-shared}"

if docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  echo "network '$NETWORK_NAME' already exists, skipping"
  exit 0
fi

docker network create -d overlay --attachable "$NETWORK_NAME"
