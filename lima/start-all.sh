#!/bin/sh
set -eu

cd "$(dirname "$0")"

for name in vm1 vm2 vm3; do
  limactl create -y --name="$name" ./vm.yaml &
done
wait

for name in vm1 vm2 vm3; do
  limactl start "$name" &
done
wait

# usermod -aG docker runs during first-boot provisioning, but Lima's SSH
# control connection is already established by then, so it won't see the
# new group until that connection is re-established.
for name in vm1 vm2 vm3; do
  { rm -f ~/.lima/"$name"/ssh.sock; limactl shell "$name" -- true; } &
done
wait
