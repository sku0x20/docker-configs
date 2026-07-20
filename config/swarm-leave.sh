#!/bin/sh
set -eu

for v in vm1 vm2 vm3; do
  limactl shell "$v" -- docker swarm leave --force || true
done
