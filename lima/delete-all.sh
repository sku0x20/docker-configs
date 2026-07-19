#!/bin/sh
set -eu

# Sequential throughout: doing this concurrently across the 3 VMs got one
# stuck (empty serial log, VZ reports running but the guest never boots).

for name in vm1 vm2 vm3; do
  limactl stop "$name" || true
done

for name in vm1 vm2 vm3; do
  limactl delete "$name" || true
done
