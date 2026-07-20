# Issue: ipvlan no-overlay networking breaks with dynamic IPs

Each lima VM runs its own docker daemon with its own IPAM pool, but all
VMs share one L2 subnet (192.168.104.0/24) via lima's `user-v2` network.
Docker's dynamic IP assignment is per-daemon only — it has no visibility
into what other VMs' daemons have assigned. All 3 VMs independently picked
`192.168.104.128` as the first free address, causing an IP collision:
containers on different VMs became unreachable from each other, each
address resolving to the local container instead.

Static per-container IPs avoid this but require manually keeping every
compose file's address unique across all VMs — no shared IPAM, doesn't
scale.

Full writeup: [apps/README.md](apps/README.md).

Next: try Docker Swarm for cluster-wide IPAM and service discovery.
