# Scope

- Running containers on vms with least complexity.
- using macvlan/ipvlan to assign ips directly to containers, no overlay.
- using central dnsmasq with watcher script on each vm.
- swarm services use `endpoint_mode: dnsrr` (k8s headless-service equivalent) instead of default VIP mode: VIP's IPVS load balancing routes cross-node traffic through each node's LB sandbox, which SNATs the connection - breaks peer-IP reporting (e.g. a replica's master sees the LB sandbox's IP, not the replica's own). dnsrr resolves the service name straight to real task IPs, no proxy layer. Skip it only where ingress-published ports are needed (dnsrr can't combine with routing-mesh publishing).
