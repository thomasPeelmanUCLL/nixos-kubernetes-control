# NixOS Kubernetes control node

Declarative native Kubernetes control-plane configuration for the verified two-node CloudStack lab. This is a machine-specific deployment repository, not a generic template.

## Status

The repository uses **Calico VXLAN** (IPv4 pod pool 10.244.0.0/16, natOutgoing true, vxlanMode Always, ipipMode Never, UDP 4789, MTU 1450). IPv6 pod networking is not configured or validated under Calico.

**Calico re-verified 2026-12-02** with control `main` at `39ca515f4f1d81177bcdd203ba8333669cd11c47` and worker `main` at `59fa1d00fd879ed0798d0a867dba1e5ad14f4d4c`:

- Fresh pods on k8s-worker-1 use eth0 as the default interface and reach the API server (10.1.1.237:6443) and the service IP (10.96.0.1:443). 5 of 5 pods passed after the worker rebuild, and 1 of 1 after a reboot of both nodes.
- calico-node and calico-kube-controllers were Running after the reboot of both nodes.
- Not re-tested on 2026-12-02: pods on the control node reaching the API server through the host firewall, and IPv6.

The Flannel results below were made on 2026-11-13 at control revision `2584895e5a69d32b87e3bf7baa15c857f8915613` and are historical.

## Verified on 2026-11-13 (Flannel)

- Control: `k8s-control-1`, private IPv4 `10.1.1.237`, interface `ens3`.
- Worker: `k8s-worker-1`, private IPv4 `10.1.1.71`.
- Kubernetes `1.36.3`; both nodes Ready.
- IPv4/IPv6 pod traffic passed in both directions.
- HTTP passed through IPv4 and IPv6 Service addresses and the Service DNS name.
- CoreDNS is defined in `manifests/coredns.yaml`; it is applied separately from the NixOS system.
- Ordinary workloads schedule on the worker; the control node retains its NoSchedule taints.

See [deployment and operations](docs/verified-deployment.md) for exact revisions, secret handling, build/apply steps, verification, and limitations.

## Repository entry point

```sh
nix build --no-update-lock-file --out-link ./result .#nixosConfigurations.k8s-control-1.config.system.build.toplevel
sudo ./result/bin/switch-to-configuration dry-activate
# Review planned changes before the next command.
sudo nixos-rebuild switch --flake .#k8s-control-1
```

Run these inside the intended repository checkout on the control node. Do not rebuild from the unrelated minimal `/etc/nixos/configuration.nix`. Never reuse this node's hardware UUIDs, addresses, or authorized key for a different machine.

## Security and scope

Keep enrollment tokens, private keys, and generated certificates outside Git and the Nix store. Never disable store-signature or TLS verification to speed deployment. This is a tested lab configuration, not a production-hardening or high-availability design. A reboot of both nodes was tested on 2026-12-02 with Calico; production hardening was not validated.
