# Issue

Each VM's docker daemon assigns IPs independently. All 3 VMs picked
the same IP (`192.168.104.128`) on the shared subnet, causing collisions.

Next: Docker Swarm.
