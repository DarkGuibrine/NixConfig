{ inputs, ... }:
{
  hosts.Alfa.nixos =
    {
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

      environment.systemPackages = with pkgs; [
        efibootmgr
        sbctl
      ];

      boot = {
        kernelPackages = pkgs.linuxPackages_cachyos;

        loader = {
          timeout = 3;
          # Lanzaboote substitui o systemd-boot padrão para gerar UKIs assinados
          systemd-boot = {
            enable = lib.mkForce false;
            configurationLimit = 10;
          };
          efi.canTouchEfiVariables = true;
        };

        lanzaboote = {
          enable = true;
          pkiBundle = "/var/lib/sbctl";
        };
      };
    };
}
