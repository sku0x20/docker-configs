# Scope

- Running containers on vms with least complexity.
- using macvlan/ipvlan to assign ips directly to containers, no overlay.
- using central dnsmasq with watcher script on each vm.
- `endpoint_mode: dnsrr` (like k8s headless service) where used: VIP mode SNATs cross-node traffic, breaking peer-IP reporting. Not used where ingress-published ports are needed.
