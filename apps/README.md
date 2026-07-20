# Cross-VM container connectivity

## Setup tried

- 3 lima VMs (vm1-vm3), each its own docker daemon, all joined to lima's
  `user-v2` L2 network (192.168.104.0/24).
- Each VM: `docker network create -d ipvlan` (config/create-ipvlan-network.sh)
  puts containers directly on that subnet, no overlay.
- Compose service per VM (apps/vm1-vm3) running busybox httpd for testing.

## Result

- Static IP per container (one non-overlapping address per VM, manually
  assigned): cross-VM connectivity worked, from the VM shell and from inside
  containers, both directions, all VMs.
- Dynamic IP (docker's built-in IPAM): broken. Each VM's docker daemon has
  its own IPAM pool with no visibility into the others, so all 3 VMs
  independently picked `192.168.104.128`, the first free address in the
  shared range. Same L2 subnet + no cross-daemon coordination = collisions.

## Why this approach doesn't work

ipvlan/macvlan with independent per-VM docker daemons has no shared IPAM.
Avoiding collisions means manually assigning every container a globally
unique static IP across all VMs and compose files — defeats Docker's own
networking/service discovery, and doesn't scale as services are added.

## Next

Try Docker Swarm: overlay network with cluster-wide IPAM and DNS-based
service discovery across nodes, so containers don't need manually
coordinated addresses.
