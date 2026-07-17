# Scope: Docker-based prod without K8s/Swarm

## Context
- Prod runs on 3 VMs. Moving to k8s is not feasible right now.
- Plan: use plain Docker (no Swarm) to run microservices across the 3 VMs.

## Problem 1: Cross-VM networking
- Docker's default bridge network can't do cross-host overlay networking without Swarm (or another overlay tool like Weave/Calico).
- We don't want to adopt Swarm just for overlay networking.
- Considered self-managed overlay via WireGuard or VXLAN instead — rejected for now: integrating either with Docker adds more moving parts and more breakage points than it's worth for this small prod.
- Workaround: bind containers to the host network (`--network host`) instead of Docker's bridge/overlay.
  - No NAT, no virtual network layer — containers are directly on the VM's network.
  - Relies on the VMs being in a private subnet with firewall rules already in place (acceptable for this small prod).
  - Constraint: since all containers on a VM share the host's network namespace, every microservice on that VM must bind to a distinct port. No two services on the same VM can use the same port.

## Problem 2: Service discovery (with dynamic ports)
- SD is still needed because services can be split across VMs (e.g. service on VM2, client on VM1) — clients need to find the right VM/IP.
- Complication: with host networking, ports become a per-deployment/dynamic detail (not a fixed, well-known port per service), unlike typical SD setups that assume a fixed port and only resolve the host/IP.
- Open question: does any standard SD mechanism resolve *port* as well as host/IP (dynamic port discovery), or do we have to hardcode ports on the client side and only use SD for host/IP resolution?
- To research:
  - Which SD tools support returning host+port together (e.g. Consul service catalog, DNS SRV records, etcd-based discovery) vs. DNS-only (hostname resolution assuming fixed port).
  - Whether a fixed port-per-service convention (avoiding dynamic ports entirely) simplifies this enough to not need port-aware SD.

## Current leaning
- Fixed port-per-service (manually assigned, documented per VM) + SD only for host/IP resolution may be the simplest path, avoiding the need for port-aware SD entirely. Not yet decided.
