# Scope: Docker-based prod without K8s/Swarm

## Context
- Prod runs on 3 VMs. Moving to k8s is not feasible right now.
- Plan: plain Docker (no Swarm) across the 3 VMs.

## Decision 1: Networking — macvlan (ipvlan as fallback)
- Default bridge can't do cross-host networking without Swarm or an overlay tool (Weave/Calico) — avoiding those, too much machinery for this scale.
- `--network host` rejected: containers share the host's one IP, forcing manual per-service port assignment.
- Self-managed WireGuard/VXLAN overlay rejected: more moving parts than this scale justifies.
- Decision: `macvlan` — each container gets a real, directly-routable LAN IP, reachable across VMs without port juggling.
- Verified (Lima, 3 VMs): Docker's embedded DNS (127.0.0.11) resolves container names on macvlan, but only *within* a single VM's daemon — not across VMs (see Decision 2).
- Open: confirm the VM's NIC/hypervisor allows macvlan's extra MAC addresses; fall back to `ipvlan` (shares the parent MAC) if not.

## Decision 2: Cross-VM service discovery — watcher script + dnsmasq
- Neither Docker nor Podman has built-in cross-host discovery outside an orchestrator (Swarm/K8s/Nomad) — avoiding those.
- Traefik only discovers services it proxies, not general name resolution. Registrator (the classic Docker-events-to-DNS bridge) is unmaintained; its maintained successor is young and Consul-only. Both rejected as unnecessary weight.
- Decision: each VM runs its own small script watching local `docker events`, writing a name→IP hosts file for **dnsmasq** (`--addn-hosts=<dir>`, auto-reloads via inotify — no restart needed).
- Docker's embedded DNS already forwards unresolved queries to the daemon's configured upstream DNS, so pointing each VM's daemon at dnsmasq is all that's needed — no per-container config.
- Phase 1: one shared dnsmasq instance (single point of failure, accepted for now).
- Phase 2 (later): dnsmasq per VM, containers query their local instance, watchers replicate to all instances.
- Note: dnsmasq doesn't cluster on its own — HA means self-replication (our plan) or a distributed backend like CoreDNS+etcd, which isn't needed at this scale.

## Open items
- macvlan vs ipvlan — pending NIC/hypervisor check.
- Watcher script — not yet written.
