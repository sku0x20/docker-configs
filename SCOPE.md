# Scope: Docker-based prod without K8s/Swarm

## Context
- Prod runs on 3 VMs. Moving to k8s is not feasible right now.
- Plan: use plain Docker (no Swarm) to run microservices across the 3 VMs.

## Problem 1: Cross-VM networking
- Docker's default bridge network can't do cross-host overlay networking without Swarm (or another overlay tool like Weave/Calico).
- We don't want to adopt Swarm just for overlay networking.
- Considered self-managed overlay via WireGuard or VXLAN instead — rejected: integrating either with Docker adds more moving parts and more breakage points than it's worth for this small prod.
- Considered `--network host` — rejected: every container on a VM shares the host's single IP, forcing manual distinct-port assignment per service per VM, which then complicates service discovery (see below, previously Problem 2).
- Decision: use the `macvlan` (or `ipvlan`) network driver instead.
  - Each container gets its own real, directly-routable IP on the physical LAN — not NAT'd behind the host's IP like the default bridge, and not sharing the host's IP like `--network host`.
  - This gives containers on different VMs direct reachability (like host networking) without the shared-IP/port-collision constraint.
  - Verified (Lima, 3 VMs, macvlan): Docker's embedded DNS (127.0.0.11) resolves container names by name **within a single VM/daemon** — two containers on the same VM's macvlan network ping each other by name.
  - Verified: this does NOT extend across VMs — each VM runs its own Docker daemon with its own embedded DNS, so a container on vm2 gets `bad address` resolving a container name that only exists on vm1's daemon. Cross-VM, containers are only reachable by IP (confirmed working, since macvlan puts them on the same physical LAN segment).
  - Open item: cross-VM name resolution still needs something — options are Swarm (overlay networks span nodes with a cluster-wide embedded DNS, but we're avoiding Swarm), an external DNS/service-discovery layer (e.g. Consul, CoreDNS), or just standardizing on static IPs per service and skipping name resolution across VMs entirely.
  - Open item: confirm the VM's NIC/hypervisor/switch allows the extra MAC addresses macvlan needs (some virtualized/cloud NICs block this); fall back to `ipvlan` (shares the parent's MAC) if not.

## Current leaning
- Docker + macvlan (ipvlan as fallback). Within a VM, Docker's embedded DNS resolves container names; across VMs, only IP-based reachability is confirmed — name resolution across VMs is still an open problem (see above). Each service can still get its own fixed IP, avoiding cross-VM port collisions even without cross-VM DNS. Not yet decided: macvlan vs ipvlan (pending NIC/hypervisor check), and how to solve cross-VM name resolution.
