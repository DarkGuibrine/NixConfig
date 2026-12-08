{
  flake.modules.nixos.alfa = {
    environment.variables.NH_SHOW_ACTIVATION_LOGS = "1";

    boot = {
      kernelParams = [
        "amd_pstate=active" # CPPC autônomo para CPUs AMD Ryzen (menor latência de clock)
      ];
      kernel.sysctl = {
        "net.ipv4.ip_nonlocal_bind" = 1; # Permite bind nos IPs da wt0 antes do handshake NetBird concluir
      };
    };
  };
}
