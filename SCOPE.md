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
  - Docker's embedded DNS (127.0.0.11) still resolves container names on macvlan/ipvlan networks, so no extra service-discovery layer is needed for host/IP resolution.
  - Open item: confirm the VM's NIC/hypervisor/switch allows the extra MAC addresses macvlan needs (some virtualized/cloud NICs block this); fall back to `ipvlan` (shares the parent's MAC) if not.

## Current leaning
- Docker + macvlan (ipvlan as fallback) with Docker's embedded DNS for name resolution. Each service gets its own IP, so ports can stay fixed/well-known per service without cross-VM collisions — no dynamic-port service discovery problem to solve. Not yet decided: macvlan vs ipvlan (pending NIC/hypervisor check).
