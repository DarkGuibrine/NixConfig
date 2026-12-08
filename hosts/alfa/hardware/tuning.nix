{
  flake.modules.nixos.alfa = {
    environment.variables.NH_SHOW_ACTIVATION_LOGS = "1";

    # amd_pstate=active vem do nixos-facter (CPU AMD, kernel >= 6.3).
    boot.kernel.sysctl = {
      "net.ipv4.ip_nonlocal_bind" = 1; # Permite bind nos IPs da wt0 antes do handshake NetBird concluir
    };
  };
}
