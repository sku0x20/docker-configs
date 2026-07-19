#!/bin/sh
set -eu

# Run from inside a Lima VM. --ip-range is reserved so Docker's IPAM
# doesn't collide with lima's DHCP leases.

NETWORK_NAME="${NETWORK_NAME:-ipvlan0}"
PARENT_IF="${PARENT_IF:-eth0}"
SUBNET="${SUBNET:-192.168.104.0/24}"
GATEWAY="${GATEWAY:-192.168.104.2}"
IP_RANGE="${IP_RANGE:-192.168.104.128/25}" # .128-.255

if docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  echo "network '$NETWORK_NAME' already exists, skipping"
  exit 0
fi

docker network create -d ipvlan \
  --subnet="$SUBNET" \
  --gateway="$GATEWAY" \
  --ip-range="$IP_RANGE" \
  -o parent="$PARENT_IF" \
  -o ipvlan_mode=l2 \
  "$NETWORK_NAME"
