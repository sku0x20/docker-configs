#!/bin/sh
set -eu

# Sequential throughout: doing this concurrently across the 3 VMs got one
# stuck (empty serial log, VZ reports running but the guest never boots).

cd "$(dirname "$0")"

# Disk name must keep "lima-$disk" <= 16 chars (ext4 label limit) or the
# label silently truncates, and lima's by-label check then never matches -
# it reformats (wipes data) on every future attach. See mongoN, not
# vmN-mongo-disk.
for name in vm1 vm2 vm3; do
  disk="mongo${name#vm}"
  if [ ! -d "$HOME/.lima/_disks/$disk" ]; then
    limactl disk create "$disk" --size 4GiB
  fi
  limactl create -y --name="$name" \
    --set ".additionalDisks += [{\"name\":\"$disk\",\"format\":true,\"fsType\":\"ext4\"}]" \
    ./vm.yaml
done

for name in vm1 vm2 vm3; do
  limactl start "$name"
done

# usermod -aG docker runs during first-boot provisioning, but Lima's SSH
# control connection is already established by then, so it won't see the
# new group until that connection is re-established.
for name in vm1 vm2 vm3; do
  rm -f ~/.lima/"$name"/ssh.sock
  limactl shell "$name" -- true
done
