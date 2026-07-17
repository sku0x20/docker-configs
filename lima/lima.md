# Why Lima

Local sim of the prod setup (3 VMs, host-networked Docker, private-subnet-style
networking) on a Mac. Issues raised and how Lima addresses each.

## Issue: need 3 VMs, not containers
- Apple's `container` tool was considered — each "container" it runs is
  actually its own lightweight VM (Virtualization.framework, own kernel), so
  installing Docker inside one would work in principle.
- But it's oriented around short-lived OCI images, not persistent
  general-purpose boxes you provision and keep around — rough edges expected
  for a long-lived 3-VM setup. Also Apple Silicon / recent macOS only.
- Lima gives real, persistent, general-purpose Linux VMs (YAML-defined,
  long-lived, SSH-able) — a closer match to "3 VMs with Docker installed."

## Issue: VMs need to share a network (bridge), not be isolated
- Plain Lima VMs default to isolated usermode networking (slirp) per VM —
  no VM-to-VM connectivity out of the box.
- **socket_vmnet** solves this: multiple Lima VMs can join the same shared
  vmnet subnet, so they can reach each other directly — equivalent to being
  on a bridge.

## Issue: that bridge needs NAT to the outside
- macOS's `vmnet.framework` has a "shared" mode that is exactly bridge + NAT
  in one: VMs on the shared subnet can talk to each other, the host, and the
  internet (NAT'd), without manually configuring NAT rules.
- socket_vmnet uses this shared mode, so NAT-out is automatic, not something
  we have to build.

## Why this makes Lima the valid choice
- Matches the prod topology being simulated: 3 VMs on a shared private
  subnet, NAT'd out, each running Docker with host-networked containers.
- CLI/YAML-driven — scriptable to define and spin up 3 VMs consistently,
  rather than manual GUI setup (unlike UTM) or a less flexible network model
  (tart's networking is more limited for multi-VM shared subnets).
