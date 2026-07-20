#!/bin/sh
set -eu

# Run from the host. No dedicated manager: vm1 bootstraps the swarm,
# vm2/vm3 join as managers too, so all 3 can run workloads.

BOOTSTRAP=vm1
OTHERS="vm2 vm3"

ADVERTISE_IP="$(limactl shell "$BOOTSTRAP" -- sh -c "ip -4 -o addr show eth0 | awk '{print \$4}' | cut -d/ -f1")"

limactl shell "$BOOTSTRAP" -- docker swarm init --advertise-addr "$ADVERTISE_IP" \
  || echo "swarm already initialized on $BOOTSTRAP, continuing"

JOIN_TOKEN="$(limactl shell "$BOOTSTRAP" -- docker swarm join-token -q manager)"

for v in $OTHERS; do
  limactl shell "$v" -- docker swarm join --token "$JOIN_TOKEN" "$ADVERTISE_IP:2377" \
    || echo "$v already joined, continuing"
done
