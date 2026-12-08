# Detecção de hardware via nixos-facter (hardware.facter do nixpkgs). Só ativa quando
# `facter.json` existe (gerar com `just facter`); filesystems ZFS seguem no hardware-configuration.
{
  flake.modules.nixos.alfa =
    { lib, ... }:
    let
      report = ./facter.json;
    in
    {
      config = lib.mkIf (builtins.pathExists report) {
        hardware.facter = {
          reportPath = report;
          # Rede é do NetworkManager; o DHCP por interface do facter conflitaria.
          detected.dhcp.enable = false;
        };
      };
    };
}
