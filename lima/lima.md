# Lima

Local sim of prod: 3 VMs with rootful docker preinstalled, on a shared subnet.

- 3 VMs, not containers: Apple's `container` tool is per-image/short-lived; Lima gives persistent, YAML-defined, SSH-able Linux VMs.
- `ubuntu-docker.yaml`: base template, rootful docker preinstalled.
- `vm.yaml`: adds `user-v2` networking; reused for all 3 VMs via `--name` (no per-VM files).
- Networking: Lima's built-in `user-v2` mode — VMs reach each other directly, no `socket_vmnet` needed, each resolvable as `lima-<name>.internal`.
- `start-all.sh` / `delete-all.sh`: create/start (+ restart, needed once for the docker group to take effect) or stop/delete vm1/vm2/vm3, in parallel.
