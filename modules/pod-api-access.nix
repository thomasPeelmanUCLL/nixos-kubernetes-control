{ ... }:
{
  # Calico attaches each local pod to a cali* veth interface. Pods on this
  # node (CoreDNS, calico-kube-controllers) reach the host-bound API server,
  # directly or via the kubernetes Service DNATed to 10.1.1.237:6443, through
  # those interfaces, not ens3. Without this rule the host firewall drops the
  # traffic even though Calico itself accepts endpoint-to-host traffic.
  # Only the API port is opened; other host ports stay filtered.
  networking.firewall.interfaces."cali+".allowedTCPPorts = [ 6443 ];
}
