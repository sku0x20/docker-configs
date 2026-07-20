# Issue: ipvlan no-overlay networking breaks with dynamic IPs

Each lima VM runs its own docker daemon with its own IPAM pool, but all
VMs share one L2 subnet (192.168.104.0/24) via lima's `user-v2` network.
Docker's dynamic IP assignment is per-daemon, so all 3 VMs independently
picked `192.168.104.128`. Same subnet, no shared IPAM = collision:
containers on different VMs became unreachable, each address resolving
to the local container instead.

Static per-container IPs avoid this but require manually keeping every
compose file's address unique across all VMs — doesn't scale.

Next: try Docker Swarm for cluster-wide IPAM and service discovery.
