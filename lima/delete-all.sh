#!/bin/sh
set -eu

for name in vm1 vm2 vm3; do
  limactl stop "$name" || true
  limactl delete "$name" || true
done
