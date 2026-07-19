#!/bin/sh
set -eu

cd "$(dirname "$0")"

for name in vm1 vm2 vm3; do
  limactl create -y --name="$name" ./vm.yaml &
done
wait

# Start (boot + first-boot provisioning) one at a time - booting all 3
# simultaneously has caused a VM to get stuck (empty serial log, VZ
# reports running but the guest never boots), likely resource contention.
for name in vm1 vm2 vm3; do
  limactl start "$name"

  # usermod -aG docker runs during first-boot provisioning, but Lima's SSH
  # control connection is already established by then, so it won't see the
  # new group until that connection is re-established.
  rm -f ~/.lima/"$name"/ssh.sock
  limactl shell "$name" -- true
done
