_: {
  flake.modules.nixos.alfa =
    {
      lib,
      pkgs,
      ...
    }:
    {
      environment.systemPackages = with pkgs; [
        efibootmgr
        sbctl
      ];

      boot = {
        kernelPackages = pkgs.linuxPackages_cachyos;

        loader = {
          timeout = 3;
          efi.canTouchEfiVariables = true;
          systemd-boot = {
            enable = true;
            configurationLimit = 6;
            extraInstallCommands = ''
              ${pkgs.findutils}/bin/find /boot/EFI/nixos -name '*-bzImage.efi' ! -name '*eac*' \
                -exec ${pkgs.sbctl}/bin/sbctl sign -s {} +
            '';
          };
        };
      };

      chaotic.cachyos-eac.enable = true;

      specialisation.eac.configuration.boot.kernelPackages =
        lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
    };
}
