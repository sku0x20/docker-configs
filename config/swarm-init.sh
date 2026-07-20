#!/bin/sh
set -eu

# Run from the host. vm1 is the manager, vm2/vm3 join as workers.

MANAGER=vm1
WORKERS="vm2 vm3"

ADVERTISE_IP="$(limactl shell "$MANAGER" -- sh -c "ip -4 -o addr show eth0 | awk '{print \$4}' | cut -d/ -f1")"

limactl shell "$MANAGER" -- docker swarm init --advertise-addr "$ADVERTISE_IP" \
  || echo "swarm already initialized on $MANAGER, continuing"

JOIN_TOKEN="$(limactl shell "$MANAGER" -- docker swarm join-token -q worker)"

for w in $WORKERS; do
  limactl shell "$w" -- docker swarm join --token "$JOIN_TOKEN" "$ADVERTISE_IP:2377" \
    || echo "$w already joined, continuing"
done
