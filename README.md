# Multi tenant K8s

The purpose of this is to emulate a production grade multi tenant Kubernetes cluster using multi node `K3s` and 
`Tailscale` cluster with hard isolation, per tenant scope observability along with eBPF network isolation.

Edit 1: Made a decision to move away from `kind` cluster to `k3s` + `Tailscale`. Using multi machine setup (Macbook as 
controlplane and Windows machine to host regular workloads).

## Why I moved from Kind to K3s + Tailscale

Earlier Phase 0 used a 4 node `kind` cluster (1 Control plane + 3 worker nodes), running on the same physical machine. 
Moved away from `kind` because of the following reason:
- **Physical Memory Limitation:** Running all the nodes on a single host would exhaust all the resources of the machine 
making it impractical to run a realistic multi tenant workloads and observability stack while still having room for 
scaling nodes
- **No Multi host support:** 'Kind' runs cluster using docker on a single host machine and it cannot span across separate
physical machines
- **Docker-in-Docker limitations:**
   - **Shared kernel:** All nodes share the same host kernel, a change in kernel settings or an eBPF program affects all
the nodes
   - **Networking:** Traffic stays inside local docker bridge which hides real-world networking behaviour (latency, MTU,
packet drops, routing etc) needed for testing eBPF network policies
   - **Double-nested limits:** Running `kubelet`/containerd inside Docker containers adds extra OS/cgroup restrictions 
that complicate tools like Cilium/eBPF
- **K3s + Tailscale:** Lightweight VM's using `multipass` over a `tailscale0` mesh spread compute across machines with 
real multi-host networking

## Known Drawbacks
- **No True automatic node scaling:** Adding worker nodes requires manual provisioning, registering nodes to `Tailscale`
and running join script
- **Hypervisior Friction:** using different hypervisior adds OS specific setup and debugging overhead
- **Networking overhead:** Traffic runs through `Tailscales` `Wireguard` tunnel on top of Wi-Fi adding latency and 
potential MTU mismatches or DERP fallback slowdowns.

Phase 0(Cluster Setup):
- **Control plane:** One Ubuntu Multipass VM on MacOS running as controlplane
- **Worker nodes:** 3 ubuntu multipass VM on Windows as worker nodes (k3s-worker, k3s-worker1, k3s-worker2)
- **Join Scripts:** Run `node-setup/install-tailscale.sh` which installs tailscale on node machines and then manually run
`sudo tailscale up` and complete the sign-in process. Post that run `node-setup/join-node.sh` and enter the master nodes
ip(obtained using tailscale ip -4) and token ( obtained using sudo cat /var/lib/rancher/k3s/server/node-token)

