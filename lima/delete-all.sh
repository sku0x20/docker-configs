#!/bin/sh
set -eu

for name in vm1 vm2 vm3; do
  limactl stop "$name" || true
done

for name in vm1 vm2 vm3; do
  limactl delete "$name" || true
done

for name in vm1 vm2 vm3; do
  limactl disk delete "${name}-mongo-disk" || true
done
