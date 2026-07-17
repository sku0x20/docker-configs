# Lima

Local sim of prod: 3 VMs with host-networked Docker on a shared subnet, NAT'd out.

- 3 VMs, not containers: Apple's `container` tool is per-image/short-lived; Lima gives persistent, YAML-defined, SSH-able Linux VMs.
- Shared bridge: plain Lima VMs are network-isolated (slirp). `socket_vmnet` puts multiple Lima VMs on one shared subnet.
- NAT out: `socket_vmnet` uses macOS `vmnet.framework` "shared" mode — VM-to-VM plus NAT to internet, no manual rules.
