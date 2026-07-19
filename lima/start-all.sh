#!/bin/sh
set -eu

cd "$(dirname "$0")"

for name in vm1 vm2 vm3; do
  limactl start --name="$name" ./vm.yaml
done
