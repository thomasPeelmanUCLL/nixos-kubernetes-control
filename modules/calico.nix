{ lib, pkgs, ... }:
let
  # Same plugin source as the worker repo (modules/calico.nix, unpinned nixpkgs
  # package). Both repos share the same flake.lock, so it builds identically.
  calico-cni-plugin = pkgs.calico-cni-plugin;

  # pkgs.calico-cni-plugin ships only `calico` and `install`. Calico selects
  # its CNI/IPAM role from the name it is invoked as, so calico-ipam is a
  # link to the calico binary (same layout as the upstream calico/cni image).
  calicoIpam = pkgs.runCommand "calico-ipam-link" { } ''
    mkdir -p $out/bin
    ln -s ${calico-cni-plugin}/bin/calico $out/bin/calico-ipam
  '';
in
{
  services.kubernetes.flannel.enable = lib.mkForce false;
  services.flannel.enable = lib.mkForce false;

  # The kubelet pre-start script rebuilds /opt/cni/bin from this list on every
  # kubelet start, which removes any binary copied in by the calico-node
  # install-cni container. Without calico and calico-ipam here, new pods on the
  # control node fail with: failed to find plugin "calico" in path [/opt/cni/bin].
  services.kubernetes.kubelet.cni.packages = lib.mkForce [
    pkgs.cni-plugins
    calico-cni-plugin
    calicoIpam
  ];

  systemd.tmpfiles.rules = [
    "d /var/lib/kubelet/plugins_registry 0755 root root -"
  ];
}
