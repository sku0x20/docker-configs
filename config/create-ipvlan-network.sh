#!/bin/sh
set -eu

# Run from inside a Lima VM (docker's ipvlan parent must be the VM's own
# interface). Container IPs come from --ip-range, a slice of the lima
# user-v2 subnet set aside so Docker's IPAM never hands out an address
# lima's DHCP has already leased to a VM.

NETWORK_NAME="${NETWORK_NAME:-ipvlan0}"
PARENT_IF="${PARENT_IF:-eth0}"
SUBNET="${SUBNET:-192.168.104.0/24}"
GATEWAY="${GATEWAY:-192.168.104.2}"
# docker's --ip-range only accepts CIDR, not a dash range, so spelling it
# out here: /25 = .128-.255 (last usable for containers is .254).
IP_RANGE="${IP_RANGE:-192.168.104.128/25}"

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
