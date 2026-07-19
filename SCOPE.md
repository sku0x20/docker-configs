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

## Problem 2: Cross-VM service discovery
- Neither Docker nor Podman has a built-in cross-host discovery mechanism outside an orchestrator (Docker: Swarm's overlay + cluster DNS; Podman: none, no Swarm-equivalent). We're avoiding Swarm/K8s/Nomad, so nothing ships this for free.
- Considered Traefik — rejected as the primary mechanism: it's a reverse proxy (auto-discovers containers via labels off the Docker/Podman socket) and solves discovery only for traffic it proxies, not name-to-name resolution between services directly.
- Considered Registrator (watches Docker events, auto-registers into Consul/etcd/SkyDNS) — rejected: confirmed unmaintained (last commit 2025-05-22, 257 open issues, Docker-only).
- Considered `metabrainz/serviceregistrator` (actively maintained Registrator reimplementation) — rejected for now: young/small project, Consul-only backend, Docker-only (no Podman confirmation), adds a Consul dependency.
- Decision: write a custom script that watches `docker events` (and `podman events` if we end up on Podman) and maintains a name→IP hosts file, backed by **dnsmasq** as the DNS server.
  - dnsmasq supports `--addn-hosts=<directory>`: files added/changed/removed in that directory are picked up automatically via inotify, no restart or SIGHUP needed — the script only has to write files, dnsmasq handles the rest.
  - Lighter than CoreDNS for this use case: no plugin config, no external backend (etcd/Consul) needed, just a directory of hosts-format files.
  - Note: neither dnsmasq nor CoreDNS clusters/replicates on its own. dnsmasq is flat-file only — N instances stay in sync only if something pushes the same data to all of them. CoreDNS is the same when using its `file` plugin; it only gets "free" HA if paired with an already-distributed backend like etcd/Consul, which is extra infra we don't need here.
  - Design:
    - Docker's embedded DNS (127.0.0.11) already forwards anything it can't resolve locally to the daemon's configured upstream DNS servers (`/etc/docker/daemon.json` `"dns"` key) — so pointing each VM's Docker daemon at dnsmasq as upstream is enough; no extra container-side config needed.
    - Each VM runs its own watcher script, watching only its own local `docker events` (or `podman events`) — no cross-VM Docker API exposure needed.
    - Phase 1: single shared dnsmasq instance (on one VM); all 3 watcher scripts push their local updates to it. Accepted trade-off: that VM is a single point of failure for cross-VM resolution (local, same-daemon resolution is unaffected).
    - Phase 2 (later): dnsmasq per VM, containers query their local instance first; watcher scripts push to all instances (or otherwise replicate) — removes the SPOF, trades it for keeping N copies in sync.

## Current leaning
- Docker + macvlan (ipvlan as fallback). Within a VM, Docker's embedded DNS resolves container names; across VMs, a per-VM events-watcher script + dnsmasq (single shared instance for now, per-VM later) provides name resolution (see Problem 2). Each service can still get its own fixed IP, avoiding cross-VM port collisions regardless. Not yet decided: macvlan vs ipvlan (pending NIC/hypervisor check), and the events-watcher script implementation.
