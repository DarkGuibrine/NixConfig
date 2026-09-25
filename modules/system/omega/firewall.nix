{ ... }:
{
  hosts.omega.nixos = {
    networking.nftables.enable = true;
    # ATENÇÃO: garanta acesso via NetBird antes do rebuild — SSH público foi fechado.
    networking.firewall = {
      enable = true;
      allowedTCPPorts = [
        80
        443
      ];
      interfaces.wt0.allowedTCPPorts = [
        22
        3000
        8000
        8443
        9000
      ];
      trustedInterfaces = [
        "wt0"
      ];
      allowedUDPPorts = [ ];
      interfaces.wt0.allowedUDPPorts = [
        53
        5300
      ];
      allowPing = false;
    };
  };
}
